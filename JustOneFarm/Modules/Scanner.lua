local _,J=...
local P=J.Prices
local unpack=unpack or table.unpack
local terminal={scanDone=true,scanIncomplete=true,scanCancelled=true,scanTimeout=true,scanUnsupported=true,scanFailed=true}
function P.Reports()
    J.db.scannerReports=J.db.scannerReports or {};return J.db.scannerReports
end
function P.Summary(s)
    local out={}
    for _,key in ipairs({"status","reason","start","at","finishedAt","market","method","scope","events","responseAt","firstResponseSeconds","received","processed","skipped","invalid","unique","duration","lastRowReason","emptyEvents","requests","itemDataRequests","pendingCount","unmappedVariants","ambiguousAliases","serverReady","fullResults","requestReturned","actual"})do out[key]=s[key]end
    out.eventCounts=J.Copy(s.eventCounts or {});out.apiErrors=J.Copy(s.apiErrors or {})
    out.pendingCount=s.pending and #s.pending or s.pendingCount or 0
    return out
end
function P.Api(scan,path,...)
    local fn=J.Resolve(path)
    if type(fn)~="function" then
        scan.apiErrors=scan.apiErrors or {};scan.apiErrors["missing:"..path]=(scan.apiErrors["missing:"..path] or 0)+1;return nil
    end
    local values={pcall(fn,...)}
    if not values[1] then
        scan.apiErrors=scan.apiErrors or {};scan.apiErrors["call:"..path]=(scan.apiErrors["call:"..path] or 0)+1;J.Error("API:"..path);return nil
    end
    return unpack(values,2,24)
end
function P.State(state,reason,scan)
    scan=scan or P.scan or {};scan.status=state;scan.reason=reason
    scan.duration=math.max(0,J.Now()-(scan.start or J.Now()))
    if scan.actual and terminal[state] then scan.finishedAt=J.Epoch()end
    P.current=scan;P.last=scan;P.lastStatus=state
    if scan.actual then
        local report=P.Summary(scan);local reports=P.Reports();reports.lastAttempt=report
        if terminal[state] then
            if state=="scanDone" then reports.lastSuccess=J.Copy(report)else reports.lastFailure=J.Copy(report)end
        end
        local meta=P.ScanMeta(scan.market);meta.lastStatus=state;meta.reason=reason;meta.duration=scan.duration
        for _,key in ipairs({"events","responseAt","received","processed","skipped","unique","lastRowReason","method","scope"})do if scan[key]~=nil then meta[key]=scan[key]end end
    end
    if P.scan~=scan then
        P.last=P.Summary(scan);P.current=P.last
        scan.rows=nil;scan.links=nil;scan.names=nil;scan.pending=nil;scan.source=nil;scan.result=nil;scan.canonical=nil;scan.pendingSeen=nil;scan.loadedItems=nil
    end
    J.Refresh()
end
function P.Method()
    local selected=J.cfg.scanMethod or "auto"
    if selected~="auto" then return selected end
    for _,name in ipairs({"SendBrowseQuery","GetBrowseResults","HasFullBrowseResults","RequestMoreBrowseResults"})do
        if type(J.Resolve("C_AuctionHouse."..name))~="function" then return "replicate" end
    end
    return "browse"
end
function P.CooldownText(method)
    local n=P.CooldownRemaining(method);return string.format("%02d:%02d",math.floor(n/60),n%60)
end
function P.CooldownRemaining(method)
    method=method or P.Method();local times=J.db.scanRequestTimes or {};local last=times[method]
    if not last and method=="replicate" and not times.browse then last=J.db.lastScanAttempt end
    local seconds=method=="replicate" and 900 or 15
    return math.max(0,math.ceil(seconds-(J.Epoch()-(last or 0))))
end
function P.Ready(scan)
    if type(J.Resolve("C_AuctionHouse.IsThrottledMessageSystemReady"))~="function" then scan.serverReady="UNKNOWN";return nil end
    local v=P.Api(scan,"C_AuctionHouse.IsThrottledMessageSystemReady")
    if J.Public(v) and type(v)=="boolean" then scan.serverReady=v;return v end
    scan.serverReady="UNKNOWN";return nil
end
function P.Check(scan)
    if P.scan~=scan then return false end
    if not P.ahOpen then P.Cancel("auction_house_closed");return false end
    if P.Market()~=scan.market then P.Cancel("market_changed");return false end
    if J.InCombat() then P.State("scanPaused","combat",scan);return false end
    return true
