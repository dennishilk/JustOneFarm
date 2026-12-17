local _, J = ...
local I={};J.Inventory=I
-- Client-localized format strings, matched only against self-loot templates.
function J.FormatPattern(fmt)
    if type(fmt)~="string" then return nil end
    fmt=fmt:gsub("%%[1-9]%$", "%%")
    local pattern=fmt:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])","%%%1")
    pattern=pattern:gsub("%%%%s","(.+)"):gsub("%%%%d","(%%d+)")
    return "^"..pattern.."$"
end
function I.Snapshot()
    local out,slots,equipped={},{},{};local complete=true
    if not J.Resolve("C_Container.GetContainerNumSlots") then return nil end
    for bag=0,(NUM_BAG_SLOTS or 4)+(NUM_REAGENTBAG_SLOTS or 1) do
        local n=J.Number(J.Call("C_Container.GetContainerNumSlots",bag))
        if n then for slot=1,n do
            local info=J.Call("C_Container.GetContainerItemInfo",bag,slot)
            if not J.Public(info) then complete=false
            elseif type(info)=="table" then
                local link=J.String(J.Field(info,"hyperlink"));local count=J.Number(J.Field(info,"stackCount"));local key=J.Prices.Key(link)
                if key and count then out[key]=(out[key] or 0)+count;slots[bag..":"..slot]={key=key,link=link,count=count,bound=J.Field(info,"isBound")} else complete=false end
            end
        end else complete=false end
    end
    for slot=1,19 do
        local link=J.String(J.Call("GetInventoryItemLink","player",slot));local key=J.Prices.Key(link)
        if key then out[key]=(out[key] or 0)+1;equipped[slot]=key end
    end
    if not complete then return nil end
    return out,slots,equipped
end
function I.Bindings(equipped)
    I.bindingCache=J.Prices.BindingIndex(I.slots)
    if J.InCombat() or type(J.Resolve("C_Item.IsBound"))~="function" or type(J.Resolve("ItemLocation.CreateFromEquipmentSlot"))~="function" then return end
    for slot,key in pairs(equipped or {}) do
        local loc=J.Call("ItemLocation.CreateFromEquipmentSlot",ItemLocation,slot)
        if J.Readable(loc) then local bound=J.Call("C_Item.IsBound",loc)
            if J.Public(bound) and bound==true then I.bindingCache.values[key]=true end
        end
    end
end
function I.Baseline() local equipped;I.last,I.slots,equipped=I.Snapshot();I.Bindings(equipped);I.money=J.Number(J.Call("GetMoney"));I.context=I.context or {} end
function I.Reconcile()
    local now,slots,equipped=I.Snapshot();if not now then J.Error("INVENTORY_INCOMPLETE");return end
    local s=J.Sessions.Recording()
    if s and I.last then
        for key,count in pairs(I.last) do
            local removed=count-(now[key] or 0)
            if removed>0 then local n=J.Model.Outflow(s,key,removed);if n>0 then J.Count("loot","outflow",n) end end
        end
    end
    I.last,I.slots=now,slots;I.Bindings(equipped);J.tooltipCache={}
    local active=J.Sessions.Active()
    if active and active.status~="stopped" then for _,lot in pairs(active.lots) do if lot.held>0 then local bound=J.Prices.Binding(lot.link,{bindType=lot.bindType,equip=lot.equip});if bound~=nil then lot.bound=bound end end end end
    J.Refresh()
