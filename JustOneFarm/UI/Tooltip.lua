local _,J=...
J.tooltipStates=setmetatable({},{__mode="k"})
J.tooltipHooked=setmetatable({},{__mode="k"})
J.tooltipCache={};J.tooltipLoads={}
function J.TooltipMoney(value)
    value=J.Copper(J.Number(value));if not value then return J.L.unknown end
    local amount=math.abs(value);local parts={}
    local coins={math.floor(amount/10000),math.floor(amount/100)%100,amount%100}
    for i,coin in ipairs({"Gold","Silver","Copper"}) do
        if coins[i]>0 or i==3 and #parts==0 then parts[#parts+1]=coins[i].."|TInterface\\MoneyFrame\\UI-"..coin.."Icon:12:12:2:0|t" end
    end
    return (value<0 and "-" or "")..table.concat(parts," ")
end
local function method(object,name,...)
    if not object or not J.Public(object) then return nil end
    local fn=object[name];if type(fn)~="function" then return nil end
    local ok,a,b=pcall(fn,object,...);if ok then return a,b end
end
function J.TooltipBagInfo(tooltip)
    local owner=method(tooltip,"GetOwner")
    local bag,slot=J.Number(method(owner,"GetBagID")),J.Number(method(owner,"GetID"))
    if bag and slot then return J.Call("C_Container.GetContainerItemInfo",bag,slot) end
end
function J.TooltipCount(tooltip,data)
    local count=J.Number(J.Field(data,"stackCount"));if count and count>0 then return count end
    return J.Number(J.Field(J.TooltipBagInfo(tooltip),"stackCount"))
end
function J.TooltipMaterial(key,state)
    local info=J.Prices.Info(key)
    if not info.cached then
        local id=J.Prices.ID(key);if not id then return info end;state.missing[id]=true
        if not J.tooltipLoads[id] then J.tooltipLoads[id]=true;J.Call("C_Item.RequestLoadItemDataByID",id) end
    end
    return info
end
function J.TooltipValue(link)
    local key=J.Prices.Key(link);local cached=J.tooltipCache[key]
    local signature=J.cfg.priceSource..":"..J.cfg.priceMethod..":"..tostring(J.cfg.deTableEnabled)..":"..J.Prices.Market()
    if cached and cached.signature==signature and cached.locale==J.L and J.Now()-cached.at<1 then return cached end
    local info=J.Prices.Info(link);local price=J.Prices.Quote(link)
    local value={info=info,price=price,bound=J.Prices.Binding(link,info),analysis=J.cfg.disenchant and J.DE.Estimate(link,info),signature=signature,locale=J.L,at=J.Now()}
    local size=0;for _ in pairs(J.tooltipCache) do size=size+1 end;if size>=200 then J.tooltipCache={} end
    J.tooltipCache[key]=value;return value
