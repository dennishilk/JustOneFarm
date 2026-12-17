local _, J = ...
local P={emptyPriceRows={}};J.Prices=P
function P.Key(link)
    local s=J.String(link);if not s then return nil end
    local payload=s:match("item:([%d:%-]+)");if not payload then return nil end
    local fields={};for value in (payload..":"):gmatch("(.-):") do fields[#fields+1]=value=="" and "0" or value end
    if not tonumber(fields[1]) or tonumber(fields[1])<1 then return nil end
    -- Link-level, specialization and unique instance identity do not distinguish sale variants.
    for _,i in ipairs({8,9,10}) do if fields[i] then fields[i]="0" end end
    while #fields>1 and fields[#fields]=="0" do fields[#fields]=nil end
    return "item:"..table.concat(fields,":")
end
function P.Stored(map,key)
    if not map then return nil end
    if map[key] then return map[key] end
    P.index=P.index or {};local cache=P.index[map]
    if not cache then
        cache={};for old,value in pairs(map) do
            local canonical=P.Key(old)
            if canonical then
                if cache[canonical]==false or (cache[canonical] and cache[canonical]~=value) then cache[canonical]=false else cache[canonical]=value end
            end
        end;P.index[map]=cache
    end
    return cache[key] or nil
end
function P.ID(link) return tonumber((link or ""):match("item:(%d+)")) end
function P.Market()
    -- Explicit label required where realm identity is withheld. Never infer layers.
    return J.cfg.market or "UNCONFIGURED"
end
function P.Info(link,source)
    local name,canonical,q,level,req,kind,sub,stack,equip,icon,vendor,classID,subclassID,bindType,expansion=J.Call("C_Item.GetItemInfo",link)
    if not J.String(name) and type(GetItemInfo)=="function" then name,canonical,q,level,req,kind,sub,stack,equip,icon,vendor,classID,subclassID,bindType,expansion=J.Call("GetItemInfo",link) end
    return {link=link,name=J.String(name) or J.Text(link),cached=J.String(name)~=nil,quality=J.Number(q),icon=J.Number(icon),vendor=J.Number(vendor),level=J.Number(level),equip=J.String(equip),classID=J.Number(classID),subclassID=J.Number(subclassID),bindType=J.Number(bindType),expansion=J.Number(expansion),source=source or "unknownSource"}
end
function P.BindingIndex(slots)
    local values={};for _,slot in pairs(slots or {}) do if slot.bound==true then values[slot.key]=true elseif slot.bound==false and values[slot.key]~=true then values[slot.key]=false end end
    return {slots=slots,values=values}
end
function P.Binding(link,info)
    if info and (info.bindType==1 or info.bindType==4) then return true end
    local key=P.Key(link);local inventory=J.Inventory
    if inventory and (not inventory.bindingCache or inventory.bindingCache.slots~=inventory.slots) then inventory.bindingCache=P.BindingIndex(inventory.slots) end
    local bound=inventory and inventory.bindingCache.values[key]
    if bound~=nil then return bound end
    if info and info.bindType==0 then return false end
end
function P.Auctioneer(link)
    if type(J.Resolve("Auctioneer.Statistics"))~="function" or J.InCombat() then return nil end
    local info=P.Info(link);local itemKey
    if info.equip=="" then itemKey=P.ID(link)
    elseif J.Inventory and J.Inventory.slots and type(ItemLocation)=="table" then
        local wanted=P.Key(link)
        for address,slot in pairs(J.Inventory.slots) do
            if slot.key==wanted then
                local bag,index=address:match("^(%d+):(%d+)$")
                local loc=J.Call("ItemLocation.CreateFromBagAndSlot",ItemLocation,tonumber(bag),tonumber(index))
                if J.Readable(loc) then local candidate=J.Call("C_AuctionHouse.GetItemKeyFromItem",loc);if J.Readable(candidate) then itemKey=candidate;break end end
            end
        end
    end
    if not itemKey and info.equip and info.equip~="" and type(J.Resolve("ItemLocation.CreateFromEquipmentSlot"))=="function" then
        for slot=1,19 do if P.Key(J.Call("GetInventoryItemLink","player",slot))==P.Key(link) then
            local loc=J.Call("ItemLocation.CreateFromEquipmentSlot",ItemLocation,slot)
            if J.Readable(loc) then local native=J.Call("C_AuctionHouse.GetItemKeyFromItem",loc);if J.Readable(native) then itemKey=native;break end end
        end end
    end
    if not itemKey then return nil end
    local stats=J.Call("Auctioneer.Statistics",Auctioneer,itemKey)
    if not J.Readable(stats) then return nil end
    local candidates={}
    for i=1,32 do
        local stat=J.Field(stats,i);if not stat then break end
        local label=J.String(J.Field(stat,"name"));local best=J.Field(stat,"Best")
        if label and type(best)=="function" then candidates[#candidates+1]={label=label,stat=stat,best=best} end
    end
    table.sort(candidates,function(a,b)return a.label<b.label end)
    for _,row in ipairs(candidates) do
        local ok,value,metric=pcall(row.best,row.stat);value=J.Number(value)
        if ok and value and value>=0 and J.Copper(value) then return value,row.label..":"..(J.String(metric) or "Best") end
    end
end
function P.Order()
    local mode=J.cfg.priceSource
    if mode=="custom" then return J.cfg.providerOrder end
    if mode=="manual" then return {"manual","own"} end
    if mode=="internal" then return {"manual","own","auctioneer","auctionator","tsm"} end
    return {"manual","auctioneer","auctionator","tsm","own"}
end
function P.Status()
    local providers={
        auctioneer=type(J.Resolve("Auctioneer.Statistics"))=="function" or type(J.Resolve("AucAdvanced.API.GetMarketValue"))=="function",
        auctionator=type(J.Resolve("Auctionator.API.v1.GetAuctionPriceByItemLink"))=="function",
        tsm=type(J.Resolve("TSM_API.GetCustomPriceValue"))=="function",
    }
    local last=P.lastQuote
    if last and (last.market~=P.Market() or last.mode~=J.cfg.priceSource) then last=nil end
    return {mode=J.cfg.priceSource,providers=providers,order=P.Order(),last=last}
end
function P.OwnedNativeKey(key)
    if J.InCombat() or not J.Inventory or not J.Inventory.slots or type(ItemLocation)~="table" or type(J.Resolve("C_AuctionHouse.GetItemKeyFromItem"))~="function" then return nil end
    local found
    for address,slot in pairs(J.Inventory.slots)do
        if slot.key==key then
            local bag,index=address:match("^(%d+):(%d+)$")
            if bag then
                local loc=J.Call("ItemLocation.CreateFromBagAndSlot",ItemLocation,tonumber(bag),tonumber(index))
                if J.Readable(loc) then
                    local native=J.Call("C_AuctionHouse.GetItemKeyFromItem",loc);local token=P.NativeKey(native)
                    if token then if found and found~=token then return nil end;found=token end
                end
            end
        end
    end
    return found
end
function P.OwnQuote(key,link)
    local old=P.Stored(J.db.prices[P.Market()],key)
    local snapshot=J.db.browsePrices and J.db.browsePrices[P.Market()]
    local token=snapshot and snapshot.byCanonical and snapshot.byCanonical[key]
    if snapshot and not token then token=P.OwnedNativeKey(key)end
    local browse=token and snapshot.rows[token]
    if browse and (not old or (browse.at or 0)>=(old.at or 0)) then return browse.lowest,browse.at,false,"browse_minimum"end
    if old then return old[J.cfg.priceMethod] or old.median,old.at,true,"replicate_"..J.cfg.priceMethod end
end
function P.DisplayRows()
    local market=P.Market();local snapshot=J.db.browsePrices and J.db.browsePrices[market]
    if snapshot and P.ScanMeta(market).successMethod=="browse" then return snapshot.rows end
    return J.db.prices[market] or P.emptyPriceRows
end
function P.DisplayPrice(row)
    return row.scope=="browse_summary_minimum" and row.lowest or row[J.cfg.priceMethod]
end
-- Build only the visible top 150 prices; large catalogs yield between bounded chunks.
function P.Catalog(query,sort,descending)
    local source=P.DisplayRows();query=(query or ""):lower();sort=sort or "value"
    local job=P.catalog
    if job and job.source==source and job.query==query and job.sort==sort and job.descending==descending and job.locale==J.L and job.priceMethod==J.cfg.priceMethod then return job.rows,job.busy end
    job={source=source,query=query,sort=sort,descending=descending,locale=J.L,priceMethod=J.cfg.priceMethod,rows={},busy=true};P.catalog=job
    local function before(a,b)
        local x=sort=="name" and a.name or P.DisplayPrice(a.value) or 0;local y=sort=="name" and b.name or P.DisplayPrice(b.value) or 0
        if x==y then return a.key<b.key end
        if descending then return x>y else return x<y end
    end
    local function batch()
        if P.catalog~=job or P.DisplayRows()~=source then return end
        for i=1,200 do
            local key,value=next(source,job.cursor);job.cursor=key
            if not key then job.busy=false;J.Refresh();return end
            local name=value.name or (value.itemKey and (J.L.scanItem.." #"..value.itemKey.itemID.." · "..value.itemKey.itemLevel.."/"..value.itemKey.itemSuffix)) or J.Text(value.link or key)
            if query=="" or J.Text(name):lower():find(query,1,true)then
                local entry={key=key,value=value,name=name};local low,high=1,#job.rows+1
                while low<high do local mid=math.floor((low+high)/2);if before(entry,job.rows[mid])then high=mid else low=mid+1 end end
                if low<=150 then table.insert(job.rows,low,entry);if #job.rows>150 then table.remove(job.rows)end end
            end
        end
        if type(J.Resolve("C_Timer.After"))=="function" then J.Call("C_Timer.After",.01,batch)else job.busy=false end
        J.Refresh()
    end
    batch();return job.rows,job.busy
end
function P.Quote(link)
    local key=P.Key(link);if not key then return nil end
    for _,provider in ipairs(P.Order()) do
        local v,stamp,exact,providerMetric
        if provider=="manual" then
            local r=P.Stored(J.db.manual[P.Market()],key);if r then v,stamp,exact=r.copper,r.at,true end
        elseif provider=="own" then
            v,stamp,exact,providerMetric=P.OwnQuote(key,link)
        elseif provider=="auctionator" then
            v=J.Number(J.Call("Auctionator.API.v1.GetAuctionPriceByItemLink","JustOneFarm",link))
            local age=J.Number(J.Call("Auctionator.API.v1.GetAuctionAgeByItemLink","JustOneFarm",link))
            if age and age>=0 and age<=36500 then stamp=J.Epoch()-age*86400 end
            local isExact=J.Call("Auctionator.API.v1.IsAuctionDataExactByItemLink","JustOneFarm",link)
            exact=J.Public(isExact) and isExact==true;providerMetric="auctionator_api"
        elseif provider=="tsm" then
            local item=J.String(J.Call("TSM_API.ToItemString",link))
            if item then v=J.Number(J.Call("TSM_API.GetCustomPriceValue","dbmarket",item)) end
        elseif provider=="auctioneer" then
            v,providerMetric=P.Auctioneer(link)
            if not v then v=J.Number(J.Call("AucAdvanced.API.GetMarketValue",link));providerMetric="legacy:GetMarketValue" end
        end
        v,stamp=J.Number(v),J.Number(stamp)
        if v and v>=0 and J.Copper(v) then
            P.lastQuote={key=key,source=provider,market=P.Market(),mode=J.cfg.priceSource,missing=false,at=stamp,stale=stamp and J.Epoch()-stamp>J.cfg.staleDays*86400 or false}
            return {copper=J.Copper(v),source=provider,at=stamp,stale=stamp and J.Epoch()-stamp>J.cfg.staleDays*86400 or false,
              exact=exact==true,ageResolution=provider=="auctionator" and stamp and "days" or nil,market=P.Market(),observedAt=J.Epoch(),metric=providerMetric or (provider=="tsm" and "dbmarket" or J.cfg.priceMethod)}
        end
    end
    P.lastQuote={key=key,market=P.Market(),mode=J.cfg.priceSource,missing=true}
end
function P.AgeLabel(quote,at)
    if not quote or not quote.at then return J.L.priceUnknownAge end
    local days=math.max(0,((at or J.Epoch())-quote.at)/86400)
    return string.format("%.1f %s",days,J.L.days)..(days>J.cfg.staleDays and (" · "..J.L.stalePrice) or "")
end
function P.Set(link,copper)
    local key=P.Key(link);copper=J.Copper(copper);if not key or not copper or copper<0 then return false end
    local market=P.Market();J.db.manual[market]=J.db.manual[market] or {};J.db.manual[market][key]={copper=copper,at=J.Epoch()};J.tooltipCache={};return true
end
function P.Stats(rows)
    if #rows==0 then return nil end
    table.sort(rows,function(a,b)return a.unit<b.unit end)
    local values,qty={},0
    for _,r in ipairs(rows) do values[#values+1]=r.unit;qty=qty+r.count end
    local n=#values;local median=n%2==1 and values[(n+1)/2] or math.floor((values[n/2]+values[n/2+1])/2+0.5)
    local lo,hi=math.max(1,math.floor(n*.1)+1),math.min(n,math.ceil(n*.9));local total=0
    for i=lo,hi do total=total+values[i] end
    return {lowest=values[1],median=median,robust=math.floor(total/(hi-lo+1)+0.5),offers=n,quantity=qty,at=J.Epoch()}
end
function P.ScanMeta(market)
    J.db.scanMeta=J.db.scanMeta or {};market=market or P.Market()
    J.db.scanMeta[market]=J.db.scanMeta[market] or {};return J.db.scanMeta[market]
end
