local _, J = ...
local C={epoch=0};J.Combat=C
local kinds={damage="DamageDone",healing="HealingDone",taken="DamageTaken",absorbed="Absorbs"}
function C.List()
    local raw=J.Call("C_DamageMeter.GetAvailableCombatSessions");local out={}
    if not J.Readable(raw) then return nil end
    for _,entry in ipairs(raw) do local id=J.Number(J.Field(entry,"sessionID"));if id then out[id]=true end end
    return out
end
function C.Baseline()
    C.excluded=C.List() or {};C.eligible={};C.sawFight=false;C.fightActive=false;C.generation=(C.generation or 0)+1
end
function C.Suspend()
    if C.fightActive then C.generation=(C.generation or 0)+1;local s=J.Sessions.Active();if s then s.flags.boundary=true end end
end
function C.Begin()
    local s=J.Sessions.Recording();C.sawFight=s~=nil;C.fightActive=true;C.fightRun=s and s.id;C.fightGeneration=C.generation
    if s then s.combatCoverage=s.combatCoverage or {observedFights=0};s.combatCoverage.observedFights=s.combatCoverage.observedFights+1 end
end
function C.Read(id,enum)
    local session=J.Call("C_DamageMeter.GetCombatSessionFromID",id,enum)
    local sources=J.Field(session,"combatSources")
    if not J.Readable(sources) then return nil,nil,"sources_unreadable" end
    for _,source in ipairs(sources) do
        if J.Field(source,"isLocalPlayer")==true then
            local total=J.Number(J.Field(source,"totalAmount"))
            local guid=J.String(J.Field(source,"sourceGUID"));if not guid then return nil,nil,"local_guid_unavailable" end
            local detail=J.Call("C_DamageMeter.GetCombatSessionSourceFromID",id,enum,guid)
            local spells=J.Field(detail,"combatSpells");if not J.Readable(spells) then return nil,nil,"spells_unreadable" end
            local rows={}
            for _,spell in ipairs(spells) do
                local sid=J.Number(J.Field(spell,"spellID"));local amount=J.Number(J.Field(spell,"totalAmount"))
                if not sid or not amount or amount<0 then return nil,nil,"spell_value_unavailable" end
                rows[sid]=(rows[sid] or 0)+amount
            end
            if total==nil then return nil,nil,"total_unavailable" end
            local sum=0;for _,v in pairs(rows) do sum=sum+v end
            if math.abs(sum-total)>1 then return nil,nil,"spell_total_mismatch" end
            return rows,J.Number(J.Field(session,"durationSeconds"))
        end
    end
    return nil,nil,"category_has_no_local_source"
end
function C.Capture(onlyID,newOnly,run,eligible,epoch)
    if J.InCombat() then return end
    local s=run or J.Sessions.Active();if not s then return end
    epoch=epoch or C.epoch;eligible=eligible or C.eligible or {}
    if epoch~=C.epoch then s.flags.meterReset=true;return end
    local enum=Enum and Enum.DamageMeterType;if type(enum)~="table" then s.flags.meterMissing=true;return end
    local ids=C.List();if not ids then s.flags.meterMissing=true;return end
    s.flags.meterMissing=nil
    s.segmentIssues=s.segmentIssues or {};s.spellInfo=s.spellInfo or {}
    for id in pairs(eligible) do
        local key=epoch..":"..id
        if ids[id] and (not onlyID or id==onlyID) then
            s.segmentIssues[key]=s.segmentIssues[key] or {}
            for kind,enumName in pairs(kinds) do
                local enabled=kind=="damage" and J.cfg.damage or kind=="healing" and J.cfg.healing or (kind=="taken" or kind=="absorbed") and J.cfg.defensive
                local previous=s.segments[key];local wasPresent=previous and previous[kind]~=nil
                if enabled and J.Number(enum[enumName]) and (not newOnly or not previous or not previous[kind]) then
                    local rows,duration,reason=C.Read(id,enum[enumName])
                    if rows then
                        J.Model.Segment(s,key,kind,rows,duration);s.segmentIssues[key][kind]=nil
                        J.Count("combat",wasPresent and "revisions" or "captures")
                        for spellID in pairs(rows) do
                            local name=J.String(J.Call("C_Spell.GetSpellName",spellID))
                            local icon=J.Number(J.Call("C_Spell.GetSpellTexture",spellID))
                            local base=J.Number(J.Call("C_SpellBook.FindBaseSpellByID",spellID))
                            s.spellInfo[spellID]={name=name,icon=icon,baseID=base}
                        end
                    else
                        s.segmentIssues[key][kind]=reason;J.Count("combat",reason or "unknown")
                    end
                end
            end
        elseif not ids[id] and not s.segments[key] then s.flags.evictedSegment=true;J.Count("combat","evicted") end
    end
    local missing=false
    for _,issues in pairs(s.segmentIssues) do for _,reason in pairs(issues) do if reason~="category_has_no_local_source" then missing=true end end end
    s.flags.missingSegment=missing or nil
    if s.status=="stopped" and s.autoSaveFinal~=false and J.Sessions.Active()==s then J.Sessions.Save() end
