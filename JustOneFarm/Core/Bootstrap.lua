local addonName, J = ...
J.addonID, J.schema = addonName, 2
J.displayName = "Just One Farm"
J.errors, J.events, J.modules = {}, {}, {}
local unpack = unpack or table.unpack
function J.Resolve(path)
    local v = _G
    for part in path:gmatch("[^.]+") do
        if type(v) ~= "table" then return nil end
        v = v[part]
    end
    return v
end
function J.Public(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    if not ok or secret then return false end
    if type(canaccessvalue) == "function" then
        local good, accessible = pcall(canaccessvalue, v)
        if not good or not accessible then return false end
    end
    return true
end
function J.Readable(t)
    if not J.Public(t) or type(t) ~= "table" then return false end
    if type(canaccesstable) ~= "function" then return false end
    local ok, v = pcall(canaccesstable, t)
    return ok and v == true
end
function J.Field(t, k)
    if not J.Readable(t) then return nil end
    local ok, v = pcall(function() return t[k] end)
    if ok and J.Public(v) then return v end
end
function J.Number(v)
    if J.Public(v) and type(v) == "number" and v == v and math.abs(v) <= 9007199254740991 then return v end
end
function J.String(v)
    if J.Public(v) and type(v) == "string" then return v end
end
function J.Call(path, ...)
    local f = J.Resolve(path)
    if type(f) ~= "function" then return nil end
    local r = {pcall(f, ...)}
    if not r[1] then J.Error("API:" .. path); return nil end
    -- Preserve return positions, including nil holes. Callers must guard each value.
    return unpack(r, 2, 24)
end
function J.Error(code)
    J.errors[code] = (J.errors[code] or 0) + 1
    if J.db then J.db.errors = J.errors end
end
function J.Now() return J.Number(J.Call("GetTime")) or 0 end
function J.Epoch() return J.Number(J.Call("GetServerTime")) or J.Number(J.Call("time")) or 0 end
function J.InCombat() local v=J.Call("InCombatLockdown");if not J.Public(v) then return true end;return v==true end
function J.Copy(v)
    if type(v) ~= "table" then return v end
    local out = {}; for k, x in pairs(v) do out[k] = J.Copy(x) end; return out
end
function J.Clamp(n, low, high) return math.max(low, math.min(high, n)) end
function J.Copper(n)
    if type(n) ~= "number" or n ~= n or math.abs(n) > 1000000000000 then return nil end
    return math.floor(n + 0.5)
end
function J.Money(n)
    if type(n) ~= "number" or n ~= n then return J.L.unknown end
    local sign = n < 0 and "-" or ""; n = math.floor(math.abs(n))
    return string.format("%s%dg %02ds %02d%s", sign, math.floor(n/10000), math.floor(n/100)%100, n%100, J.L.copper)
end
function J.Duration(n)
    n = math.max(0, math.floor(n or 0)); return string.format("%02d:%02d:%02d", math.floor(n/3600), math.floor(n/60)%60, n%60)
end
function J.Text(s)
    return tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|r", ""):gsub("[%c]", " "):sub(1, 200)
end
function J.Print(s) if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffc7a86c" .. J.displayName .. "|r  " .. tostring(s)) end end
function J.On(event, owner, fn)
    J.events[event] = J.events[event] or {}; J.events[event][owner] = fn
    if J.frame then
        local ok = pcall(J.frame.RegisterEvent, J.frame, event)
        if not ok then J.Error("EVENT:" .. event) end
    end
end
function J.Off(owner)
    for event, listeners in pairs(J.events) do
        listeners[owner] = nil
        if not next(listeners) and J.frame then J.frame:UnregisterEvent(event) end
    end
end
function J.Emit(event, ...)
    for _, fn in pairs(J.events[event] or {}) do
        local ok = pcall(fn, ...); if not ok then J.Error("HANDLER:" .. event) end
    end
end
function J.Refresh() if J.UI then J.UI.dirty=true end end
function J.Count(section,key,n)
    if not J.db then return end
    J.db.diagnostics=J.db.diagnostics or {};local d=J.db.diagnostics
    d[section]=d[section] or {};d[section][key]=(d[section][key] or 0)+(n or 1)
end
function J.MoneyUI(n)
    if type(n)~="number" then return J.L.unknown end
    local f=J.Resolve("GetCoinTextureString");if type(f)=="function" then local ok,v=pcall(f,math.floor(math.abs(n)));if ok and J.String(v) then return (n<0 and "-" or "")..v end end
    return J.Money(n)
end
function J.FormatNumber(n)
    if type(n)~="number" then return J.L.unknown end
    local sign=n<0 and "-" or "";local text=tostring(math.floor(math.abs(n)+.5))
    local sep=J.L==J.locales.deDE and "." or ","
    local reversed=text:reverse():gsub("(%d%d%d)","%1"..sep):reverse()
    if reversed:sub(1,1)==sep then reversed=reversed:sub(2) end
    return sign..reversed
end
function J.Date(at,seconds)
    local pattern=J.L==J.locales.deDE and "%d.%m.%Y %H:%M" or "%Y-%m-%d %H:%M"
    local text=J.String(J.Call("date",pattern..(seconds and ":%S" or ""),at))
    return text or tostring(at or "?")
end
function J.SetOption(key,value)
    if key=="priceSource" and not ({auto=true,auctioneer=true,internal=true,manual=true,custom=true})[value] then return false end
    if J.DE and J.DE.pending and (key=="disenchant" or key=="observationsEnabled") then return false end
    if key=="durabilityGreen" or key=="durabilityOrange" or key=="durabilityRed" then
        local proposed=J.Copy(J.cfg);proposed[key]=value;if not J.ValidDurabilityThresholds(proposed) then return false end
    end
    local measured={damage=true,healing=true,defensive=true,resources=true,gear=true,inventory=true,disenchant=true}
    if measured[key] and J.cfg[key]~=value then J.Sessions.Pause() end
    J.cfg[key]=value
    J.tooltipCache={}
    if key=="language" then J.SetLocale(value) end
    if measured[key] or key=="scanner" then J.ApplyModules()
    elseif key:match("^durability") or key=="widgetDurability" or key=="widgetDurabilityBar" or key=="widgetMainHand" or key=="widgetOffHand" then J.Durability.Enable() end
    J.Refresh();return true
end
J.version=J.String(J.Call("C_AddOns.GetAddOnMetadata",J.addonID,"Version")) or J.String(J.Call("GetAddOnMetadata",J.addonID,"Version")) or "?"