end
function I.Context(kind,open) I.context=I.context or {};I.context[kind]=open or nil end
function I.Parse(message)
    message=J.String(message);if not message then return nil,"unreadable" end
    message=message:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
    local first,last=message:find("|Hitem:.-|h.-|h")
    if not first then return nil,"no_item_link" end
    local link=message:sub(first,last);local suffix=message:sub(last+1)
    local count=1
    if suffix:match("^%s*[xX]") or suffix:match("^%s*×") then
        local n=suffix:match("^%s*[xX]%s*(%d+)%s*%.?%s*$") or suffix:match("^%s*×%s*(%d+)%s*%.?%s*$")
        if not n then return nil,"invalid_quantity" end;count=tonumber(n)
    elseif not suffix:match("^%s*%.?%s*$") then return nil,"unrecognized_suffix" end
    local single=message:sub(1,last):gsub("%.%s*$","")
    for _,template in ipairs({"LOOT_ITEM_SELF","LOOT_ITEM_CREATED_SELF","LOOT_ITEM_PUSHED_SELF"}) do
        local fmt=_G[template]
        if type(fmt)=="string" then
            fmt=fmt:gsub("%.%s*$","")
            local p=J.FormatPattern(fmt)
            if single:match(p) then
                if not count or count<1 or count>100000 or count~=math.floor(count) then return nil,"invalid_quantity" end
                return {link=link,key=J.Prices.Key(link),count=count,template=template}
            end
        end
    end
    -- Some locales provide only a multiple template; retain the official parser fallback.
    for _,template in ipairs({"LOOT_ITEM_SELF_MULTIPLE","LOOT_ITEM_CREATED_SELF_MULTIPLE","LOOT_ITEM_PUSHED_SELF_MULTIPLE"}) do
        local fmt=_G[template];local p=J.FormatPattern(fmt)
        if p then local a,b=message:match(p);if a then
            local n=tonumber(a) or tonumber(b) or count
            return {link=link,key=J.Prices.Key(link),count=n,template=template}
        end end
    end
    return nil,"not_self_template"
end
function I.LootMessage(message)
    local s=J.Sessions.Recording();if not s then return end
    J.Count("loot","events")
    local receipt,why=I.Parse(message)
    if not receipt or not receipt.key then
        J.Count("loot",why or "unparsed");if why=="invalid_quantity" or why=="unrecognized_suffix" then s.flags.lootUnresolved=true end;return
    end
    J.Count("loot","parsed");J.Count("loot","quantity",receipt.count)
    local link,key,count=receipt.link,receipt.key,receipt.count
    if J.DE and J.DE.pending then J.DE.Material(key,link,count);return end
    if I.deUntil and J.Now()<I.deUntil then
        J.Model.Acquire(s,key,count,J.Prices.Info(link,"deSource"),"external");s.flags.unassignedDE=true;return
    end
    local blocked=I.context and next(I.context)
    local created=receipt.template:find("CREATED",1,true)
    local pushed=receipt.template:find("PUSHED",1,true)
    -- An official self-LOOT receipt is evidence even when AutoLoot closed the window first.
    local excluded=blocked or created or (pushed and not I.lootOpen)
    local source=excluded and "otherSource" or (I.gatherUntil and J.Now()<I.gatherUntil and "gatherSource" or "lootSource")
    local info=J.Prices.Info(link,source);info.price=J.Prices.Quote(link)
    info.bound=J.Prices.Binding(link,info)
    if not excluded and not s.lots[key] then info.disenchant=J.DE.Snapshot(link,info) end
    local lot=J.Model.Acquire(s,key,count,info,excluded and "external" or "farm")
    if lot then lot.lastReceipt=J.Epoch();lot.itemID=J.Prices.ID(link) end
    J.Count("loot",excluded and "excluded" or "accepted",count)
    if J.Goals then J.Goals.Check(s) end
    J.Refresh()
end
function I.MoneyText(message)
    message=J.String(message);if not message then return nil end
    local total,found=0,false
    for _,row in ipairs({{"GOLD_AMOUNT",10000},{"SILVER_AMOUNT",100},{"COPPER_AMOUNT",1}}) do
        local fmt=_G[row[1]];local p=J.FormatPattern(fmt)
        if p then
            local n=message:match(p:sub(2,-2));n=tonumber(n)
            if n then total=total+n*row[2];found=true end
        end
    end
    return found and total or nil
end
function I.Raw(message)
    local s=J.Sessions.Recording();if not s then return end
    message=J.String(message);if not message then return end
    -- CHAT_MSG_MONEY carries looted money. Reject refunds and unrelated templates.
    for _,key in ipairs({"YOU_LOOT_MONEY","LOOT_MONEY_SPLIT","LOOT_MONEY_SPLIT_GUILD","YOU_LOOT_MONEY_GUILD"}) do
        local p=J.FormatPattern(_G[key]);if p then
            local money=message:match(p)
            if money then local amount=I.MoneyText(money);if amount then J.Model.Ledger(s,"raw",amount);if J.Goals then J.Goals.Check(s) end;J.Refresh() end;return end
        end
    end
    s.flags.unparsedMoney=true