end
function C.End()
    local s=J.Sessions.Active();C.fightActive=false
    if not C.sawFight or not s or C.fightRun~=s.id or C.fightGeneration~=C.generation or not J.Sessions.Recording() then
        local ids=C.List();if ids then for id in pairs(ids) do C.excluded[id]=true end end
        if s and C.fightRun==s.id then s.flags.boundary=true;J.Count("combat","boundaryExcluded") end;return
    end
    local excluded=J.Copy(C.excluded or {});local known=J.Copy(C.eligible or {});local eligible={};local epoch=C.epoch;local generation=C.generation;C.acceptNewUntil=J.Now()+4
    local function finish()
        if J.InCombat() or epoch~=C.epoch then return end
        local sameRun=J.Sessions.Active()==s
        local ids=C.List()
        if sameRun and not C.fightActive and generation==C.generation and ids then for id in pairs(ids) do if not excluded[id] and (eligible[id] or not known[id]) then eligible[id]=true end end end
        if sameRun then for id in pairs(eligible) do C.eligible[id]=true end end
        C.Capture(nil,false,s,eligible,epoch);J.Refresh()
    end
    finish()
    -- Bounded cache reads after combat; no request for protected data.
    for _,delay in ipairs({.25,1,2.5}) do J.Call("C_Timer.After",delay,finish) end
end
function C.Rows(s,kind,grouped)
    local result={}
    for id,value in pairs(s[kind] or {}) do
        local info=s.spellInfo and s.spellInfo[id] or {}
        local base=grouped and info.baseID or nil
        local group=base or id
        local row=result[group] or {id=group,value=0,variants={},name=J.String(J.Call("C_Spell.GetSpellName",group)) or info.name or tostring(group),icon=info.icon}
        result[group]=row;row.value=row.value+value;row.variants[#row.variants+1]={id=id,value=value}
    end
    local rows={};for _,row in pairs(result) do rows[#rows+1]=row end;return rows
end
function C.Coverage(s)
    local count=0;for _ in pairs(s and s.segments or {}) do count=count+1 end
    local partial=s and (s.flags.missingSegment or s.flags.evictedSegment or s.flags.boundary or s.flags.meterReset or s.flags.legacyMissingSegment or s.flags.meterMissing)
    return count,partial==true
end
function C.CoverageText(s)
    local out={}
    for _,flag in ipairs({"missingSegment","evictedSegment","boundary","meterReset","legacyMissingSegment","meterMissing"}) do if s.flags[flag] then out[#out+1]=J.L["coverage_"..flag] end end
    return table.concat(out,"\n")
end
function C.Enable()
    J.Off("combat")
    if not (J.cfg.damage or J.cfg.healing or J.cfg.defensive) then return end
    J.On("DAMAGE_METER_COMBAT_SESSION_UPDATED","combat",function(kind,id)
        id=J.Number(id)
        if not J.InCombat() then
            local s=J.Sessions.Active()
            if s and not C.fightActive and C.sawFight and s.id==C.fightRun and id and not C.excluded[id] and J.Now()<=(C.acceptNewUntil or 0) then C.eligible[id]=true end
            C.Capture(id,id==nil);J.Refresh()
        else J.Count("combat","deferredInCombat") end
    end)
    J.On("DAMAGE_METER_RESET","combat",function()
        J.db.meterEpoch=math.max(J.db.meterEpoch or 0,C.epoch or 0)+1;C.epoch=J.db.meterEpoch;C.Baseline();J.Count("combat","nativeResets")
        local s=J.Sessions.Active();if s then s.flags.meterReset=true end
    end)
end
local R={};J.Resources=R
function R.Enable()
    J.Off("resources");if not J.cfg.resources then return end
    J.On("UNIT_POWER_UPDATE","resources",function(unit)
        if J.String(unit)~="player" then return end;local s=J.Sessions.Recording();if not s then return end
        local powerType=J.Number(J.Call("UnitPowerType","player"));if not powerType then return end
        local value=J.Number(J.Call("UnitPower","player",powerType));if value==nil then s.flags.resourceSecret=true;return end
        s.resources=s.resources or {};local r=s.resources[powerType] or {min=value,sum=0,n=0};s.resources[powerType]=r
        r.min=math.min(r.min,value);r.sum=r.sum+value;r.n=r.n+1
    end)
end
local G={};J.Gear=G
function G.Snapshot()
    local out={};for slot=1,19 do local link=J.String(J.Call("GetInventoryItemLink","player",slot));if link then out[slot]=link end end;return out
end
function G.Capture()
    local s=J.Sessions.Active();if s and J.cfg.gear then s.gear=G.Snapshot();s.gearChanges={} end
end
function G.Enable()
    J.Off("gear");if not J.cfg.gear then return end
    J.On("PLAYER_EQUIPMENT_CHANGED","gear",function(slot)
        local s=J.Sessions.Recording();if not s then return end;slot=J.Number(slot);if not slot then return end
        s.gearChanges=s.gearChanges or {};if #s.gearChanges>=200 then s.flags.gearTruncated=true;return end
        s.gearChanges[#s.gearChanges+1]={at=J.Epoch(),slot=slot,link=J.String(J.Call("GetInventoryItemLink","player",slot))}
    end)
end
function J.CaptureHoldings()
    if not J.cfg.inventory then return false end
    local bags=J.Inventory.Snapshot();if not bags then return false end
    local snapshot={at=J.Epoch(),items={}}
    for key,count in pairs(bags) do local info=J.Prices.Info(key);info.bound=J.Prices.Binding(key,info);snapshot.items[key]={count=count,info=info,price=not info.bound and J.Prices.Quote(key),basis=J.char.basis and J.char.basis[key]} end
    J.char.holdingsPrevious=J.char.holdings;J.char.holdings=snapshot;J.Refresh();return true
end
