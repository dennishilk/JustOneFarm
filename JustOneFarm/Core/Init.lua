local name, J = ...
local function amount(text)
    local n=tonumber(text);if n and n>=0 and n<=1000000000000 and n==math.floor(n) then return n end
end
local function linked(text)
    local a,b=text:find("|Hitem:.-|h.-|h");if not a then a,b=text:find("item:[%d:%-]+") end
    if not a then return nil end
    return text:sub(a,b),(text:sub(b+1):gsub("|r",""):match("^%s*(.-)%s*$"))
end
function J.ApplyModules()
    J.SetLocale(J.cfg.language)
    J.Prices.Enable();J.Combat.Enable();J.Resources.Enable();J.Gear.Enable();J.Durability.Enable()
    J.SetupTooltip();J.Refresh()
end
function J.Command(input)
    if J.readOnly or not J.cfg then J.Print(J.L.unavailable);return end
    local cmd,rest=(input or ""):match("^%s*(%S*)%s*(.-)%s*$");cmd=cmd:lower()
    local tabs={loot="loot",damage="damage",healing="healing",defensive="defensive",history="history",compare="compare",prices="prices",config="settings",diagnostics="diagnostics",resources="resources",inventory="inventory",about="about"}
    if cmd=="" then if J.UI.main:IsShown() then J.UI.main:Hide() else J.UI.Show() end;return end
    if cmd=="help" then J.Print(J.L.help);return end
    if cmd=="status" then local s=J.Sessions.Active();local b=s and J.Model.Summary(s);J.Print(b and J.Duration(s.elapsed).." · "..J.L.net..": "..J.Money(b.net) or J.L.noSession);return end
    if tabs[cmd] then J.UI.Show(tabs[cmd]);return end
    if cmd=="export" then
        J.Sessions.Tick();local fmt=rest~="" and rest or "markdown"
        if fmt~="markdown" and fmt~="text" and fmt~="csv" and fmt~="json" then J.Print(J.L.invalid);return end
        J.UI.TextWindow(J.Export.Report(J.UI.Session(),fmt,J.UI.anonymous));return
    end
    if cmd=="anonymous" then J.UI.anonymous=rest~="off";return end
    if cmd=="settings" and rest=="export" then J.UI.TextWindow(J.Export.Settings(),J.L.settingsExport);return end
    if J.InCombat() and (cmd=="market" or cmd=="profile" or cmd=="settings" or cmd=="set") then J.Print(J.L.combatBlocked);return end
    if J.DE.pending and (cmd=="profile" or cmd=="settings" or cmd=="set" or cmd=="market") then J.Print(J.L.capturePending);return end
    local s=J.Sessions.Active();local ok=false;local message=J.L.invalid
    if cmd=="start" then ok=J.Sessions.Start()
    elseif cmd=="pause" then ok=J.Sessions.Pause()
    elseif cmd=="resume" then ok=J.Sessions.Resume()
    elseif cmd=="stop" then ok=J.Sessions.Stop()
    elseif cmd=="save" then ok=J.Sessions.Save(true);message=J.L.saved
    elseif cmd=="reset" then ok=J.Sessions.Reset(rest=="discard")
    elseif cmd=="disenchant" then
        if rest=="confirm" then ok=J.DE.Finish() elseif rest=="cancel" then J.DE.Cancel();ok=true else local link=linked(rest);ok=J.DE.Arm(link) end
    elseif cmd=="sale" and s then
        local link,tail=linked(rest);local qty,copper=(tail or ""):match("^(%d+)%s+(%d+)$")
        if qty and copper then ok=J.Model.Sell(s,J.Prices.Key(link),tonumber(qty),tonumber(copper));message=J.L.saleLogged end
    elseif cmd=="return" and s then
        local link,tail=linked(rest);local qty=amount(tail)
        if qty then ok=J.Model.Return(s,J.Prices.Key(link),qty) end
    elseif (cmd=="repair" or cmd=="guildrepair") and s then
        local n=amount(rest);if n then ok=J.Model.Repair(s,n,cmd=="guildrepair");message=J.L.repairLogged end
    elseif cmd=="estimate" and s then local n=amount(rest);if n then s.repairs.estimated=n;ok=true end
    elseif cmd=="consume" and s and J.cfg.consumables then
        local n=amount(rest);if n then s.consumables=s.consumables+n;J.Model.Ledger(s,"consumable",-n);ok=true;message=J.L.costLogged end
    elseif cmd=="use" and s and J.cfg.consumables then
        local link,tail=linked(rest);local qty=amount(tail)
        if qty then ok=J.Model.Consume(s,J.Prices.Key(link),qty);message=J.L.costLogged end
    elseif cmd=="cost" and s then
        local n=amount(rest);if n then s.costs=s.costs+n;J.Model.Ledger(s,"cost",-n);ok=true;message=J.L.costLogged end
    elseif cmd=="price" then local link,tail=linked(rest);local n=amount(tail);if n then ok=J.Prices.Set(link,n);message=J.L.priceLogged end
    elseif cmd=="basis" then
        local link,tail=linked(rest);local n=amount(tail);local key=J.Prices.Key(link)
        if key and n then J.char.basis=J.char.basis or {};J.char.basis[key]=n;ok=true end
    elseif cmd=="market" and rest:match("^[%w_%-]+$") and #rest<=40 then J.cfg.market=rest;ok=true
    elseif cmd=="scan" then local why;ok,why=J.Prices.Scan();message=why or ""
    elseif cmd=="cancel" then J.Prices.Cancel();ok=true
    elseif cmd=="fee" then local n=amount(rest);if n and n<=10000 then J.cfg.feeBps=n;ok=true end
    elseif cmd=="retention" then
        local count,days=rest:match("^(%d+)%s+(%d+)$");count,days=tonumber(count),tonumber(days)
        if count and days and count>=1 and count<=500 and days>=1 and days<=3650 then J.cfg.historyLimit=count;J.cfg.historyDays=days;J.Prune();ok=true end
    elseif cmd=="method" and (rest=="lowest" or rest=="median" or rest=="robust") then J.cfg.priceMethod=rest;ok=true
    elseif cmd=="providers" then
        local valid={manual=true,own=true,auctionator=true,tsm=true,auctioneer=true};local order={};local seen={}
        ok=true;for provider in rest:gmatch("[^,%s]+") do if not valid[provider] or seen[provider] then ok=false;break end;order[#order+1]=provider;seen[provider]=true end
        if #order==0 then ok=false end;if ok then J.cfg.providerOrder=order;J.cfg.priceSource="custom" end
    elseif cmd=="profile" then
        local action,label=rest:match("^(%S+)%s+(.+)$");if action and label then ok=J.Profile(label,action);message=J.L.profileSaved end
    elseif cmd=="settings" then local text=rest:match("^import%s+(.+)$");if text then ok=J.Export.Import(text);message=J.L.settingsImported end
    elseif cmd=="set" then
        local key,value=rest:match("^(%w+)%s+(%S+)$")
        if key and J.defaults[key]~=nil and type(J.defaults[key])~="table" then ok=J.Export.Import("JOF1;"..key.."="..value) end
    elseif cmd=="filter" then
        local field,value=rest:match("^(%S+)%s+(%S+)$")
        if field=="quality" then local n=tonumber(value);if value=="all" then J.UI.minQuality=nil;ok=true elseif n and n>=0 and n<=7 then J.UI.minQuality=n;ok=true end
        elseif field=="source" then J.UI.sourceFilter=value~="all" and value or nil;ok=true end
    elseif cmd=="compact" then J.UI.main:Hide();J.cfg.widget=true;ok=true
    elseif cmd=="full" then J.UI.Show();ok=true
    end
    if ok then
        if s and s.status=="stopped" and (cmd=="repair" or cmd=="guildrepair" or cmd=="sale" or cmd=="consume" or cmd=="use" or cmd=="cost" or cmd=="estimate" or cmd=="return") then J.Sessions.Save() end
        if message~=J.L.invalid and message~="" then J.Print(message) end
    else J.Print(message) end
    J.Refresh()
end
local frame=CreateFrame("Frame");J.frame=frame
frame:SetScript("OnEvent",function(_,event,...)J.Emit(event,...)end)
J.On("PLAYER_LOGIN","init",function()
    if not J.InitDB() then return end
    J.db.meterEpoch=(J.db.meterEpoch or 0)+1;J.Combat.epoch=J.db.meterEpoch
    J.Sessions.Enable();J.Inventory.Enable();J.Repairs.Enable();J.ApplyModules();J.Sessions.Login();J.Combat.Baseline();J.UI.Init()
    if J.cfg.loginMessage then J.Print(J.displayName.." · v"..J.version.." · /jof help") end
end)
SLASH_JUSTONEFARM1="/jof"
SlashCmdList["JUSTONEFARM"]=J.Command
