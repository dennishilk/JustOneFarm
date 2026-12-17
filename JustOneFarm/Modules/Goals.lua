local _,J=...
local G={};J.Goals=G
function G.New(kind,target,item,action)
    local valid={free=true,time=true,raw=true,net=true,item=true,runs=true}
    if not valid[kind] then return nil end
    if kind~="free" and (type(target)~="number" or target<=0 or target~=math.floor(target) or target>1000000000) then return nil end
    local id=type(item)=="number" and item or J.Prices.ID(item)
    if kind=="item" and (not id or id<1 or id~=math.floor(id) or id>10000000) then return nil end
    return {kind=kind,target=kind=="free" and 0 or target,itemID=kind=="item" and id or nil,itemLink=type(item)=="string" and item or nil,
       action=action or J.cfg.goalAction or "manual",warnings={},reached=false}
end
function G.Progress(s)
    local g=s.goal;if not g or g.kind=="free" then return 0,0,0 end
    local value=0
    if g.kind=="time" then value=s.elapsed
    elseif g.kind=="raw" then value=s.totals and s.totals.raw or J.Model.Summary(s).raw
    elseif g.kind=="net" then value=J.Model.Summary(s).net
    elseif g.kind=="item" then for key,l in pairs(s.lots) do if (l.itemID or J.Prices.ID(l.link or key))==g.itemID then value=value+l.received end end
    elseif g.kind=="runs" then value=s.completedRuns or 0 end
    return value,math.max(0,g.target-value),J.Clamp(value/g.target,0,1)
end
function G.Label(g)
    if not g then return J.L.goalFree end
    return J.L["goal_"..g.kind] or J.L.goalFree
end
function G.Notify(s,key,text)
    local g=s.goal;g.warnings=g.warnings or {};if g.warnings[key] then return end;g.warnings[key]=true
    if J.cfg.notifyChat then J.Print(text) end
    if J.cfg.notifyScreen and J.UI and J.UI.Toast then J.UI.Toast(text) end
    if J.cfg.notifySound and (not J.InCombat() or J.cfg.notifyCombatSound) and SOUNDKIT then
        local id=J.Number(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);if id then J.Call("PlaySound",id,"Master") end
    end
    J.Refresh()
end
function G.Check(s)
    if not s or s.status~="running" or not s.goal or s.goal.kind=="free" then return end
    local g=s.goal;local value,left,fraction=G.Progress(s);g.progress=value
    if not g.reached and value>=g.target then
        g.reached=true;g.reachedAt=J.Epoch();g.reachedElapsed=s.elapsed;s.phase="goalReached"
        G.Notify(s,"reached",J.L.goalReached)
        if g.action=="finish" or g.action=="save" then s.phase=J.InCombat() and "finishPending" or "awaitLoot";s.finishRequested=true end
    elseif not g.reached and J.cfg.goalWarnings then
        if g.kind=="time" then
            for _,seconds in ipairs({600,300,120,60}) do
                if seconds<g.target and left<=seconds then G.Notify(s,"time"..seconds,G.Label(g)..": "..J.Duration(seconds).." "..J.L.remaining) end
            end
        else for _,threshold in ipairs({75,90}) do if fraction*100>=threshold then G.Notify(s,"percent"..threshold,G.Label(g)..": "..threshold.." %") end end end
    end
    if g.reached then
        g.overrun=math.max(0,s.elapsed-g.reachedElapsed)
        if s.finishRequested and not J.InCombat() then s.phase="awaitLoot" end
    end
end
function G.ConfirmFinish()
    local s=J.Sessions.Active();if not s or J.InCombat() or J.Inventory.lootOpen or J.DE.pending then J.Print(J.L.finishWait);return false end
    s.lootCompletionConfirmed=J.Epoch()
    return J.Sessions.Stop(true,s.goal and s.goal.action~="finish")
end
function G.CompleteRun()
    local s=J.Sessions.Recording();if not s then return false end
    s.completedRuns=(s.completedRuns or 0)+1;G.Check(s);J.Refresh();return true
end
