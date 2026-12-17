local _, J = ...
local E={};J.Export=E
local function escape(s) return tostring(s):gsub('\\','\\\\'):gsub('"','\\"'):gsub('\n','\\n'):gsub('\r','\\r'):gsub('\t','\\t'):gsub('[%z\1-\8\11\12\14-\31]',function(c)return string.format('\\u%04x',c:byte())end) end
function E.JSON(v,depth)
    depth=depth or 0;if depth>30 then return "null" end
    local t=type(v)
    if t=="nil" then return "null" elseif t=="boolean" then return v and "true" or "false"
    elseif t=="number" then return v==v and math.abs(v)<math.huge and tostring(v) or "null"
    elseif t=="string" then return '"'..escape(v)..'"'
    elseif t=="table" then
        local keys={};for k in pairs(v) do keys[#keys+1]=k end;table.sort(keys,function(a,b)return tostring(a)<tostring(b)end)
        local out={};for _,k in ipairs(keys) do out[#out+1]='"'..escape(k)..'":'..E.JSON(v[k],depth+1) end
        return "{"..table.concat(out,",").."}"
    end
    return "null"
end
local function csv(v)
    local s=J.Text(v)
    -- Prevent spreadsheet formula evaluation in imported text cells.
    if s:match("^[=+@%-]") then s="'"..s end
    return '"'..s:gsub('"','""')..'"'
end
function E.EquipmentItem(item)
    item=item or {};local name=item.link and J.Text(item.link) or item.kind=="empty" and J.L.durabilityEmptySlot or J.L.unknown
    return name.." ("..J.Durability.ValueText(item)..")"
end
function E.EquipmentChange(entry)
    local slot=J.L.durabilitySlots[entry.slot] or tostring(entry.slot)
    return J.Date(entry.at,true).." [+"..J.Duration(entry.elapsed).."; "..(J.L[entry.status] or entry.status or "?").."] · "..slot.." · "..J.L.equipmentFrom..": "..E.EquipmentItem(entry.before).." · "..J.L.equipmentTo..": "..E.EquipmentItem(entry.after)
end
function E.EquipmentText(s)
    local out={J.L.equipmentChanges}
    for _,entry in ipairs(s.equipmentChanges or {})do out[#out+1]=E.EquipmentChange(entry)end
    if #(s.equipmentChanges or {})==0 then out[#out+1]=J.L.equipmentNoChanges end
    for _,key in ipairs({"equipmentChangesTruncated","equipmentUnavailable","equipmentReloadGap"})do
        if s.flags[key] then out[#out+1]=J.L[key=="equipmentChangesTruncated" and "equipmentTruncated" or key]end
    end
    return table.concat(out,"\n")
end
function E.Report(s,format,anonymous)
    if not s then return J.L.noSession end
    local data=J.Copy(s)
    if anonymous then data.meta.name=nil;data.meta.guid=nil;data.notes="" end
    local b=J.Model.Summary(data)
    if format=="json" then return E.JSON({addon=J.version,validation="MOCK_AND_STATIC_ONLY",run=data,summary=b}) end
    if format=="csv" then
        local lines={"section,label,value,status"}
        local rows={{"duration",data.elapsed,"measured"},{"raw",b.raw,"measured"},{"sales",b.sales,"user_confirmed"},{"repairs",b.repairs,"user_assigned"},{"net",b.net,"estimated"},{"perHour",b.perHour,"estimated"}}
        for _,r in ipairs(rows) do lines[#lines+1]=table.concat({csv("summary"),csv(J.L[r[1]]),csv(r[2] or J.L.unknown),csv(r[3])},",") end
        if b.deItems>0 then lines[#lines+1]=table.concat({csv("alternative"),csv(J.L.dePotential),csv(b.dePotential),csv("estimate_not_added_to_net")},",") end
        for _,l in pairs(data.lots) do lines[#lines+1]=table.concat({csv("loot"),csv(l.name),csv(l.held),csv(l.price and l.price.source or "vendor_or_missing")},",") end
        for _,entry in ipairs(data.equipmentChanges or {})do lines[#lines+1]=table.concat({csv("equipment_change"),csv(J.L.durabilitySlots[entry.slot]),csv(E.EquipmentChange(entry)),csv("observed")},",")end
        return table.concat(lines,"\r\n")
    end
    local lines={"# "..J.displayName.." — "..J.Text(data.notes~="" and data.notes or data.meta.zone),""}
    if not anonymous then lines[#lines+1]=J.Text(data.meta.name) end
    lines[#lines+1]=J.L.client..": "..tostring(data.meta.client or J.L.unknown).." / "..tostring(data.meta.build or J.L.unknown)
    lines[#lines+1]=J.L.version..": "..(data.version or J.L.unknown)
    lines[#lines+1]=J.L.start..": "..J.Date(data.started)
    lines[#lines+1]=J.L.stop..": "..(data.ended and J.Date(data.ended) or J.L.pending)
    lines[#lines+1]=J.L.duration..": "..J.Duration(data.elapsed)
    lines[#lines+1]=J.L.combatTime..": "..J.Duration(data.combatSeconds)
    lines[#lines+1]=J.L.goalConfig..": "..J.Goals.Label(data.goal)
    if data.goal then
        lines[#lines+1]=J.L.goalTarget..": "..tostring(data.goal.target).." ("..data.goal.kind..")"
        lines[#lines+1]=data.goal.reached and J.L.goalReachedShort or J.L.goalNotReached
        if data.goal.reachedElapsed then lines[#lines+1]=J.L.goalReachedAt..": "..J.Duration(data.goal.reachedElapsed);lines[#lines+1]=J.L.goalOverrun..": "..J.Duration(data.goal.overrun) end
    end
    local segments,partial=J.Combat.Coverage(data)
    lines[#lines+1]=J.L.coverageNative..": "..segments.."; "..(partial and J.L.coveragePartial or J.L.coverageUnknown)
    for _,key in ipairs({"raw","sales","vendor","ah","gross","repairs","consumables","costs","fees","net","realized","perHour"}) do lines[#lines+1]=J.L[key]..": "..(key=="repairs" and not b.repairKnown and not data.repairs.estimated and J.L.repairUnknown or J.Money(b[key])) end
    if b.deItems>0 then lines[#lines+1]=J.L.dePotential..": "..J.Money(b.dePotential).." · "..J.L.dePotentialHelp end
    lines[#lines+1]="";lines[#lines+1]=J.L.netWarning;lines[#lines+1]=J.L.partialPrices
    lines[#lines+1]=J.L.missing..": "..b.missing;lines[#lines+1]=J.L.quarantine..": "..b.quarantine
    for _,kind in ipairs({"damage","healing","taken","absorbed"}) do
        lines[#lines+1]="\n## "..(J.L[kind] or kind)
        local rows,total={},0;for id,amount in pairs(data[kind] or {}) do rows[#rows+1]={id=id,amount=amount};total=total+amount end
        table.sort(rows,function(a,c)return a.amount>c.amount end)
        if not data.coverage[kind] then lines[#lines+1]=J.L.notMeasured end
        for _,r in ipairs(rows) do
            local name=J.String(J.Call("C_Spell.GetSpellName",r.id)) or tostring(r.id)
            lines[#lines+1]=string.format("- %s: %.0f (%.1f%%)",J.Text(name),r.amount,total>0 and r.amount*100/total or 0)
        end
    end
    lines[#lines+1]="\n## "..J.L.loot
    for _,l in pairs(data.lots) do
        lines[#lines+1]=string.format("- %s × %d · %s · %s",J.Text(l.name),l.held,J.Money(l.price and l.price.copper or l.vendor),l.price and l.price.source or J.L.vendorSource)
    end
    if #(data.equipmentChanges or {})>0 or data.flags.equipmentChangesTruncated or data.flags.equipmentUnavailable or data.flags.equipmentReloadGap then lines[#lines+1]="\n## "..E.EquipmentText(data)end
    lines[#lines+1]="\n"..J.L.healingCaveat;lines[#lines+1]=J.L.repairManual
    lines[#lines+1]="\n"..J.L.warning..": "..E.JSON(data.flags)
    return table.concat(lines,"\n")
end
local function encode(text)return tostring(text):gsub("([^%w%-%_%.])",function(char)return string.format("%%%02X",char:byte())end)end
local function decode(text)return text:gsub("%%(%x%x)",function(hex)return string.char(tonumber(hex,16))end)end
function E.Settings()
    local out={"JOF2"};local keys={}
    for key,value in pairs(J.cfg)do if J.defaults[key]~=nil or key=="market"or key=="x"or key=="y"or key=="wx"or key=="wy"or key=="width"or key=="height"then keys[#keys+1]=key end end
    table.sort(keys)
    for _,key in ipairs(keys)do local value=J.cfg[key];out[#out+1]=key.."="..encode(type(value)=="table"and table.concat(value,",")or value)end
    return table.concat(out,";")
end
function E.Import(text)
    if type(text)~="string"or #text>12000 or(text:sub(1,5)~="JOF1;"and text:sub(1,5)~="JOF2;")then return false end
    local cfg=J.Copy(J.cfg);local importedOrder,importedSource=false,false
    local ranges={scale={.6,1.8},alpha={.2,1},widgetScale={.6,2},widgetAlpha={.2,1},widgetFont={9,20},minimapAngle={0,360},historyLimit={1,500},historyDays={1,3650},feeBps={0,10000},staleDays={1,365},goalTarget={.0001,1000000000},goalItemID={0,10000000},durabilityGreen={1,100},durabilityOrange={1,99},durabilityRed={1,99},x={-100000,100000},y={-100000,100000},wx={-100000,100000},wy={-100000,100000},width={620,1800},height={540,1800}}
    for pair in text:sub(6):gmatch("[^;]+")do
        local key,value=pair:match("^([%w_]+)=([^;]*)$");if not key then return false end
        value=decode(value)
        local default=J.defaults[key]
        if key=="providerOrder"then
            local valid={manual=true,own=true,auctionator=true,tsm=true,auctioneer=true};local order,seen={},{}
            for provider in value:gmatch("[^,]+")do if not valid[provider]or seen[provider]then return false end;order[#order+1]=provider;seen[provider]=true end
            if #order==0 then return false end;cfg[key]=order;importedOrder=true
        elseif type(default)=="boolean"then
            if value~="true"and value~="false"then return false end;cfg[key]=value=="true"
        elseif ranges[key]then local n=tonumber(value);local range=ranges[key];if not n or n~=n or n<range[1]or n>range[2]then return false end;cfg[key]=n
        elseif key=="scanMethod"and(value=="auto"or value=="browse"or value=="replicate")then cfg[key]=value
        elseif key=="priceSource"and({auto=true,auctioneer=true,internal=true,manual=true,custom=true})[value]then cfg[key]=value;importedSource=true
        elseif key=="language"and(value=="auto"or value=="deDE"or value=="enUS")then cfg[key]=value
        elseif key=="priceMethod"and(value=="median"or value=="lowest"or value=="robust")then cfg[key]=value
        elseif key=="goalAction"and(value=="manual"or value=="notify"or value=="finish"or value=="save")then cfg[key]=value
        elseif key=="goalDefault"and({free=true,time=true,raw=true,net=true,item=true,runs=true})[value]then cfg[key]=value
        elseif key=="goalItemLink"and #value<=2048 and(value==""or J.Prices.Key(value))then cfg[key]=value
        elseif key=="market"and #value<=40 and value:match("^[%w_%-]+$")then cfg[key]=value
        else return false end
    end
    if importedOrder and not importedSource then cfg.priceSource="custom" end
    if J.DE.pending or not J.ValidDurabilityThresholds(cfg) then return false end
    for _,key in ipairs({"damage","healing","defensive","resources","gear","inventory","disenchant"})do if cfg[key]~=J.cfg[key]then J.Sessions.Pause();break end end
    for key,value in pairs(cfg)do J.cfg[key]=value end;J.ApplyModules();return true
end
function J.Diagnostics()
    local version,build,_,interface=J.Call("GetBuildInfo")
    local out={J.displayName.." "..J.version,"client="..(J.String(version) or "UNKNOWN"),"build="..(J.String(build) or "UNKNOWN"),"interface="..tostring(J.Number(interface) or "UNKNOWN"),"schema="..J.schema,"project.alpha1.user_test=DOCUMENTED:1.60.1/71346;aggregation_NOT_CONFIRMED","project.alpha2.user_test=DOCUMENTED:1.60.1/71346;UI_DURABILITY_AND_REPLICATION_TIMEOUT","current_build.live_client_test=NOT_PERFORMED","automated_validation=MOCKS_ONLY","inCombat="..tostring(J.InCombat()),"history="..#J.char.history}
    for _,path in ipairs({"issecretvalue","canaccessvalue","canaccesstable","C_DamageMeter.GetAvailableCombatSessions","C_DamageMeter.GetCombatSessionSourceFromID","C_AuctionHouse.ReplicateItems","C_AuctionHouse.SendBrowseQuery","C_AuctionHouse.GetBrowseResults","C_AuctionHouse.HasFullBrowseResults","C_AuctionHouse.RequestMoreBrowseResults","C_AuctionHouse.GetItemKeyInfo","C_AuctionHouse.GetItemKeySampleLink","C_AuctionHouse.IsThrottledMessageSystemReady","C_Item.GetItemInfo","C_Container.GetContainerItemInfo","C_TradeSkillUI.GetRecipeInfo","C_TooltipInfo.GetBagItem","C_CurrencyInfo.GetCurrencyInfo","C_Timer.After","C_AddOns.GetAddOnMetadata","GetMoney","GetRepairAllCost","GetInventoryItemDurability","GetItemInfo","GetItemStats","GetInstanceInfo","GetTime","C_ClassTalents.GetActiveConfigID","GetSpecialization","Auctionator.API.v1.GetAuctionPriceByItemLink","TSM_API.GetCustomPriceValue","AucAdvanced.API.GetMarketValue","Auctioneer.Statistics","C_SpellBook.FindBaseSpellByID","GetCurrentRegion","hooksecurefunc"}) do out[#out+1]=path.."="..(type(J.Resolve(path))=="function" and "PRESENT" or "MISSING") end
    for key,value in pairs(J.cfg) do if type(value)=="boolean" then out[#out+1]="module."..key.."="..tostring(value) end end
    for event,listeners in pairs(J.events) do if next(listeners) then out[#out+1]="event."..event end end
    for code,n in pairs(J.errors) do out[#out+1]=code.."="..n end
    local s=J.Sessions.Active();if s then for flag,v in pairs(s.flags) do out[#out+1]="run."..flag.."="..tostring(v) end end
    out[#out+1]="disenchant_source=LOCAL_OBSERVATIONS_THEN_OPT_IN_LOCAL_REFERENCE_THEN_BUNDLED_CLASSIC_ESTIMATE"
    out[#out+1]="disenchant.bundled_source=DisenchantForever;MIT;97276233877110f4c6022e8ff9fb8b5e2efc0d1f"
    out[#out+1]="disenchant.reference_enabled="..tostring(J.cfg.deTableEnabled)
    out[#out+1]="price.source_mode="..J.cfg.priceSource
    local sourceStatus=J.Prices.Status()
    for name,present in pairs(sourceStatus.providers) do out[#out+1]="price.provider."..name.."="..tostring(present) end
    out[#out+1]="price.effective_order="..table.concat(sourceStatus.order,",")
    if sourceStatus.last then out[#out+1]="price.last_lookup="..sourceStatus.last.key..":"..(sourceStatus.last.source or "MISSING") end
    out[#out+1]="repair_attribution=MANUAL;kill_count=UNAVAILABLE;proc_attribution=UNAVAILABLE"
    out[#out+1]="price.market="..J.Prices.Market();out[#out+1]="price.lastAttempt="..tostring(J.db.lastScanAttempt or "UNKNOWN")
    out[#out+1]="price.lastSuccess="..tostring(J.Prices.ScanMeta().lastSuccess or "NONE")
    for category,counts in pairs(J.db.diagnostics or {}) do for key,value in pairs(counts) do out[#out+1]="diagnostics."..category.."."..key.."="..tostring(value) end end
    local scan=J.Prices.scan or J.Prices.last
    if scan then for _,key in ipairs({"status","reason","market","events","responseAt","received","processed","skipped","unique","duration","lastRowReason"}) do if scan[key]~=nil then out[#out+1]="scan."..key.."="..tostring(scan[key]) end end end
    if s then
        local n,partial=J.Combat.Coverage(s);out[#out+1]="combat.nativeSegments="..n;out[#out+1]="combat.expectedCount=UNKNOWN";out[#out+1]="combat.partial="..tostring(partial)
        for id,issues in pairs(s.segmentIssues or {}) do for kind,why in pairs(issues) do out[#out+1]="combat.issue."..id.."."..kind.."="..why end end
    end
    if J.Prices.ScannerDiagnostics then for _,line in ipairs(J.Prices.ScannerDiagnostics())do out[#out+1]=line end end
    return table.concat(out,"\n")
end
