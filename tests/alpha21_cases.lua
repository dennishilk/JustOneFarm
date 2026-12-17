local T=...;local J,test,eq=T.J,T.test,T.eq
local P=J.Prices
local function patch(t,k,v,fn)local old=t[k];t[k]=v;local ok,why=pcall(fn);t[k]=old;assert(ok,why)end
local function row(id,price,quantity,suffix,level)
 return {itemKey={itemID=id,itemLevel=level or 0,itemSuffix=suffix or 0,battlePetSpeciesID=0},minPrice=price or 100,totalQuantity=quantity or 1}
end
local function browse(fn)
 T.db();P.scan=nil;P.last=nil;P.current=nil;P.browseHooked=nil
 J.cfg.scanner=true;J.cfg.market='EU-Normal-PvE';J.cfg.scanMethod='auto'
 local h={rows={},full=false,ready=true,calls=0,more=0,loads=0,timers={}}
 local base,clock=J.Epoch(),J.Now()
 h.api={
  SendBrowseQuery=function(query)eq(query.searchString,'');eq(#query.filters,0);eq(#query.sorts,0);h.calls=h.calls+1 end,
  RequestMoreBrowseResults=function()h.more=h.more+1 end,
  GetBrowseResults=function()return h.rows end,
  HasFullBrowseResults=function()return h.full end,
  IsThrottledMessageSystemReady=function()return h.ready end,
  GetItemKeyInfo=function(key)return {itemName='Item '..key.itemID,isEquipment=key.itemSuffix~=0,isCommodity=key.itemSuffix==0}end,
  GetItemKeySampleLink=function(key)return 'item:'..key.itemID..':0:0:0:0:0:'..key.itemSuffix end,
 }
 function h.emit(event)J.Emit(event or 'AUCTION_HOUSE_BROWSE_RESULTS_UPDATED')end
 function h.pump(seconds)
  T.advance(seconds or .1);local queue=h.timers;h.timers={}
  for _,task in ipairs(queue)do if task.at<=J.Now()then task.fn()else h.timers[#h.timers+1]=task end end
 end
 function h.finish(rows)h.rows=rows or {row(100,120,20)};h.full=true;h.emit()end
 patch(_G,'GetServerTime',function()return base+math.floor(J.Now()-clock)end,function()
  patch(_G,'C_Timer',{After=function(delay,callback)h.timers[#h.timers+1]={at=J.Now()+delay,fn=callback}end},function()
   patch(_G,'C_AuctionHouse',h.api,function()
    patch(C_Item,'RequestLoadItemDataByID',function()h.loads=h.loads+1 end,function()
     P.Enable();P.ahOpen=true;local ok,why=pcall(fn,h);if P.scan then P.Cancel()end;assert(ok,why)
    end)
   end)
  end)
 end)
end
local function native(snapshot,suffix,level)return snapshot.rows['ah:100:'..(level or 0)..':'..(suffix or 0)..':0']end

test('alpha2.1: automatic mode selects supported browse API without replication',function()browse(function(h)
 eq(P.Method(),'browse');assert(P.Scan());eq(h.calls,1);eq(P.scan.requests,1);eq(P.scan.method,'browse')
end)end)
test('alpha2.1: complete browse snapshot stores native minima and an honest quote metric',function()browse(function(h)
 assert(P.Scan());h.finish();eq(P.last.status,'scanDone');local snapshot=J.db.browsePrices[J.cfg.market]
 assert(snapshot.complete);eq(native(snapshot).lowest,120);eq(native(snapshot).quantity,20);eq(native(snapshot).median,nil);eq(native(snapshot).robust,nil)
 local quote=P.Quote('item:100');eq(quote.copper,120);eq(quote.metric,'browse_minimum');eq(quote.exact,false)
end)end)
test('alpha2.1: commodity summary minPrice is already a unit price',function()browse(function(h)
 assert(P.Scan());h.finish({row(100,335,20)});local quote=P.Quote('item:100');eq(quote.copper,335);eq(quote.copper*20,6700)
end)end)
test('alpha2.1: missing server response times out and retains old prices',function()browse(function(h)
 J.db.prices[J.cfg.market]={old={median=7}};assert(P.Scan());h.pump(45);eq(P.last.status,'scanTimeout');eq(P.last.reason,'no_browse_response');eq(J.db.prices[J.cfg.market].old.median,7);eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: delayed response before deadline succeeds',function()browse(function(h)
 assert(P.Scan());h.pump(40);h.finish();eq(P.last.status,'scanDone');eq(P.Reports().lastAttempt.firstResponseSeconds,40)
end)end)
test('alpha2.1: empty intermediate response does not complete or issue extra queries',function()browse(function(h)
 assert(P.Scan());h.emit();eq(P.scan.status,'scanWait');eq(h.calls,1);eq(h.more,0);h.pump(3);h.finish();eq(P.last.status,'scanDone');eq(P.last.events,2)
end)end)
test('alpha2.1: multiple asynchronous browse pages are processed once with bounded requests',function()browse(function(h)
 assert(P.Scan());h.rows={row(100,120,20)};h.emit();eq(P.scan.processed,1);eq(h.more,0);h.pump(.5);eq(h.more,1)
 h.rows[2]=row(101,50,5);h.full=true;h.emit('AUCTION_HOUSE_BROWSE_RESULTS_ADDED');eq(P.last.status,'scanDone');eq(P.last.processed,2);eq(P.last.unique,2);eq(P.last.requests,2)
end)end)
test('alpha2.1: duplicate added event during a pending page does not spam requests',function()browse(function(h)
 assert(P.Scan());h.rows={row(100)};h.emit();h.pump(.5);eq(h.more,1);h.emit('AUCTION_HOUSE_BROWSE_RESULTS_ADDED');h.pump(1);eq(h.more,1);assert(P.scan)
end)end)
test('alpha2.1: server completion signal is required before committing',function()browse(function(h)
 assert(P.Scan());h.rows={row(100)};h.emit();h.pump(.5);eq(J.db.browsePrices,nil);h.pump(45);eq(P.last.status,'scanTimeout');eq(P.last.reason,'incomplete_browse_response')
end)end)
test('alpha2.1: explicitly empty complete result preserves old price snapshot',function()browse(function(h)
 J.db.prices[J.cfg.market]={old={median=12}};assert(P.Scan());h.full=true;h.emit();eq(P.last.status,'scanIncomplete');eq(P.last.reason,'no_priced_offers');eq(J.db.prices[J.cfg.market].old.median,12)
end)end)
test('alpha2.1: missing item metadata is requested once then resolved by cache event',function()browse(function(h)
 local loaded=false;h.api.GetItemKeyInfo=function(key)if loaded then return {itemName='Resolved',isEquipment=false}end end;h.api.GetItemKeySampleLink=function()return nil end
 assert(P.Scan());h.finish();eq(P.scan.status,'scanItemWait');eq(h.loads,1);loaded=true;h.emit('ITEM_KEY_ITEM_INFO_RECEIVED');h.pump(.1);eq(P.last.status,'scanDone');eq(P.Quote('item:100').copper,120)
end)end)
test('alpha2.1: unresolved item data stays incomplete after bounded local retries',function()browse(function(h)
 h.api.GetItemKeyInfo=function()return nil end;h.api.GetItemKeySampleLink=function()return nil end
 assert(P.Scan());h.finish();h.pump(1);h.pump(2);h.pump(2);eq(P.last.status,'scanIncomplete');eq(P.last.reason,'missing_item_information');eq(h.loads,1);eq(h.calls,1);eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: item sample links preserve suffix variants separately',function()browse(function(h)
 assert(P.Scan());h.finish({row(100,100,1,7),row(100,500,1,8)});eq(P.last.unique,2)
 eq(P.Quote('item:100:0:0:0:0:0:7').copper,100);eq(P.Quote('item:100:0:0:0:0:0:8').copper,500);eq(P.Quote('item:100'),nil)
end)end)
test('alpha2.1: gear without a reliable sample link is not collapsed onto base item',function()browse(function(h)
 h.api.GetItemKeySampleLink=function()return nil end
 assert(P.Scan());h.finish({row(100,500,1,7)});eq(P.last.status,'scanDone');eq(P.last.unmappedVariants,1);eq(P.Quote('item:100'),nil);eq(native(J.db.browsePrices[J.cfg.market],7).lowest,500)
end)end)
test('alpha2.1: ambiguous canonical aliases never pick an arbitrary gear level',function()browse(function(h)
 h.api.GetItemKeySampleLink=function()return 'item:100' end
 assert(P.Scan());h.finish({row(100,100,1,0,40),row(100,500,1,0,50)});eq(P.last.ambiguousAliases,1);eq(P.Quote('item:100'),nil);eq(P.last.unique,2)
end)end)
test('alpha2.1: sample link for a different item ID is not used as a canonical quote',function()browse(function(h)
 h.api.GetItemKeySampleLink=function()return 'item:999' end
 assert(P.Scan());h.finish({row(100,500,1,7)});eq(P.Quote('item:999'),nil);eq(P.Quote('item:100'),nil)
end)end)
test('alpha2.1: market change during browse discards data without writing another market',function()browse(function(h)
 assert(P.Scan());J.cfg.market='US-PvP';h.finish();eq(P.last.reason,'market_changed');eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: closing AH cancels pending page and future callbacks',function()browse(function(h)
 assert(P.Scan());h.rows={row(100)};h.emit();J.Emit('AUCTION_HOUSE_CLOSED');h.pump(1);eq(P.last.reason,'auction_house_closed');eq(h.more,0);eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: browse request API exception is recorded without private error text',function()browse(function(h)
 h.api.SendBrowseQuery=function()error('PRIVATE PLAYER NAME')end;assert(not P.Scan());eq(P.last.reason,'request_error');eq(P.Reports().lastAttempt.requests,1);assert(not J.Diagnostics():find('PRIVATE PLAYER NAME',1,true))
end)end)
test('alpha2.1: explicit false request return is not treated as successful execution',function()browse(function(h)
 h.api.SendBrowseQuery=function()return false end;assert(not P.Scan());eq(P.last.reason,'request_rejected');eq(P.Reports().lastSuccess,nil)
end)end)
test('alpha2.1: server readiness false prevents initial request without replacing actual report',function()browse(function(h)
 h.ready=false;assert(not P.Scan());eq(P.last.status,'scanThrottled');eq(h.calls,0);eq(P.Reports().lastAttempt,nil)
end)end)
test('alpha2.1: page throttling waits for readiness event before one next request',function()browse(function(h)
 assert(P.Scan());h.rows={row(100)};h.emit();h.ready=false;h.pump(.5);eq(h.more,0);eq(P.scan.status,'scanThrottled')
 h.ready=true;h.emit('AUCTION_HOUSE_THROTTLED_SYSTEM_READY');eq(h.more,1);h.rows[2]=row(101);h.full=true;h.emit('AUCTION_HOUSE_BROWSE_RESULTS_ADDED');eq(P.last.status,'scanDone')
end)end)
test('alpha2.1: native browse failure retains existing prices and error event category',function()browse(function(h)
 J.db.prices[J.cfg.market]={old={median=4}};assert(P.Scan());h.emit('AUCTION_HOUSE_BROWSE_FAILURE');eq(P.last.status,'scanFailed');eq(P.last.eventCounts.AUCTION_HOUSE_BROWSE_FAILURE,1);eq(J.db.prices[J.cfg.market].old.median,4)
end)end)
test('alpha2.1: local browse countdown decreases without a request or cache poll',function()browse(function(h)
 assert(P.Scan());P.Cancel();eq(P.CooldownRemaining(),15);h.pump(4);eq(P.CooldownRemaining(),11);h.pump(11);eq(P.CooldownRemaining(),0);eq(h.calls,1)
end)end)
test('alpha2.1: cooldown click preserves last actual timeout, failure and success separately',function()browse(function(h)
 assert(P.Scan());h.finish();local success=P.Reports().lastSuccess;h.pump(15);assert(P.Scan());h.pump(45)
 local actual=P.Reports().lastAttempt;local failure=P.Reports().lastFailure;eq(actual.reason,'no_browse_response')
 -- A failed attempt can still be locally blocked inside its request interval; pin current time backwards only for this guard test.
 J.db.scanRequestTimes.browse=J.Epoch();assert(not P.Scan());eq(P.current.status,'scanCooldown');eq(P.Reports().lastAttempt,actual);eq(P.Reports().lastFailure,failure);eq(P.Reports().lastSuccess,success)
 local text=J.Diagnostics();assert(text:find('scan.current.status=scanCooldown',1,true));assert(text:find('scan.lastAttempt.reason=no_browse_response',1,true));assert(text:find('scan.lastSuccess.method=browse',1,true))
end)end)
test('alpha2.1: busy clicks never replace the active report or send another query',function()browse(function(h)
 assert(P.Scan());local s=P.scan;assert(not P.Scan());eq(P.scan,s);eq(h.calls,1);eq(P.Reports().lastAttempt.requests,1)
end)end)
test('alpha2.1: replication cooldown is independent from supported browse method',function()browse(function(h)
 J.db.lastScanAttempt=J.Epoch();eq(P.CooldownRemaining('replicate'),900);eq(P.CooldownRemaining('browse'),0);assert(P.Scan());eq(h.calls,1)
end)end)
test('alpha2.1: synchronous server event is processed after the request returns',function()browse(function(h)
 h.api.SendBrowseQuery=function()h.calls=h.calls+1;h.finish()end
 assert(P.Scan());eq(P.last.status,'scanDone');eq(P.Reports().lastSuccess.requests,1);eq(P.last.events,1)
end)end)
test('alpha2.1: synchronous event followed by rejected request cannot publish a success',function()browse(function(h)
 h.api.SendBrowseQuery=function()h.finish();return false end
 assert(not P.Scan());eq(P.last.status,'scanFailed');eq(J.db.browsePrices,nil);eq(P.Reports().lastSuccess,nil)
end)end)
test('alpha2.1: secret price, quantity or suffix prevents an allegedly complete snapshot',function()
 for _,field in ipairs({'minPrice','totalQuantity','itemSuffix'})do browse(function(h)
  assert(P.Scan());local value=row(100);if field=='itemSuffix'then value.itemKey.itemSuffix=T.makeSecret({})else value[field]=T.makeSecret({})end
  h.finish({value});eq(P.last.status,'scanIncomplete');eq(J.db.browsePrices,nil)
 end)end
end)
test('alpha2.1: restricted completion signal never becomes confirmed full',function()browse(function(h)
 assert(P.Scan());h.rows={row(100)};h.full=T.makeSecret({});h.emit();eq(P.last.status,'scanIncomplete');eq(P.last.reason,'unknown_browse_completion')
end)end)
test('alpha2.1: unreadable result table is a diagnosed failure',function()browse(function(h)
 assert(P.Scan());h.rows=T.makeSecret({row(100)});h.emit();eq(P.last.reason,'unreadable_browse_results');eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: browse results shrinking during paging cancels mixed-query data',function()browse(function(h)
 assert(P.Scan());h.rows={row(100),row(101)};h.emit();h.pump(.5);h.rows={row(200)};h.emit();eq(P.last.reason,'browse_results_replaced');eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: large result set yields after 150 rows and commits statistics in chunks',function()browse(function(h)
 local rows={};for i=1,650 do rows[i]=row(i,100+i)end
 assert(P.Scan());h.finish(rows);assert(P.scan);eq(P.scan.processed,150);eq(J.db.browsePrices,nil)
 for i=1,20 do h.pump(.1)end;eq(P.last.status,'scanDone');eq(P.last.processed,650);eq(P.last.unique,650);eq(P.last.result,nil);eq(P.last.source,nil)
end)end)
test('alpha2.1: existing canonical prices, manual prices and historical snapshots survive browse success',function()browse(function(h)
 J.db.prices[J.cfg.market]={['item:777']={median=50,at=1}};P.Set('item:100',999)
 local s=J.Model.New('saved',J.Epoch(),{zone='old'});s.lots.x={held=1,price={copper=11},name='old'};J.char.history={s}
 assert(P.Scan());h.finish();eq(J.db.prices[J.cfg.market]['item:777'].median,50);eq(P.Quote('item:100').copper,999);eq(s.lots.x.price.copper,11);eq(J.schema,2)
end)end)
test('alpha2.1: unknown item data can be complete as native summaries but never pretend exact variants',function()browse(function(h)
 h.api.GetItemKeySampleLink=nil
 assert(P.Scan());h.finish({row(100,120,20,7)});eq(P.last.status,'scanDone');eq(P.last.scope,'browse_summary_minimum');eq(P.last.unmappedVariants,1);eq(P.Quote('item:100:0:0:0:0:0:7'),nil)
end)end)
test('alpha2.1: missing browse capability is diagnosed for explicit browse method',function()browse(function(h)
 J.cfg.scanMethod='browse';h.api.HasFullBrowseResults=nil;assert(not P.Scan());eq(P.last.status,'scanUnsupported');eq(h.calls,0)
end)end)
test('alpha2.1: method setting imports and exports with no schema migration',function()browse(function(h)
 local count=#J.db.migrationLog;assert(J.Export.Import('JOF2;scanMethod=replicate'));eq(J.cfg.scanMethod,'replicate');local text=J.Export.Settings();assert(J.Export.Import(text));eq(#J.db.migrationLog,count)
 eq(J.Export.Import('JOF2;scanMethod=unverified'),false)
end)end)
test('alpha2.1: Auctionator public API keeps configured order, known day age and exactness',function()browse(function(h)
 local calls=0;patch(_G,'Auctionator',{API={v1={GetAuctionPriceByItemLink=function(caller,link)eq(caller,'JustOneFarm');calls=calls+1;return 333 end,GetAuctionAgeByItemLink=function()return 2 end,IsAuctionDataExactByItemLink=function()return true end}}},function()
  J.cfg.priceSource='custom';J.cfg.providerOrder={'auctionator','manual','own'};P.Set('item:100',999);local quote=P.Quote('item:100');eq(quote.copper,333);eq(quote.at,J.Epoch()-2*86400);eq(quote.metric,'auctionator_api');eq(quote.source,'auctionator');eq(quote.exact,true);eq(calls,1);eq(h.calls,0)
 end)
end)end)
test('alpha2.1: missing or failing Auctionator never triggers a scan or defeats manual prices',function()browse(function(h)
 J.cfg.providerOrder={'auctionator','manual','own'};P.Set('item:100',900)
 patch(_G,'Auctionator',nil,function()eq(P.Quote('item:100').copper,900)end)
 patch(_G,'Auctionator',{API={v1={GetAuctionPriceByItemLink=function()error('private')end}}},function()eq(P.Quote('item:100').copper,900)end);eq(h.calls,0)
end)end)
test('alpha2.1: missing Auctionator age and protected exactness stay unknown or false',function()browse(function(h)
 patch(_G,'Auctionator',{API={v1={GetAuctionPriceByItemLink=function()return 123 end,GetAuctionAgeByItemLink=function()return nil end,IsAuctionDataExactByItemLink=function()return T.makeSecret({})end}}},function()
  J.cfg.providerOrder={'auctionator'};local quote=P.Quote('item:100');eq(quote.at,nil);eq(quote.exact,false)
 end)
end)end)
test('alpha2.1: scanner UI and all new messages render in DE and EN',function()browse(function(h)
 J.UI.Init();assert(P.Scan());h.finish()
 for _,language in ipairs({'enUS','deDE'})do J.SetLocale(language)
  for _,key in ipairs({'scanMethod','scanMethod_auto','scanMethod_browse','scanMethod_replicate','scanCountdown','scanLocalOnly','scanSummaryScope','scanErrorDetails','scanStatusDetails','scanLastFailure','scanItem','scanReceive'})do assert(type(J.L[key])=='string' and #J.L[key]>0,key)end
  J.UI.Show('prices')
 end
end)end)
test('alpha2.1: replication timeout survives immediate cooldown click with real remaining time',function()browse(function(h)
 J.cfg.scanMethod='replicate';h.api.ReplicateItems=function()end;h.api.GetNumReplicateItems=function()return 0 end;h.api.GetReplicateItemInfo=function()end;h.api.GetReplicateItemLink=function()end
 assert(P.Scan());h.pump(45);eq(P.last.reason,'no_replication_event');local report=P.Reports().lastFailure
 assert(not P.Scan());eq(P.CooldownRemaining(),855);eq(P.Reports().lastFailure,report);eq(P.Reports().lastAttempt.reason,'no_replication_event')
 local text=J.Diagnostics();assert(text:find('scan.current.cooldownRemaining=855',1,true));assert(text:find('scan.lastAttempt.requests=1',1,true))
end)end)
test('alpha2.1: many metadata events do not consume timed retry budget immediately',function()browse(function(h)
 local loaded=false;h.api.GetItemKeyInfo=function()if loaded then return {itemName='Loaded',isEquipment=false}end end;h.api.GetItemKeySampleLink=function()return nil end
 assert(P.Scan());h.finish()
 for pass=1,3 do for i=1,20 do h.emit('ITEM_DATA_LOAD_RESULT')end;h.pump(.1);assert(P.scan)end
 eq(P.scan.infoPasses,0);eq(h.loads,1);loaded=true;h.emit('ITEM_DATA_LOAD_RESULT');h.pump(.1);eq(P.last.status,'scanDone')
end)end)
test('alpha2.1: browse result API error records a safe category and keeps old data',function()browse(function(h)
 J.db.prices[J.cfg.market]={old={median=42}};assert(P.Scan());h.api.GetBrowseResults=function()error('PRIVATE ERROR')end;h.emit()
 eq(P.last.status,'scanFailed');eq(P.last.apiErrors['call:C_AuctionHouse.GetBrowseResults'],1);eq(J.db.prices[J.cfg.market].old.median,42);assert(not J.Diagnostics():find('PRIVATE ERROR',1,true))
end)end)
test('alpha2.1: more-results API failure is terminal without another request',function()browse(function(h)
 h.api.RequestMoreBrowseResults=function()h.more=h.more+1;error('failure')end;assert(P.Scan());h.rows={row(100)};h.emit();h.pump(.5)
 eq(P.last.status,'scanFailed');eq(P.last.requests,2);h.pump(60);eq(h.more,1);eq(J.db.browsePrices,nil)
end)end)
test('alpha2.1: native bag item key can price a variant with no sample-link alias',function()browse(function(h)
 h.api.GetItemKeySampleLink=function()return nil end;assert(P.Scan());h.finish({row(100,555,1,7)})
 local key=P.Key('item:100:0:0:0:0:0:7');J.Inventory.slots={['0:1']={key=key}}
 patch(_G,'ItemLocation',{CreateFromBagAndSlot=function(self,bag,slot)eq(bag,0);eq(slot,1);return {bag=bag,slot=slot}end},function()
  h.api.GetItemKeyFromItem=function()return {itemID=100,itemLevel=0,itemSuffix=7,battlePetSpeciesID=0}end
  eq(P.Quote(key).copper,555);T.setCombat(true);eq(P.Quote(key),nil);T.setCombat(false)
 end)
end)end)
test('alpha2.1: snapshot and terminal reports persist without raw offer tables',function()browse(function(h)
 assert(P.Scan());h.finish();local saved=JustOneFarmDB;P.last=nil;P.current=nil;assert(J.InitDB());P.Enable();eq(JustOneFarmDB,saved);eq(P.last.status,'scanDone');eq(P.last.result,nil);eq(P.Quote('item:100').copper,120)
end)end)
test('alpha2.1: unrelated search query hook cancels instead of mixing another search',function()browse(function(h)
 local hooks={};h.api.SendSearchQuery=function()end
 patch(_G,'hooksecurefunc',function(owner,name,callback)eq(owner,h.api);hooks[name]=callback end,function()
  P.browseHooked=nil;P.Enable();assert(P.Scan());hooks.SendSearchQuery();eq(P.last.reason,'browse_query_replaced');eq(J.db.browsePrices,nil)
 end)
end)end)
test('alpha2.1: large price catalogs yield and retain only the correct visible top 150',function()browse(function(h)
 local rows={};for i=1,650 do rows[i]=row(i,100+i)end;assert(P.Scan());h.finish(rows);for i=1,20 do h.pump(.1)end
 local page,busy=P.Catalog('','value',true);assert(busy);assert(#page<=150);local same=P.Catalog('','value',true);eq(same,page)
 for i=1,10 do h.pump(.1)end;local sorted,loading=P.Catalog('','value',true);eq(loading,false);eq(#sorted,150);eq(P.DisplayPrice(sorted[1].value),750);eq(P.DisplayPrice(sorted[150].value),601)
end)end)
test('alpha2.1: catalog search, sort and language changes invalidate cached presentation',function()browse(function(h)
 assert(P.Scan());h.finish({row(100,300),row(101,100),row(102,200)})
 local page=P.Catalog('Item 10','value',false);eq(#page,3);eq(page[1].value.lowest,100)
 local reverse=P.Catalog('Item 10','value',true);eq(reverse[1].value.lowest,300);assert(reverse~=page)
 J.SetLocale('enUS');P.Catalog('','name',false);local old=P.catalog;J.SetLocale('deDE');P.Catalog('','name',false);assert(old~=P.catalog)
end)end)
test('alpha2.1: countdown formats mm:ss and price tab refreshes while only cooldown is active',function()browse(function(h)
 J.cfg.scanMethod='replicate';h.api.ReplicateItems=function()end;h.api.GetNumReplicateItems=function()return 0 end;h.api.GetReplicateItemInfo=function()end;h.api.GetReplicateItemLink=function()end
 assert(P.Scan());P.Cancel();eq(P.CooldownText(),'15:00');h.pump(28);eq(P.CooldownText(),'14:32')
 J.UI.Init();J.UI.tab='prices';J.UI.main:Show();J.UI.dirty=false;local count=0
 patch(J.UI,'Refresh',function()count=count+1 end,function()J.UI.ticker.scripts.OnUpdate(J.UI.ticker,.5)end);eq(count,1)
end)end)
test('alpha2.1: combat pause during chunked browse finalization resumes without extra queries',function()browse(function(h)
 local rows={};for i=1,350 do rows[i]=row(i,100+i)end;rows[1]=row(999,333,1,0,40);rows[2]=row(999,555,1,0,50);assert(P.Scan());h.finish(rows);h.pump(.1);h.pump(.1)
 T.setCombat(true);h.pump(.1);eq(P.scan.status,'scanPaused');eq(J.db.browsePrices,nil)
 T.setCombat(false);h.emit('PLAYER_REGEN_ENABLED');for i=1,10 do h.pump(.1)end
 eq(P.last.status,'scanDone');eq(P.last.unique,350);eq(P.last.ambiguousAliases,1);eq(P.last.requests,1);eq(h.more,0)
end)end)
