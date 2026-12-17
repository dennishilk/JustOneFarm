local _,J=...
-- Read-only equipment condition, independent of price/repair accounting.
local D={cooldown=15,warningState={},pending={}};J.Durability=D
function D.Visible()return J.cfg.widgetDurability or J.cfg.widgetMainHand or J.cfg.widgetOffHand end
function D.Band(percent)
    if percent==nil then return "unknown",.65,.65,.65 end
    if percent==0 then return "Broken",1,.15,.15 end
    if percent>(J.cfg.durabilityGreen or 50) then return "Green",.25,.8,.35 end
    if percent>(J.cfg.durabilityOrange or 25) then return "Yellow",1,.85,.2 end
    if percent>=(J.cfg.durabilityRed or 10) then return "Orange",1,.5,.1 end
    return "Red",1,.2,.2
end
function D.PercentText(percent)
    if percent==nil then return J.L.unknown end
    local text
    if percent>0 and percent<.1 then text="<0.1 %"
    elseif percent==math.floor(percent) then text=string.format("%d %%",percent)
    else text=string.format("%.1f %%",percent) end
    if J.L==J.locales.deDE then text=text:gsub("%.",",")end
    return text
end
function D.ValueText(row)
    local c=row or D.cache or {};local percent=row and row.percent or c.minimum
    if percent~=nil then return D.PercentText(percent)..(percent==0 and " · "..J.L.durabilityBrokenShort or "")..(not row and c.partial and "*" or "")end
    if row then return row.kind=="empty" and J.L.durabilityEmptySlot or row.kind=="none" and J.L.durabilityNone or J.L.unknown end
    if not c.available or c.partial then return J.L.unknown end
    return #(c.items or {})==0 and J.L.durabilityEmpty or J.L.durabilityNone
end
function D.AverageText()
    local c=D.cache or {};if c.average==nil then return D.ValueText()end
    return D.PercentText(c.average)..(c.partial and "*" or "")