end
function J.AddItemTooltip(tooltip,data)
    if not J.cfg or not J.cfg.tooltip or J.InCombat() or (J.cfg.tooltipShift and J.Call("IsShiftKeyDown")~=true) then return end
    local _,link=method(tooltip,"GetItem");link=J.String(link);if not link then return end
    local count=J.TooltipCount(tooltip,data);local lines=J.Number(method(tooltip,"NumLines"));local prior=J.tooltipStates[tooltip]
    if prior and prior.link==link and prior.count==count and (lines and prior.lines and lines>=prior.lines or not lines and prior.data==data) then return end
    if not J.tooltipHooked[tooltip] then
        J.tooltipHooked[tooltip]=true
        method(tooltip,"HookScript","OnTooltipCleared",function(tip)J.tooltipStates[tip]=nil end)
        method(tooltip,"HookScript","OnHide",function(tip)J.tooltipStates[tip]=nil end)
    end
    local state={link=link,count=count,data=data,missing={}};J.tooltipStates[tooltip]=state
    local value=J.TooltipValue(link);local info,price,analysis=value.info,value.price,value.analysis
    local bound=value.bound
    local exactBound=J.Field(J.TooltipBagInfo(tooltip),"isBound")
    if type(exactBound)=="boolean" and info.bindType~=1 and info.bindType~=4 then bound=exactBound end
    local function row(label,text)tooltip:AddDoubleLine(label,text,.72,.72,.72,1,.85,.4)end
    local details=J.cfg.tooltipDetails==true;local extended=details and J.cfg.tooltipExtended
    tooltip:AddLine(J.displayName,.82,.68,.40)
    if details and J.cfg.tooltipStack then row(J.L.count,count and tostring(count) or J.L.unknown) end
    if J.cfg.tooltipVendor and not J.cfg.tooltipNoDuplicate then
        row(details and J.L.vendorUnit or J.L.vendorSource,J.TooltipMoney(info.vendor))
        if details and J.cfg.tooltipStack and count then row(J.L.vendorTotal,J.TooltipMoney(info.vendor and info.vendor*count)) end
    end
    if J.cfg.tooltipAH then
        row(details and J.L.ahUnit or J.L.tooltipAuction,bound and (details and J.L.soulbound or J.L.tooltipBound) or J.TooltipMoney(price and price.copper))
        if details and J.cfg.tooltipStack and count and not bound then row(J.L.ahTotal,J.TooltipMoney(price and price.copper*count)) end
    end
    if details and J.cfg.tooltipSource then row(J.L.source,price and (J.L["provider_"..price.source] or price.source) or info.vendor~=nil and J.L.vendorSource or J.L.priceMissing) end
    if details and J.cfg.tooltipAge then row(J.L.age,J.Prices.AgeLabel(price)) end
    if details and J.cfg.tooltipScan then local at=J.Prices.ScanMeta().lastSuccess;row(J.L.lastSuccess,at and J.Date(at) or J.L.never) end
    if price and price.stale then tooltip:AddLine(J.L.stalePrice,.9,.65,.3) end
    if J.cfg.disenchant and analysis and (J.cfg.tooltipDE or details and J.cfg.tooltipExpected) then
        if analysis.source~="deNoData" then
            tooltip:AddLine(J.L.disenchant,.82,.68,.40)
            if J.cfg.tooltipDE then
                local keys={};for key in pairs(analysis.materials) do keys[#keys+1]=key end;table.sort(keys)
                for i=1,math.min(8,#keys) do
                    local key=keys[i];local result=analysis.materials[key];local mat=J.TooltipMaterial(key,state)
                    local name=mat.cached and J.Text(mat.name) or (J.L.material.." #"..J.Prices.ID(key))
                    local qty=result.min==result.max and tostring(result.min) or (result.min.."–"..result.max)
                    local r,g,b;if mat.quality then r,g,b=J.Call("C_Item.GetItemQualityColor",mat.quality) end;r,g,b=J.Number(r),J.Number(g),J.Number(b)
                    tooltip:AddDoubleLine(string.format("%.1f %% – %s ×%s",result.chance*100,name,qty),extended and J.TooltipMoney(result.price and result.price.copper) or "",r or .8,g or .8,b or .8,1,.85,.4)
                    if extended and result.low and result.high then tooltip:AddLine(string.format("95%%: %.1f–%.1f%%",result.low*100,result.high*100),.6,.6,.6) end
                end
            end
            if details and J.cfg.tooltipExpected then row(J.L.expected,analysis.complete and J.TooltipMoney(analysis.value) or J.L.unknownMaterials) end
            if details then local best=J.DE.Compare({vendor=info.vendor,bound=bound},price,analysis)
                if best then row(J.L.bestUse,J.L[best.kind].." · "..J.TooltipMoney(best.copper)) end
            end
        elseif analysis.eligibility~="deIneligible" and analysis.eligibility~="deUnknownEligibility" then tooltip:AddLine(J.L.deResultsUnknown,.65,.65,.65,true) end
    end
    state.lines=J.Number(method(tooltip,"NumLines"))
end
function J.SetupTooltip()
    if J.tooltipInstalled or not TooltipDataProcessor or not Enum or not Enum.TooltipDataType then return end
    J.tooltipInstalled=true
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,J.AddItemTooltip)
    J.On("GET_ITEM_INFO_RECEIVED","tooltip",function(id)
        id=J.Number(id);if not id then return end;J.tooltipLoads[id]=nil;J.tooltipCache={}
        for tip,state in pairs(J.tooltipStates) do
            local shown=method(tip,"IsShown")
            if state.missing[id] and not J.InCombat() and J.Public(shown) and shown==true then
                state.missing[id]=nil;method(tip,"RebuildFromTooltipInfo")
            end
        end
    end)
end