end
function P.Event(scan,event)
    scan.events=scan.events+1;scan.eventCounts[event]=(scan.eventCounts[event] or 0)+1
    if not scan.responseAt then scan.responseAt=J.Epoch();scan.firstResponseSeconds=math.max(0,J.Now()-scan.start)end
end
function P.ArmTimeout(scan)
    scan.timeoutSerial=(scan.timeoutSerial or 0)+1;local serial=scan.timeoutSerial
    J.Call("C_Timer.After",45,function()
        if P.scan~=scan or scan.timeoutSerial~=serial then return end
        if scan.status=="scanWait" or scan.status=="scanThrottled" then
            P.scan=nil
            local reason=scan.method=="replicate" and (scan.events==0 and "no_replication_event" or "empty_replication_response") or (scan.serverReady==false and "server_not_ready" or scan.events==0 and "no_browse_response" or "incomplete_browse_response")
            P.State("scanTimeout",reason,scan)
        end
    end)
end
function P.Send(scan,path,arg)
    if not P.Check(scan) then return false end
    scan.requests=scan.requests+1;scan.requestAt=J.Now();scan.waiting=true;scan.actual=true
    J.db.lastScanAttempt=J.Epoch();J.db.scanRequestTimes=J.db.scanRequestTimes or {};J.db.scanRequestTimes[scan.method]=J.Epoch()
    P.ScanMeta(scan.market).lastAttempt=scan.at;J.Count("scanner","requests")
    P.State("scanWait",nil,scan);P.ArmTimeout(scan)
    P.sending=true;scan.sendingRequest=true
    local fn=J.Resolve(path);local ok,result
    if arg then ok,result=pcall(fn,arg)else ok,result=pcall(fn)end
    P.sending=false;scan.sendingRequest=false
    if not ok or J.Public(result) and result==false then
        scan.apiErrors[ok and "request_rejected" or "request_error"]=1
        if P.scan==scan then P.scan=nil;P.State("scanFailed",ok and "request_rejected" or "request_error",scan)end
        return false
    end
    scan.requestReturned=J.Public(result) and type(result) or "RESTRICTED"
    if P.scan==scan and scan.deferred then scan.deferred=false;if scan.method=="browse" then P.ReadBrowse(nil)else P.ReadScan(true)end end
    return true
end
function P.ConfigureMarket(region,ruleset)
    local regions={EU=true,US=true,KR=true,TW=true,CN=true}
    local rules={['Normal-PvE']=true,PvP=true,['RP-PvE']=true,['RP-PvP']=true}
    if not regions[region] or not rules[ruleset] or P.scan then return false end
    J.cfg.market=region.."-"..ruleset;J.cfg.marketConfirmed=true;J.Refresh();return true
end
function P.Region()
    local names={[1]="US",[2]="KR",[3]="EU",[4]="TW",[5]="CN"}
    return names[J.Number(J.Call("GetCurrentRegion"))] -- ruleset remains an explicit UI selection
end
function P.Scan()
    if P.scan then return false,J.L.scanBusy end
    local method=P.Method()
    local function fail(state,reason)
        P.State(state,reason,{method=method,market=P.Market(),serverReady="UNKNOWN"});return false,J.L[state]
    end
    if not J.cfg.scanner then return fail("scanDisabled","disabled")end
    if not P.ahOpen then return fail("scanClosed","auction_house_closed")end
    if P.Market()=="UNCONFIGURED" then return fail("scanMarket","market_unconfigured")end
    if J.InCombat() then return fail("scanPaused","combat")end
    local names=method=="browse" and {"SendBrowseQuery","GetBrowseResults","HasFullBrowseResults","RequestMoreBrowseResults"} or {"ReplicateItems","GetNumReplicateItems","GetReplicateItemInfo","GetReplicateItemLink"}
    if method~="browse" and method~="replicate" then return fail("scanUnsupported","unknown_method")end
    for _,name in ipairs(names)do if type(J.Resolve("C_AuctionHouse."..name))~="function" then return fail("scanUnsupported","C_AuctionHouse."..name)end end
    if type(J.Resolve("C_Timer.After"))~="function" then return fail("scanUnsupported","C_Timer.After")end
    if P.CooldownRemaining(method)>0 then return fail("scanCooldown","local_request_spacing")end
    local scan={method=method,scope=method=="browse" and "browse_summary_minimum" or "replicate_listings",status="scanWait",start=J.Now(),at=J.Epoch(),market=P.Market(),events=0,eventCounts={},apiErrors={},requests=0,received=0,index=0,processed=0,skipped=0,invalid=0,unique=0,pending={},rows={},links={},result={},canonical={},loadedItems={},pendingSeen={},names={}}
    if P.Ready(scan)==false then P.State("scanThrottled","server_not_ready",scan);return false,J.L.scanThrottled end
    P.scan=scan
    local ok
    if method=="browse" then ok=P.Send(scan,"C_AuctionHouse.SendBrowseQuery",{searchString="",sorts={},filters={},itemClassFilters={}})
    else ok=P.Send(scan,"C_AuctionHouse.ReplicateItems")end
    return ok,not ok and J.L.scanFailed or nil