end
function D.Scan()
    local api,links=J.Resolve("GetInventoryItemDurability"),J.Resolve("GetInventoryItemLink")
    local c={items={},slots={},available=type(api)=="function",sum=0,count=0}
    for slot=1,19 do
        local linkOK,rawLink;if type(links)=="function" then linkOK,rawLink=pcall(links,"player",slot)end
        local link=linkOK and J.String(rawLink) or nil
        local ok,rawCur,rawMax
        if c.available then ok,rawCur,rawMax=pcall(api,slot);if not ok then J.Error("API:GetInventoryItemDurability");c.partial=true end end
        local cur,max=J.Number(rawCur),J.Number(rawMax)
        local known=linkOK and J.Public(rawLink) and (rawLink==nil or link~=nil)
        local row={slot=slot,link=link,linkKnown=known or false,kind="unknown",at=J.Epoch()};c.slots[slot]=row
        if ok and J.Public(rawCur) and J.Public(rawMax) then
            if cur and max and max>0 and cur>=0 and cur<=max then
                row.kind="durable";row.current,row.max=cur,max;row.percent=100*cur/max
                if not link then row.linkKnown=false end
                c.sum=c.sum+row.percent;c.count=c.count+1
                if c.minimum==nil or row.percent<c.minimum then c.minimum=row.percent;c.lowest=row end
            elseif known and ((rawCur==nil and rawMax==nil) or (cur==0 and max==0)) then
                row.kind=link and "none" or "empty"
            end
        elseif known and not link and not c.available then row.kind="empty" end
        if row.kind~="empty" then
            c.items[#c.items+1]=row;if row.kind=="unknown" then c.partial=true end
        end
    end
    if c.count>0 then c.average=c.sum/c.count end
    return c
end
function D.ResetWarnings()
    D.warningState={};D.pending={};D.lastNotification=nil;D.timerPending=false;D.timerSerial=(D.timerSerial or 0)+1
end
function D.ItemLabel(item)
    return item.link and J.Text(item.link):sub(1,65) or J.L.durabilitySlots[item.slot] or string.format(J.L.durabilitySlot,item.slot)
end
function D.Severity(item)
    local band=D.Band(item.percent);return band=="Broken" and 4 or band=="Red" and 3 or band=="Orange" and 2 or band=="Yellow" and 1 or 0
end
function D.Flush()
    if not J.cfg.durabilityWarning then D.pending={};return end
    if not next(D.pending) then return end
    local now=J.Now();local remaining=D.lastNotification and D.cooldown-(now-D.lastNotification) or 0
    if remaining>0 then
        if not D.timerPending and type(J.Resolve("C_Timer.After"))=="function" then
            D.timerPending=true;local serial=D.timerSerial
            J.Call("C_Timer.After",remaining,function()if serial==D.timerSerial then D.timerPending=false;D.Flush()end end)
        end
        return
    end
    local rows,unreadable={},{};local c=D.cache or {}
    for slot,pending in pairs(D.pending)do
        local item=c.slots and c.slots[slot]
        if item and item.percent~=nil and item.link==pending.link and D.Severity(item)>=pending.severity then rows[#rows+1]=item
        elseif item and item.kind=="unknown" then unreadable[slot]=pending end
    end
    D.pending=unreadable;if #rows==0 then return end
    table.sort(rows,function(a,b)if a.percent==b.percent then return a.slot<b.slot end;return a.percent<b.percent end)
    local parts={}
    for i=1,math.min(3,#rows)do
        local item=rows[i]
        parts[#parts+1]=item.percent==0 and string.format(J.L.durabilityBroken,D.ItemLabel(item)) or D.ItemLabel(item)..": "..D.PercentText(item.percent)
    end
    if #rows>3 then parts[#parts+1]=string.format(J.L.durabilityMore,#rows-3)end
    local text=J.L.durabilityWarningTitle.." "..table.concat(parts,"; ")
    local sent=false
    if J.cfg.durabilityWarnChat then J.Print(text);sent=true end
    if J.cfg.durabilityWarnScreen and J.UI and J.UI.Toast then J.UI.Toast(text,"durability");sent=true end
    if J.cfg.durabilityWarnSound and SOUNDKIT then
        local id=J.Number(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        if id and type(J.Resolve("PlaySound"))=="function" then J.Call("PlaySound",id,"Master");sent=true end
    end
    if sent then D.lastNotification=now end
end
function D.Warn()
    if not J.cfg.durabilityWarning then
        if D.warningEnabled then D.ResetWarnings()end;D.warningEnabled=false;return
    end
    if not D.warningEnabled then D.ResetWarnings();D.warningEnabled=true end
    for slot,item in pairs((D.cache or {}).slots or {})do
        if item.kind=="empty" or item.kind=="none" then D.warningState[slot]=nil;D.pending[slot]=nil
        elseif item.percent~=nil then
            local severity=D.Severity(item);local previous=D.warningState[slot]
            if not previous or previous.link~=item.link then previous={link=item.link,severity=0}end
            if severity>previous.severity then D.pending[slot]={link=item.link,severity=severity}end
            if severity==0 then D.pending[slot]=nil end
            D.warningState[slot]={link=item.link,severity=severity}
        end
        -- Unknown samples retain their last warning state; they never rearm it.
    end
    D.Flush()
end
function D.Tooltip(owner)
    if not GameTooltip then return end
    D.tooltipOwner=owner;local c=D.cache or {}
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT");GameTooltip:SetText(J.displayName.." · "..J.L.durability)
    GameTooltip:AddLine(string.format(J.L.durabilityHelp,J.cfg.durabilityGreen,J.cfg.durabilityOrange,J.cfg.durabilityRed),.8,.8,.8,true)
    GameTooltip:AddDoubleLine(J.L.durabilityAverage,D.AverageText(),1,1,1,1,1,1)
    GameTooltip:AddDoubleLine(J.L.durability,D.ValueText(),1,1,1,1,1,1)
    for _,item in ipairs(c.items or {})do
        local slot=J.L.durabilitySlots[item.slot] or string.format(J.L.durabilitySlot,item.slot)
        local label=slot..(item.link and ": "..J.Text(item.link) or "")
        local value=D.ValueText(item);local band,r,g,b=D.Band(item.percent)
        if item.percent~=nil then value=value..string.format(" (%.0f/%.0f)",item.current,item.max).." · "..J.L["durabilityBand"..band]end
        GameTooltip:AddDoubleLine(label,value,.9,.9,.9,r,g,b)
    end
    if c.partial then GameTooltip:AddLine(J.L.durabilityPartial,1,.75,.3,true)end
    GameTooltip:Show()
end
function D.Publish(c)
    for _,slot in ipairs({16,17})do
        local item=c.slots[slot];local old=D.baseline and D.baseline[slot]
        if old and item.linkKnown and old.linkKnown and old.link==item.link then D.baseline[slot]=J.Copy(item)end
    end
    D.cache=c;D.Warn();J.Refresh()
    if J.UI and J.UI.widget and J.UI.main then J.UI.WidgetRefresh()end
    if D.tooltipOwner and D.tooltipOwner:IsShown() then D.Tooltip(D.tooltipOwner)end
end
function D.Update()D.Publish(D.Scan())end
function D.Evidence(item)
    return {link=item.link,kind=item.kind,current=item.current,max=item.max,percent=item.percent,at=item.at}
end
function D.BeginRun(s,reload)
    local c=D.Scan();D.runID=s.id;D.baseline={}
    s.equipmentChanges=s.equipmentChanges or {};s.equipmentInitial=s.equipmentInitial or {}
    for _,slot in ipairs({16,17})do
        local item=c.slots[slot];D.baseline[slot]=J.Copy(item)
        if not reload then s.equipmentInitial[slot]=D.Evidence(item)end
    end
    if reload then s.flags.equipmentReloadGap=true end
    D.Publish(c)
end
function D.RecordChanges(s,c)
    if D.runID~=s.id or not D.baseline then D.BeginRun(s);return end
    for _,slot in ipairs({16,17})do
        local before,after=D.baseline[slot],c.slots[slot]
        if before.linkKnown and after.linkKnown and before.link~=after.link then
            s.equipmentChanges=s.equipmentChanges or {}
            if #s.equipmentChanges<200 then
                local elapsed=s.elapsed+(s.status=="running" and J.Sessions.last and math.max(0,J.Now()-J.Sessions.last) or 0)
                s.equipmentChanges[#s.equipmentChanges+1]={at=J.Epoch(),elapsed=elapsed,status=s.status,slot=slot,before=D.Evidence(before),after=D.Evidence(after),source="equipment_event"}
            else s.flags.equipmentChangesTruncated=true end
        elseif not after.linkKnown or not before.linkKnown then s.flags.equipmentUnavailable=true end
        if after.linkKnown then D.baseline[slot]=J.Copy(after)end
    end
end
function D.EquipmentChanged(slot)
    slot=J.Number(slot);if not slot or slot~=math.floor(slot) or slot<1 or slot>19 then return end
    local s=J.Sessions.Active();if s and s.status=="stopped" then s=nil end
    if not D.Visible() and not J.cfg.durabilityWarning and not s then return end
    local c=D.Scan();if s then D.RecordChanges(s,c)end;D.Publish(c)
end
function D.Enable()
    J.Off("liveDurability")
    -- Weapon/sword/shield changes are still recorded when all visual rows are off.
    J.On("PLAYER_EQUIPMENT_CHANGED","liveDurability",D.EquipmentChanged)
    local config=table.concat({J.cfg.durabilityGreen,J.cfg.durabilityOrange,J.cfg.durabilityRed},":")
    if config~=D.warningConfig then D.ResetWarnings();D.warningConfig=config end
    if not J.cfg.durabilityWarning then D.ResetWarnings();D.warningEnabled=false end
    if not D.Visible() and not J.cfg.durabilityWarning then
        if D.tooltipOwner and GameTooltip then GameTooltip:Hide()end
        D.cache=nil;D.tooltipOwner=nil;return
    end
    J.On("UPDATE_INVENTORY_DURABILITY","liveDurability",D.Update)
    J.On("PLAYER_ENTERING_WORLD","liveDurability",D.Update)
    D.Update()
end
