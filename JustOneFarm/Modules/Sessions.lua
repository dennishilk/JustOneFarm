local _, J = ...
local S={};J.Sessions=S
function S.Active() return J.char and J.char.active end
function S.Recording() local s=S.Active();return s and s.status=="running" and s end
function S.Tick()
    local s=S.Active();local now=J.Now()
    if s and s.status=="running" and S.last then
        local dt=math.max(0,now-S.last);s.elapsed=s.elapsed+dt
        if S.inCombat then s.combatSeconds=s.combatSeconds+dt end
    end
    S.last=now
    if J.Goals then J.Goals.Check(s) end
end
function S.Metadata()
    local version,build,_,interface=J.Call("GetBuildInfo")
    local name=J.String(J.Call("UnitName","player")) or J.L.unknown
    local zone=J.String(J.Call("GetRealZoneText")) or J.L.unknown
    return {name=name,zone=zone,level=J.Number(J.Call("UnitLevel","player")),client=J.String(version),build=J.String(build),interface=J.Number(interface),class=J.String(J.Call("UnitClass","player"))}
end
function S.Durability()
    local out={}
    for slot=1,19 do
        local current,maximum=J.Call("GetInventoryItemDurability",slot)
        current,maximum=J.Number(current),J.Number(maximum)
        if current and maximum then out[slot]={current=current,max=maximum,link=J.String(J.Call("GetInventoryItemLink","player",slot))} end
    end
    return out
end
function S.Start(goal)
    if J.DE and J.DE.pending then J.Print(J.L.capturePending);return false end
    if S.Active() and S.Active().status~="stopped" then return false end
    if S.Active() then S.Save() end
    J.char.serial=(J.char.serial or 0)+1
    local s=J.Model.New(tostring(J.Epoch()).."-"..J.char.serial,J.Epoch(),S.Metadata());s.feeBps=J.cfg.feeBps
    s.goal=goal or (J.Goals and J.Goals.New("free",0));s.version=J.version
    J.char.active=s;S.last=J.Now();S.inCombat=J.InCombat();J.view=nil
    if S.inCombat then s.flags.boundary=true end
    if J.Inventory then J.Inventory.Baseline() end
    if J.Combat then J.Combat.Baseline() end
    if J.Gear then J.Gear.Capture() end
    if J.Durability then J.Durability.BeginRun(s) end
    s.repairs.startQuote=J.Inventory.context and J.Inventory.context.merchant and J.Number(J.Call("GetRepairAllCost")) or nil;s.durabilityStart=S.Durability()
    J.Refresh();return true
end
function S.Pause()
    local s=S.Recording();if not s then return false end
    S.Tick();s.status="paused";if S.inCombat then s.flags.boundary=true end
    if J.Combat then J.Combat.Suspend() end
    J.Refresh();return true
end
function S.Resume()
    local s=S.Active();if not s or s.status~="paused" then return false end
    if J.DE and J.DE.pending then return false end
    s.status="running";S.last=J.Now();S.inCombat=J.InCombat()
    if S.inCombat then s.flags.boundary=true end
    J.Inventory.Baseline();J.Combat.Baseline();J.Refresh();return true
end
function S.Stop(confirmed,save)
    local s=S.Active();if not s or s.status=="stopped" then return false end
    if J.DE and J.DE.pending then J.Print(J.L.capturePending);return false end
    if J.InCombat() then s.finishRequested=true;s.phase="finishPending";J.Print(J.L.finishWait);return false end
    S.Tick();s.status="stopped";s.autoSaveFinal=save~=false;s.ended=J.Epoch();s.durabilityEnd=S.Durability();if S.inCombat then s.flags.boundary=true end
    -- Preserve last eligible readable segments before saving.
    if J.Combat and not J.InCombat() then J.Combat.Capture() end
    if save~=false then S.Save() end;J.Refresh();return true
end
function S.Save(force)
    local s=S.Active();if not s then return false end;S.Tick()
    if force then s.autoSaveFinal=true end
    if not J.cfg.history and not force then return false end
    local snapshot=J.Copy(s);snapshot.status="stopped";snapshot.ended=s.ended or J.Epoch();snapshot.snapshotAt=J.Epoch()
    local h=J.char.history
    for i=#h,1,-1 do if h[i].id==s.id then table.remove(h,i) end end
    table.insert(h,1,snapshot);J.Prune();return true
end
function S.Reset(discard,goal)
    if J.DE and J.DE.pending then J.Print(J.L.capturePending);return false end
    if S.Active() then
        if not discard and not J.cfg.resetSave then J.Print(J.L.resetDiscard);return false end
        if not discard then S.Save() end
        J.char.active=nil
    end
    return S.Start(goal)
end
function S.Logout()
    if J.Prices.scan then J.Prices.Cancel("logout") end
    S.Tick();local s=S.Active()
    if s then s.resume=s.status=="running";s.status=s.status=="stopped" and "stopped" or "paused" end
    if J.DE and J.DE.pending then J.DE.Cancel() end
    if not s or s.status~="stopped" or s.autoSaveFinal~=false then S.Save() end
end
function S.Login()
    S.last=J.Now();S.inCombat=J.InCombat()
    local s=S.Active()
    if s then
        if s.migratedFromAlpha1 and s.status~="stopped" then
            s.status="paused";S.Save(true);J.char.active=nil;J.Print(J.L.legacyRunArchived);return
        end
        s.status=s.status=="stopped" and "stopped" or "paused";s.flags.reload=true;s.reloads=(s.reloads or 0)+1;J.Count("combat","reloads")
        if s.flags.missingSegment then s.flags.legacyMissingSegment=true end
        if not J.cfg.resumeLogin and s.status~="stopped" then S.Save();J.char.active=nil elseif s.status=="paused" then J.Print(J.L.offline) end
    end
    if S.Active() and S.Active().status~="stopped" and J.Durability then J.Durability.BeginRun(S.Active(),true) end
end
function S.Enable()
    J.On("PLAYER_LOGOUT","sessions",S.Logout)
    J.On("PLAYER_REGEN_DISABLED","sessions",function()S.Tick();S.inCombat=true;if J.Combat then J.Combat.Begin() end end)
    J.On("PLAYER_REGEN_ENABLED","sessions",function()S.Tick();S.inCombat=false;if J.Combat then J.Combat.End() end;local s=S.Active();if s and s.finishRequested then s.phase="awaitLoot" end;J.Refresh() end)
    J.On("ENCOUNTER_END","sessions",function(id,name,difficulty,size,success)
        local s=S.Recording();if s and J.Number(success)==1 then s.bosses=s.bosses+1 end
    end)
    J.On("PLAYER_DEAD","sessions",function()
        local s=S.Recording();if not s then return end
        if J.Call("UnitIsFeignDeath","player")==true then return end
        if not S.dead then s.deaths=s.deaths+1;S.dead=true end
    end)
    J.On("PLAYER_ALIVE","sessions",function()if J.Call("UnitIsDeadOrGhost","player")==false then S.dead=false end end)
    J.On("PLAYER_UNGHOST","sessions",function()if J.Call("UnitIsDeadOrGhost","player")==false then S.dead=false end end)
    J.On("PLAYER_ENTERING_WORLD","sessions",function()
        local inside=J.Call("IsInInstance")==true
        if S.inside~=nil then
            if inside and not S.inside and J.cfg.autoStart and not S.Recording() then S.Reset(false)
            elseif not inside and S.inside and J.cfg.autoStop then S.Stop() end
        end
        S.inside=inside
    end)
end