end
function P.Cancel(reason)
    local scan=P.scan;if not scan then return end
    P.scan=nil;P.generation=(P.generation or 0)+1;P.State("scanCancelled",reason or "user",scan)
end
function P.LoadItem(scan,id)
    if id and not scan.loadedItems[id] and type(J.Resolve("C_Item.RequestLoadItemDataByID"))=="function" then
        scan.loadedItems[id]=true;scan.itemDataRequests=(scan.itemDataRequests or 0)+1;P.Api(scan,"C_Item.RequestLoadItemDataByID",id)
    end
end
function P.Offer(scan,index)
    local name,texture,count,quality,usable,level,levelType,minBid,minIncrement,buyout,bid,highBidder,bidderName,owner,ownerName,saleStatus,itemID,hasAllInfo=P.Api(scan,"C_AuctionHouse.GetReplicateItemInfo",index)
    count,buyout=J.Number(count),J.Number(buyout)
    if buyout and buyout==0 then scan.skipped=scan.skipped+1;return true end
    if not count or count<=0 or count~=math.floor(count) or not buyout or buyout<0 then return false,"invalid_or_unreadable_offer" end
    if not J.Public(hasAllInfo) or hasAllInfo==false then P.LoadItem(scan,J.Number(itemID));return false,"item_info_not_ready" end
    local link=J.String(P.Api(scan,"C_AuctionHouse.GetReplicateItemLink",index));local key=P.Key(link)
    if not key then P.LoadItem(scan,J.Number(itemID));return false,"item_link_not_ready" end
    local rows=scan.rows[key];if not rows then rows={};scan.rows[key]=rows;scan.unique=scan.unique+1 end
    if #rows>=1000 then return false,"offer_group_limit" end
    local unit=J.Copper(buyout/count);if not unit then return false,"price_out_of_range" end
    rows[#rows+1]={unit=unit,count=count};scan.links[key]=link;scan.names[key]=J.String(name) or J.Text(link);scan.processed=scan.processed+1;return true
end
function P.Commit(scan)
    if not P.Check(scan) then return end
    scan.result=scan.result or {};scan.status="scanWork"
    local function batch()
        if not P.Check(scan) then return end
        for i=1,100 do
            local key,rows=next(scan.rows,scan.commitCursor);scan.commitCursor=key
            if not key then
                if not next(scan.result) or #scan.pending>0 then P.scan=nil;P.State("scanIncomplete",#scan.pending>0 and "unresolved_offer_rows" or "no_priced_offers",scan);return end
                J.db.prices[scan.market]=scan.result;P.index={}
                local meta=P.ScanMeta(scan.market);meta.lastSuccess=J.Epoch();meta.successMethod=scan.method;meta.offers=scan.received;meta.unique=scan.unique;meta.processed=scan.processed;meta.skipped=scan.skipped
                P.scan=nil;P.State("scanDone",nil,scan);J.Count("scanner","success");J.Print(J.L.scanDone);return
            end
            scan.result[key]=P.Stats(rows);scan.result[key].link=scan.links[key];scan.result[key].name=scan.names[key]
        end
        J.Call("C_Timer.After",.01,batch)
    end
    batch()
end
function P.Process(scan)
    if not P.Check(scan) then return end
    if J.InCombat() then P.State("scanPaused","combat",scan);return end
    if scan.retrying then return end
    scan.status="scanWork"
    for i=scan.index,math.min(scan.received-1,scan.index+149) do
        local ok,reason=P.Offer(scan,i)
        if not ok then scan.pending[#scan.pending+1]=i;scan.lastRowReason=reason end
    end
    scan.index=math.min(scan.received,scan.index+150);J.Refresh()
    if scan.index<scan.received then J.Call("C_Timer.After",.05,function()P.Process(scan)end);return end
    if #scan.pending==0 then P.Commit(scan);return end
    scan.retrying=true;scan.status="scanItemWait";scan.retries=scan.retries or 0
    local function startPass()
        if P.scan~=scan then return end
        if J.InCombat() then scan.retrying=false;P.State("scanPaused","combat",scan);return end
        local indices=scan.pending;scan.pending={};local position=1
        local function batch()
            if P.scan~=scan then return end
            if J.InCombat() then
                for i=position,#indices do scan.pending[#scan.pending+1]=indices[i] end
                scan.retrying=false;P.State("scanPaused","combat",scan);return
            end
            local last=math.min(#indices,position+149)
            for i=position,last do local ok,reason=P.Offer(scan,indices[i]);if not ok then scan.pending[#scan.pending+1]=indices[i];scan.lastRowReason=reason end end
            position=last+1
            if position<=#indices then J.Call("C_Timer.After",.05,batch);return end
            scan.retries=scan.retries+1;scan.retrying=false
            if #scan.pending==0 or scan.retries>=3 then P.Commit(scan)
            else scan.retrying=true;J.Call("C_Timer.After",2,startPass) end
            J.Refresh()
        end
        batch()
    end
    J.Call("C_Timer.After",1,startPass)
end
function P.ReadScan(deferred)
    local scan=P.scan;if not scan or scan.method~="replicate" then return end
    if not deferred then P.Event(scan,"REPLICATE_ITEM_LIST_UPDATE");J.Count("scanner","replicationEvents")end
    if scan.sendingRequest then scan.deferred=true;return end
    if scan.status~="scanWait" then return end
    local n=J.Number(P.Api(scan,"C_AuctionHouse.GetNumReplicateItems"))
    if n==nil or n<=0 then scan.emptyEvents=(scan.emptyEvents or 0)+1;scan.reason="waiting_for_nonempty_response";P.State("scanWait",scan.reason,scan);return end
    if n>100000 or n~=math.floor(n) then P.scan=nil;P.State("scanIncomplete","row_limit",scan);return end
    scan.received=n;scan.total=n;scan.index=0;scan.status="scanWork";P.Process(scan)
end
-- Browse summaries carry unit minima and quantities, never offer distributions.
function P.KeyField(t,key,default)
    if not J.Readable(t) then return nil end
    local ok,v=pcall(function()return t[key]end)
    if not ok or not J.Public(v) then return nil end
    if v==nil then return default end
    v=J.Number(v);if v and v==math.floor(v) and math.abs(v)<=1000000000 then return v end
end
function P.NativeKey(t)
    local id=P.KeyField(t,"itemID");local level=P.KeyField(t,"itemLevel",0);local suffix=P.KeyField(t,"itemSuffix",0);local pet=P.KeyField(t,"battlePetSpeciesID",0)
    if not id or id<1 or not level or level<0 or not suffix or not pet or pet<0 then return nil end
    return "ah:"..id..":"..level..":"..suffix..":"..pet,{itemID=id,itemLevel=level,itemSuffix=suffix,battlePetSpeciesID=pet}
end
function P.ResolveBrowse(scan,row)
    local info
    if type(J.Resolve("C_AuctionHouse.GetItemKeyInfo"))=="function" then info=P.Api(scan,"C_AuctionHouse.GetItemKeyInfo",row.itemKey)end
    local readable=J.Readable(info);local link
    if type(J.Resolve("C_AuctionHouse.GetItemKeySampleLink"))=="function" then link=J.String(P.Api(scan,"C_AuctionHouse.GetItemKeySampleLink",row.itemKey))end
    local canonical=P.Key(link)
    if canonical and P.ID(link)~=row.itemKey.itemID then canonical=nil;link=nil end
    if not canonical and readable and J.Field(info,"isEquipment")==false and row.itemKey.itemSuffix==0 and row.itemKey.itemLevel==0 and row.itemKey.battlePetSpeciesID==0 then
        canonical="item:"..row.itemKey.itemID;link=canonical
    end
    row.name=readable and J.String(J.Field(info,"itemName")) or row.name
    if link then row.link=link end
    row.canonical=canonical
    if not readable and not canonical then P.LoadItem(scan,row.itemKey.itemID);return false end
    row.resolved=true;return true
end
function P.BrowseOffer(scan,raw)
    if not J.Readable(raw) then scan.invalid=scan.invalid+1;return end
    local token,key=P.NativeKey(J.Field(raw,"itemKey"))
    local qty=J.Number(J.Field(raw,"totalQuantity"));local price=J.Number(J.Field(raw,"minPrice"))
    if not token or not qty or qty<0 or qty~=math.floor(qty) or not price or price<0 or not J.Copper(price) then scan.invalid=scan.invalid+1;scan.lastRowReason="invalid_browse_row";return end
    if qty==0 or price==0 then scan.skipped=scan.skipped+1;return end
    local row=scan.result[token]
    if not row then row={itemKey=key,scope="browse_summary_minimum",at=scan.at};scan.result[token]=row;scan.unique=scan.unique+1 end
    row.lowest=J.Copper(price);row.quantity=qty -- minPrice is already a unit quote; never divide by totalQuantity.
    scan.processed=scan.processed+1
    if not P.ResolveBrowse(scan,row) and not scan.pendingSeen[token] then
        scan.pendingSeen[token]=true;scan.pending[#scan.pending+1]=token
    end
end
function P.CommitBrowse(scan)
    if not P.Check(scan) then return end
    if not scan.fullResults or scan.invalid>0 or not next(scan.result) or #scan.pending>0 then
        P.scan=nil;P.State("scanIncomplete",scan.invalid>0 and "invalid_browse_rows" or #scan.pending>0 and "missing_item_information" or "no_priced_offers",scan);return
    end
    local canonical,ambiguous={},{};scan.unmappedVariants=0;scan.ambiguousAliases=0
    scan.status="scanWork";local cursor
    local function batch()
        if not P.Check(scan) then return end
        for i=1,100 do
            local token,row=next(scan.result,cursor);cursor=token
            if not token then
                scan.ambiguousAliases=scan.ambiguousAliases or 0
                J.db.browsePrices=J.db.browsePrices or {}
                J.db.browsePrices[scan.market]={rows=scan.result,byCanonical=canonical,at=scan.at,scope="browse_summary_minimum",complete=true}
                local meta=P.ScanMeta(scan.market);meta.lastSuccess=J.Epoch();meta.successMethod="browse";meta.unique=scan.unique;meta.processed=scan.processed;meta.offers=scan.received
                P.scan=nil;P.State("scanDone",nil,scan);J.Count("scanner","success");J.Print(J.L.scanDone);return
            end
            if row.canonical then
                if canonical[row.canonical] and canonical[row.canonical]~=token or ambiguous[row.canonical] then if not ambiguous[row.canonical] then scan.ambiguousAliases=(scan.ambiguousAliases or 0)+1 end;canonical[row.canonical]=nil;ambiguous[row.canonical]=true
                else canonical[row.canonical]=token end
            else scan.unmappedVariants=scan.unmappedVariants+1 end
        end
        J.Call("C_Timer.After",.01,batch)
    end
    batch()
end
function P.RetryBrowseInfo(scan,eventDriven)
    if not P.Check(scan) or scan.infoRunning then return end
    scan.infoRunning=true;scan.status="scanItemWait";scan.infoPasses=(scan.infoPasses or 0)+(eventDriven and 0 or 1)
    local source=scan.pending;local pending={};local index=1
    local function batch()
        if not P.Check(scan) then scan.infoRunning=false;return end
        for i=index,math.min(#source,index+149)do
            local token=source[i];local row=scan.result[token]
            if row and not row.resolved and not P.ResolveBrowse(scan,row) then pending[#pending+1]=token end
        end
        index=index+150
        if index<=#source then J.Call("C_Timer.After",.01,batch);return end
        scan.pending=pending;scan.infoRunning=false;P.State("scanItemWait",nil,scan)
        if #pending==0 then P.CommitBrowse(scan)
        elseif not eventDriven and scan.infoPasses>=3 then P.scan=nil;P.State("scanIncomplete","missing_item_information",scan)
        elseif not eventDriven then J.Call("C_Timer.After",2,function()P.RetryBrowseInfo(scan)end)end
    end
    batch()
end
function P.MoreBrowse(scan)
    if not P.Check(scan) or scan.waiting or scan.pageScheduled then return end
    local delay=math.max(0,.5-(J.Now()-(scan.requestAt or 0)))
    if delay>0 then
        scan.pageScheduled=true;J.Call("C_Timer.After",delay,function()if P.scan==scan then scan.pageScheduled=false;P.MoreBrowse(scan)end end);return
    end
    if P.Ready(scan)==false then P.State("scanThrottled","server_not_ready",scan);return end
    P.Send(scan,"C_AuctionHouse.RequestMoreBrowseResults")
end
function P.BrowseBatch(scan)
    if not P.Check(scan) then scan.processing=false;return end
    scan.status="scanWork"
    for i=scan.index+1,math.min(scan.sourceSize,scan.index+150)do P.BrowseOffer(scan,J.Field(scan.source,i))end
    scan.index=math.min(scan.sourceSize,scan.index+150);P.State("scanWork",nil,scan)
    if scan.index<scan.sourceSize then J.Call("C_Timer.After",.01,function()P.BrowseBatch(scan)end);return end
    scan.processing=false;scan.source=nil
    if scan.dirty then scan.dirty=false;P.ReadBrowse(nil);return end
    local full=P.Api(scan,"C_AuctionHouse.HasFullBrowseResults")
    if not J.Public(full) or type(full)~="boolean" then P.scan=nil;P.State("scanIncomplete","unknown_browse_completion",scan);return end
    scan.fullResults=full
    if not full then P.MoreBrowse(scan)
    elseif #scan.pending>0 then scan.status="scanItemWait";J.Call("C_Timer.After",1,function()P.RetryBrowseInfo(scan)end)
    else P.CommitBrowse(scan)end
end
function P.ReadBrowse(event)
    local scan=P.scan;if not scan or scan.method~="browse" then return end
    if event then P.Event(scan,event)end
    if scan.sendingRequest then scan.deferred=true;return end
    if not P.Check(scan) then scan.dirty=true;return end
    if scan.processing then scan.dirty=true;return end
    local source=P.Api(scan,"C_AuctionHouse.GetBrowseResults")
    if not J.Readable(source) then P.scan=nil;P.State("scanFailed","unreadable_browse_results",scan);return end
    local ok,n=pcall(function()return #source end);n=ok and J.Number(n) or nil
    if not n or n>100000 then P.scan=nil;P.State("scanIncomplete","row_limit",scan);return end
    if n<scan.index then P.Cancel("browse_results_replaced");return end
    local full=P.Api(scan,"C_AuctionHouse.HasFullBrowseResults")
    local complete=J.Public(full) and full==true
    if n==0 and not complete then scan.emptyEvents=(scan.emptyEvents or 0)+1;P.State("scanWait","waiting_for_nonempty_response",scan);return end
    if n==scan.index and scan.waiting and not complete then return end
    scan.received=n;scan.sourceSize=n;scan.source=source;scan.waiting=false;scan.processing=true
    P.State("scanReceive",nil,scan);P.BrowseBatch(scan)
end
function P.Enable()
    if not P.last then
        local report=P.Reports().lastAttempt
        if report then P.last=J.Copy(report)else local meta=P.ScanMeta();if meta.lastStatus then P.last=J.Copy(meta);P.last.status=meta.lastStatus;P.last.market=P.Market()end end
    end
    if not J.cfg.scanner and P.scan then P.Cancel("module_disabled")end
    J.On("AUCTION_HOUSE_SHOW","prices",function()P.ahOpen=true;if J.UI and J.UI.AHButton then J.UI.AHButton()end end)
    J.On("AUCTION_HOUSE_CLOSED","prices",function()P.ahOpen=false;if P.scan then P.Cancel("auction_house_closed")end;if J.UI and J.UI.ahButton then J.UI.ahButton:Hide()end end)
    J.Off("scanner")
    if not J.cfg.scanner then return end
    J.On("REPLICATE_ITEM_LIST_UPDATE","scanner",P.ReadScan)
    for _,event in ipairs({"AUCTION_HOUSE_BROWSE_RESULTS_UPDATED","AUCTION_HOUSE_BROWSE_RESULTS_ADDED"})do
        local observed=event;J.On(event,"scanner",function()P.ReadBrowse(observed)end)
    end
    for _,event in ipairs({"AUCTION_HOUSE_BROWSE_FAILURE","AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED"})do
        local observed=event;J.On(event,"scanner",function()local s=P.scan;if s then s.eventCounts[observed]=(s.eventCounts[observed] or 0)+1;P.scan=nil;P.State("scanFailed",observed,s)end end)
    end
    J.On("AUCTION_HOUSE_THROTTLED_SYSTEM_READY","scanner",function()
        local s=P.scan;if s then s.eventCounts.AUCTION_HOUSE_THROTTLED_SYSTEM_READY=(s.eventCounts.AUCTION_HOUSE_THROTTLED_SYSTEM_READY or 0)+1;P.Ready(s);if s.method=="browse" and s.status=="scanThrottled" then P.MoreBrowse(s)end end
    end)
    for _,event in ipairs({"ITEM_KEY_ITEM_INFO_RECEIVED","ITEM_DATA_LOAD_RESULT","GET_ITEM_INFO_RECEIVED"})do
        local observed=event;J.On(event,"scanner",function()
            local s=P.scan;if not s then return end;s.eventCounts[observed]=(s.eventCounts[observed] or 0)+1
            if s.method=="browse" and s.status=="scanItemWait" and not s.infoWake then
                s.infoWake=true;J.Call("C_Timer.After",.1,function()if P.scan==s then s.infoWake=false;P.RetryBrowseInfo(s,true)end end)
            end
        end)
    end
    J.On("PLAYER_REGEN_ENABLED","scanner",function()
        local s=P.scan;if not s or s.status~="scanPaused" then return end
        P.ArmTimeout(s)
        if s.method=="browse" then
            if s.dirty then s.processing=false;P.ReadBrowse(nil)
            elseif s.source then s.processing=true;P.BrowseBatch(s)
            elseif s.fullResults then if #s.pending>0 then P.RetryBrowseInfo(s)else P.CommitBrowse(s)end
            elseif s.waiting then P.State("scanWait",nil,s)
            else P.MoreBrowse(s)end
        elseif s.waiting and s.received==0 then P.State("scanWait",nil,s)
        else s.retrying=false;P.Process(s)end
    end)
    if not P.browseHooked and type(hooksecurefunc)=="function" and type(J.Resolve("C_AuctionHouse.SendBrowseQuery"))=="function" then
        P.browseHooked=pcall(hooksecurefunc,C_AuctionHouse,"SendBrowseQuery",function()if P.scan and P.scan.method=="browse" and not P.sending then P.Cancel("browse_query_replaced")end end)
        for _,name in ipairs({"SendSearchQuery","SendSellSearchQuery"})do if type(J.Resolve("C_AuctionHouse."..name))=="function" then pcall(hooksecurefunc,C_AuctionHouse,name,function()if P.scan and P.scan.method=="browse" then P.Cancel("browse_query_replaced")end end)end end
    end
end
function P.ScannerDiagnostics()
    local out={};local current=P.scan or P.current or P.last or {}
    out[#out+1]="scan.current.status="..tostring(current.status or "IDLE");out[#out+1]="scan.current.reason="..tostring(current.reason or "NONE")
    out[#out+1]="scan.current.method="..(current.method or P.Method());out[#out+1]="scan.current.cooldownRemaining="..P.CooldownRemaining(current.method)
    out[#out+1]="scan.server.ready="..tostring(current.serverReady==nil and "UNKNOWN" or current.serverReady);out[#out+1]="scan.server.cooldownRemaining=UNKNOWN"
    for _,which in ipairs({"lastAttempt","lastSuccess","lastFailure"})do
        local report=P.Reports()[which]
        if not report then out[#out+1]="scan."..which.."=NONE"else
            for _,key in ipairs({"status","reason","method","scope","at","finishedAt","duration","requests","events","firstResponseSeconds","received","processed","skipped","unique","pendingCount","unmappedVariants","ambiguousAliases","serverReady","fullResults","requestReturned"})do
                local value=report[key];out[#out+1]="scan."..which.."."..key.."="..(value==nil and "UNKNOWN" or tostring(value))
            end
            for _,category in ipairs({"eventCounts","apiErrors"})do for key,value in pairs(report[category] or {})do out[#out+1]="scan."..which.."."..category.."."..key.."="..value end end
        end
    end
    return out
end