end
function I.Wallet()
    local money=J.Number(J.Call("GetMoney"));if not money then return end
    local s=J.Sessions.Recording()
    if s and I.money and money~=I.money then
        s.wallet[#s.wallet+1]={at=J.Epoch(),delta=money-I.money}
        if #s.wallet>200 then table.remove(s.wallet,1);s.flags.walletTruncated=true end
    end
    I.money=money
end
function I.PricesReady(itemID)
    local s=J.Sessions.Active();if not s or s.status=="stopped" then return end
    if not J.Public(itemID) then return end;itemID=J.Number(itemID)
    for key,l in pairs(s.lots) do
        if (not itemID or J.Prices.ID(l.link)==itemID) and (not l.name or l.vendor==nil) then
            local info=J.Prices.Info(l.link,l.source)
            l.name,l.icon,l.quality=info.name,info.icon,info.quality
            if info.vendor~=nil then l.vendor=info.vendor end
        end
    end
    J.Refresh()
end
function I.Enable()
    I.Baseline()
    J.On("CHAT_MSG_LOOT","loot",I.LootMessage);J.On("CHAT_MSG_MONEY","loot",I.Raw)
    J.On("PLAYER_MONEY","loot",I.Wallet);J.On("BAG_UPDATE_DELAYED","loot",I.Reconcile)
    J.On("PLAYER_REGEN_ENABLED","loot",I.Reconcile)
    J.On("GET_ITEM_INFO_RECEIVED","loot",I.PricesReady)
    J.On("LOOT_OPENED","loot",function()I.lootOpen=true;I.lastLootAt=J.Now()
        if I.awaitDEWindow then I.awaitDEWindow=nil;I.deWindow=true;I.deUntil=J.Now()+5
        elseif not J.DE.pending then I.deWindow=nil;I.deUntil=nil end
    end)
    J.On("LOOT_CLOSED","loot",function()I.lootOpen=false;I.lastLootAt=J.Now();if I.deWindow then I.deUntil=J.Now()+.3;I.deWindow=nil end end)
    for _,pair in ipairs({{"BANKFRAME_OPENED","BANKFRAME_CLOSED","bank"},{"GUILDBANKFRAME_OPENED","GUILDBANKFRAME_CLOSED","guild"},{"TRADE_SHOW","TRADE_CLOSED","trade"},{"MAIL_SHOW","MAIL_CLOSED","mail"},{"MERCHANT_SHOW","MERCHANT_CLOSED","merchant"},{"AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","auction"}}) do
        local kind=pair[3];J.On(pair[1],"loot",function()I.Context(kind,true) end);J.On(pair[2],"loot",function()I.Context(kind,false) end)
    end
    J.On("UNIT_SPELLCAST_SUCCEEDED","loot",function(unit,cast,spell)
        if J.String(unit)~="player" then return end
        spell=J.Number(spell)
        if spell==13262 then I.deUntil=J.Now()+5;I.awaitDEWindow=not I.lootOpen;I.deWindow=I.lootOpen;if J.DE and J.DE.pending then J.DE.pending.cast=true end
        elseif spell==8613 or spell==8617 or spell==8618 or spell==2575 or spell==2576 or spell==356 then I.gatherUntil=J.Now()+15 end
    end)
    J.On("MERCHANT_SHOW","repairs",function()J.RepairQuote=J.Number(J.Call("GetRepairAllCost"));local s=J.Sessions.Active();if s then s.repairs.merchantQuote=J.RepairQuote end;J.Refresh() end)
    J.On("UPDATE_INVENTORY_DURABILITY","repairs",function()
        local s=J.Sessions.Recording();if not s then return end
        s.durability=s.durability or {}
        for slot=1,19 do local cur,max=J.Call("GetInventoryItemDurability",slot);cur,max=J.Number(cur),J.Number(max)
            if cur and max then s.durability[slot]={current=cur,max=max,at=J.Epoch()} end
        end
        if I.context.merchant then J.RepairQuote=J.Number(J.Call("GetRepairAllCost"));s.repairs.merchantQuote=J.RepairQuote end
    end)
end
