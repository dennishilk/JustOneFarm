local T=...;local J,test,eq=T.J,T.test,T.eq
local P,D,Data=J.Prices,J.DE,J.DEData
local function patch(t,k,v,fn)local old=t[k];t[k]=v;local ok,why=pcall(fn);t[k]=old;assert(ok,why)end
local function tableText(changes)
    local fields={"JOFDE1","build=mock-build","source=Own verified test reference","item=item:100","1|item:2=2,item:3=1","3|item:2=4"}
    for k,v in pairs(changes or {}) do fields[k]=v end
    return table.concat(fields,"\n")
end
local function prices()
    P.Set('item:2',100);P.Set('item:3',300)
end
local function withProviders(fn)
    T.db();local calls={auctioneer=0,auctionator=0,scan=0}
    patch(_G,'AucAdvanced',{API={GetMarketValue=function()calls.auctioneer=calls.auctioneer+1;return 700 end}},function()
    patch(_G,'Auctionator',{API={v1={GetAuctionPriceByItemLink=function()calls.auctionator=calls.auctionator+1;return 600 end}}},function()
    patch(P,'Scan',function()calls.scan=calls.scan+1;error('No implicit scans')end,function()fn(calls)end)end)end)
end
test('alpha3: release version and schema remain consistent',function()T.db();eq(J.version,'1.0.2');eq(J.schema,2);eq(J.displayName,'Just One Farm')end)
test('alpha3: fresh defaults are quiet and automatically detect prices',function()T.db();eq(J.cfg.notifyChat,false);eq(J.cfg.loginMessage,false);eq(J.cfg.priceSource,'auto');eq(J.cfg.deTableEnabled,false)end)
test('alpha3: old user priorities and explicit chat preference survive',function()
    JustOneFarmDB={schema=2,settings={providerOrder={'own','manual'},notifyChat=true},characters={}}
    assert(J.InitDB());eq(J.cfg.priceSource,'custom');eq(P.Order()[1],'own');eq(J.cfg.notifyChat,true)
end)
test('alpha3: legacy character settings and profiles preserve provider order',function()
    T.db();J.db.profiles.old={providerOrder={'tsm','own'}};assert(J.Profile('old','load'));eq(J.cfg.priceSource,'custom');eq(P.Order()[1],'tsm')
    J.char.settings={providerOrder={'auctionator'}};assert(J.InitDB());eq(J.cfg.priceSource,'custom');eq(P.Order()[1],'auctionator')
end)
test('alpha3: source mode settings roundtrip and old imports choose custom',function()
    T.db();assert(J.Export.Import('JOF2;priceSource=manual;deTableEnabled=true;loginMessage=true'));eq(J.cfg.priceSource,'manual')
    local text=J.Export.Settings();J.cfg.priceSource='auto';assert(J.Export.Import(text));eq(J.cfg.priceSource,'manual');eq(J.cfg.deTableEnabled,true)
    assert(J.Export.Import('JOF1;providerOrder=own,manual'));eq(J.cfg.priceSource,'custom');eq(P.Order()[1],'own')
end)
test('alpha3: invalid source mode is rejected atomically',function()T.db();assert(not J.Export.Import('JOF2;scale=1.2;priceSource=remote'));eq(J.cfg.scale,1);assert(not J.SetOption('priceSource','remote'))end)
for _,mode in ipairs({'auto','auctioneer'}) do
    test('alpha3: '..mode..' prefers Auctioneer without querying AH',function()withProviders(function(calls)
        J.cfg.priceSource=mode;J.db.prices.UNCONFIGURED={['item:100']={median=200,at=J.Epoch()}}
        local q=P.Quote('item:100');eq(q.source,'auctioneer');eq(q.copper,700);eq(q.at,nil);eq(calls.scan,0);eq(calls.auctionator,0)
    end)end)
end
test('alpha3: explicit manual prices override automatic addon quotes',function()withProviders(function(calls)P.Set('item:100',11);eq(P.Quote('item:100').copper,11);eq(calls.auctioneer,0)end)end)
test('alpha3: internal mode uses existing own data before installed addons',function()withProviders(function(calls)
    J.cfg.priceSource='internal';J.db.prices.UNCONFIGURED={['item:100']={median=200,at=J.Epoch()}};eq(P.Quote('item:100').source,'own');eq(calls.auctioneer,0)
end)end)
test('alpha3: manual-only mode never calls external getters',function()withProviders(function(calls)
    J.cfg.priceSource='manual';eq(P.Quote('item:100'),nil);eq(calls.auctioneer,0);eq(calls.auctionator,0)
    J.db.prices.UNCONFIGURED={['item:100']={median=88,at=J.Epoch()}};eq(P.Quote('item:100').copper,88);eq(calls.scan,0)
end)end)
test('alpha3: missing Auctioneer price falls back without starting a scan',function()withProviders(function(calls)
    patch(AucAdvanced.API,'GetMarketValue',function()return nil end,function()local q=P.Quote('item:100');eq(q.source,'auctionator');eq(q.copper,600);eq(calls.scan,0)end)
end)end)
for _,case in ipairs({{'negative',-1},{'infinite',math.huge},{'NaN',0/0},{'secret',T.secret},{'excessive',1e14}}) do
    local bad=case[2]
    test('alpha3: invalid optional Auctioneer value falls back '..case[1],function()withProviders(function()
        patch(AucAdvanced.API,'GetMarketValue',function()return bad end,function()eq(P.Quote('item:100').source,'auctionator')end)
    end)end)
end
test('alpha3: provider exception falls back and records no raw error text',function()withProviders(function()
    patch(AucAdvanced.API,'GetMarketValue',function()error('PRIVATE ERROR')end,function()eq(P.Quote('item:100').source,'auctionator');assert(J.errors['API:AucAdvanced.API.GetMarketValue'])end)
end)end)
test('alpha3: provider detection is dynamic, separate from data availability',function()withProviders(function(calls)
    eq(P.Status().providers.auctioneer,true);eq(calls.auctioneer,0);eq(P.Status().last,nil)
    J.cfg.priceSource='manual';eq(P.Quote('item:100'),nil);eq(P.Status().last.missing,true);eq(P.Status().providers.auctioneer,true)
    J.cfg.priceSource='internal';eq(P.Status().last,nil)
end)end)
test('alpha3: price mode and display settings do not pause active runs',function()local s=T.active();assert(J.SetOption('priceSource','manual'));assert(J.SetOption('deTableEnabled',true));eq(s.status,'running')end)
test('alpha3: weighted local DE table preserves joint outcomes and source',function()
    T.db();prices();assert(Data.Import(tableText()));eq(J.cfg.deTableEnabled,false);eq(Data.Analysis('item:100'),nil)
    J.cfg.deTableEnabled=true;local a=Data.Analysis('item:100');eq(a.value,425);eq(a.complete,true);eq(a.materials['item:3'].chance,.25);eq(a.materials['item:2'].meanQuantity,3.5);eq(a.provenance,'Own verified test reference');eq(a.n,nil)
end)
test('alpha3: exact variant references do not bleed into other suffixes',function()
    T.db();prices();assert(Data.Import(tableText({[4]='item=item:100:0:0:0:0:0:6'})));J.cfg.deTableEnabled=true
    assert(Data.Analysis('item:100:0:0:0:0:0:6'));eq(Data.Analysis('item:100'),nil);eq(Data.Analysis('item:100:0:0:0:0:0:7'),nil)
end)
test('alpha3: local DE table export roundtrips deterministically',function()
    T.db();assert(Data.Import(tableText()));local text=Data.Export('item:100');assert(Data.Import(text));eq(Data.Export('item:100'),text)
end)
local invalid={
    {'header',{[1]='JOFDE2'}},{'build',{[2]='build=other-build'}},{'unknown build',{[2]='build=UNKNOWN'}},
    {'empty source',{[3]='source='}},{'blank source',{[3]='source=  '}},{'markup source',{[3]='source=|cfffffffftest'}},
    {'trailing field',{[4]='item=item:100:0'}},{'huge item ID',{[4]='item=item:10000000000'}},
    {'zero weight',{[5]='0|item:2=1'}},{'negative weight',{[5]='-1|item:2=1'}},{'fractional weight',{[5]='0.5|item:2=1'}},
    {'huge weight',{[5]='100001|item:2=1'}},{'zero quantity',{[5]='1|item:2=0'}},{'huge quantity',{[5]='1|item:2=1001'}},
    {'empty outcome',{[5]='1|'}},{'duplicate material',{[5]='1|item:2=1,item:2=2'}},{'source as output',{[5]='1|item:100=1'}},
    {'empty material token',{[5]='1|item:2=1,'}},{'noncanonical output',{[5]='1|item:2:0=1'}},
    {'script',{[5]='1|error("SHOULD NOT EXECUTE")'}},{'control',{[3]='source=foo\1bar'}},
}
for _,case in ipairs(invalid) do test('alpha3: local DE import rejects '..case[1]..' atomically',function()
    T.db();assert(Data.Import(tableText()));local previous=J.db.deTables['item:100'];assert(not Data.Import(tableText(case[2])));eq(J.db.deTables['item:100'],previous)
end)end
test('alpha3: import size and outcome/material bounds are enforced',function()
    T.db();eq(Data.Parse(string.rep('x',12001)),nil)
    local text=tableText({[5]='1|item:2=1,item:3=1,item:4=1,item:5=1,item:6=1,item:7=1,item:8=1,item:9=1,item:10=1'});eq(Data.Parse(text),nil)
    eq(Data.Parse(tableText()..string.rep('\n1|item:2=1',19)),nil)
end)
test('alpha3: import cap preserves existing entries but allows replacement',function()
    T.db();for i=1,200 do J.db.deTables['item:'..i]={} end
    assert(not Data.Import(tableText({[4]='item=item:999'})));assert(Data.Import(tableText()))
end)
test('alpha3: import blocked in combat and during pending capture',function()
    T.db();T.setCombat(true);assert(not Data.Import(tableText()));T.setCombat(false);D.pending={};assert(not Data.Import(tableText()));D.pending=nil;eq(next(J.db.deTables),nil)
end)
test('alpha3: reference from a prior build is not activated after reload',function()
    T.db();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true
    patch(_G,'GetBuildInfo',function()return '1.60.1','new-build' end,function()eq(Data.Analysis('item:100'),nil);eq(D.Estimate('item:100').source,'deNoData')end)
end)
test('alpha3: corrupt persisted reference fails closed',function()
    T.db();J.cfg.deTableEnabled=true;J.db.deTables['item:100']={key='item:100',build='mock-build',source='Test',outcomes={{weight=-1,materials={['item:2']=1}}}}
    eq(Data.Analysis('item:100'),nil);eq(Data.Export('item:100'),nil);eq(D.Estimate('item:100').source,'deNoData')
end)
test('alpha3: observations without build identity remain stored but are not used',function()
    T.db();prices();local record={n=1,outcomes={{['item:2']=1}}};J.db.observations['item:100']=record
    eq(D.Analysis('item:100'),nil);eq(D.Estimate('item:100').source,'deNoData');eq(J.db.observations['item:100'],record)
end)
test('alpha3: missing material price remains incomplete, complete zero remains valid',function()
    T.db();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true;P.Set('item:2',100)
    local a=D.Estimate('item:100');eq(a.complete,false);eq(D.Snapshot('item:100'),nil)
    P.Set('item:2',0);P.Set('item:3',0);a=D.Estimate('item:100');eq(a.complete,true);eq(a.value,0);eq(D.Snapshot('item:100').copper,0)
end)
test('alpha3: observed current-build outcomes take precedence over local reference',function()
    T.db();prices();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true
    J.db.observations['item:100']={n=1,build='mock-build',outcomes={{['item:3']=2}}}
    local a=D.Estimate('item:100');eq(a.source,'deObserved');eq(a.value,600);eq(a.eligibility,'deConfirmed')
end)
test('alpha3: DE eligibility distinguishes candidate, unknown and excluded classes',function()
    T.db();eq(D.Eligibility('item:100',{quality=2,classID=2}),'deCandidate');eq(D.Eligibility('item:100',{quality=3,classID=4}),'deCandidate')
    eq(D.Eligibility('item:100',{quality=2}),'deUnknownEligibility');eq(D.Eligibility('item:100',{quality=1,classID=4}),'deIneligible');eq(D.Eligibility('item:100',{quality=2,classID=7}),'deIneligible')
end)
test('alpha3: potential is a frozen alternative, never added to farm net',function()
    T.db();prices();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true
    local s=T.run();J.Model.Acquire(s,'item:100',2,{vendor=100,disenchant=D.Snapshot('item:100')},'farm')
    local b=J.Model.Summary(s);eq(b.dePotential,850);eq(b.deItems,2);eq(b.net,200)
    P.Set('item:2',999);eq(J.Model.Summary(s).dePotential,850)
    for _,fmt in ipairs({'markdown','text','csv','json'}) do assert(J.Export.Report(s,fmt):find('850',1,true) or fmt=='markdown' or fmt=='text') end
end)
test('alpha3: material conversion removes source alternative and does not double-count',function()
    T.db();local s=T.run();J.Model.Acquire(s,'item:100',1,{vendor=100,disenchant={copper=500}},'farm')
    assert(J.Model.Convert(s,'item:100',1,{{key='item:2',count=2,info={vendor=200}}},false))
    local b=J.Model.Summary(s);eq(b.deItems,0);eq(b.dePotential,0);eq(b.net,400)
end)
test('alpha3: external and unassigned stock never enters DE potential',function()
    T.db();local s=T.run();J.Model.Acquire(s,'item:100',1,{vendor=100,disenchant={copper=500}},'external');eq(J.Model.Summary(s).dePotential,0)
    J.Model.Acquire(s,'item:100',2,{},'farm');J.Model.Outflow(s,'item:100',2);eq(J.Model.Summary(s).dePotential,0)
end)
test('alpha3: DE estimate snapshot avoids work in combat',function()
    T.db();T.setCombat(true);patch(D,'Estimate',function()error('No heavy estimate in combat')end,function()eq(D.Snapshot('item:100'),nil)end);T.setCombat(false)
end)
test('alpha3: actual loot receipt saves one DE alternative and later receipts reuse it',function()
    local s=T.active();prices();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true
    J.Inventory.LootMessage('You receive loot: '..T.link..'x2.');eq(s.lots[T.key].disenchant.copper,425);eq(J.Model.Summary(s).dePotential,850)
    patch(D,'Snapshot',function()error('No repeated estimate needed')end,function()J.Inventory.LootMessage('You receive loot: '..T.link..'.')end)
    eq(s.lots[T.key].received,3);eq(J.Model.Summary(s).dePotential,1275);eq(J.Model.Summary(s).net,300)
end)
test('alpha3: actual combat and excluded receipts do not create an alternative',function()
    local s=T.active();prices();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true;T.setCombat(true)
    J.Inventory.LootMessage('You receive loot: '..T.link..'.');eq(s.lots[T.key].disenchant,nil);eq(J.Model.Summary(s).dePotential,0);T.setCombat(false)
    s=T.active();prices();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true;J.Inventory.context.mail=true
    J.Inventory.LootMessage('You receive loot: '..T.link..'.');eq(s.lots[T.key].disenchant,nil);eq(s.lots[T.key].external,1)
end)
test('alpha3: reference tooltip keeps values without provenance or invented sample interval',function()
    T.db();prices();assert(Data.Import(tableText()));J.cfg.deTableEnabled=true;J.cfg.tooltipDetails=true;J.cfg.tooltipExtended=true
    local tip=T.obj();tip.GetItem=function()return 'Test',T.link end;local lines,rows={},{}
    tip.AddLine=function(_,text)lines[#lines+1]=text end;tip.AddDoubleLine=function(_,a,b)rows[a]=b end
    tooltipCallback(tip,{stackCount=1});eq(rows[J.L.expected],J.TooltipMoney(425))
    local text=table.concat(lines,'\n');assert(not text:find('Own verified test reference',1,true));assert(not text:find(J.L.deReferenceCaveat,1,true));assert(not text:find('95%',1,true))
end)
test('alpha3: portrait and link card reuse native frames in DE and EN',function()
    T.db();J.UI.Init();local U=J.UI;local original
    for _,language in ipairs({'deDE','enUS'}) do J.SetLocale(language)
        for _,width in ipairs({520,720}) do U.scroll.w=width;U.tab='about';U.Render();assert(U.aboutCard:IsShown());assert(U.aboutCard.h>200);assert(U.y<0);original=original or U.aboutCard;eq(U.aboutCard,original) end
    end
    U.tab='diagnostics';U.Render();eq(U.aboutCard:IsShown(),false);J.SetLocale('deDE')
end)
test('alpha3: About URLs copy exactly, without invoking external actions',function()
    T.db();J.UI.Init();local U=J.UI;U.tab='about';U.Render()
    local expected={'https://www.dennishilk.com','https://github.com/dennishilk','https://www.youtube.com/@dennishilk'}
    for i,url in ipairs(expected) do local b=U.aboutCard.links[i];b.scripts.OnClick(b);eq(U.copy.edit:GetText(),url);eq(U.copy.edit:HasFocus(),true) end
end)
test('alpha3: new pages and settings render with complete localization',function()
    T.db();J.UI.Init();local U=J.UI
    for _,language in ipairs({'deDE','enUS'}) do J.SetLocale(language)
        for _,tab in ipairs({'prices','diagnostics','disenchant','about'}) do U.tab=tab;U.Render() end
        for _,section in ipairs({'prices','notifications','modulesTitle'}) do U.tab='settings';U.settingSection=section;U.Render() end
        for _,mode in ipairs({'auto','auctioneer','internal','manual','custom'}) do assert(J.L['priceSource_'..mode]);assert(J.SetOption('priceSource',mode));U.Render() end
    end
    J.SetLocale('deDE')
end)
test('alpha3: DE table dialog requires explicit import and explicit enable',function()
    T.db();J.UI.Init();J.UI.DETableDialog();local f=J.UI.deTableDialog;eq(next(J.db.deTables),nil)
    f.edit:SetText(tableText());f.apply.scripts.OnClick(f.apply);assert(J.db.deTables['item:100']);eq(J.cfg.deTableEnabled,false)
end)
test('alpha3: diagnostics identifies provider mode and local DE provenance policy',function()
    T.db();J.cfg.priceSource='manual';local text=J.Diagnostics();assert(text:find('price.source_mode=manual',1,true));assert(text:find('LOCAL_OBSERVATIONS_THEN_OPT_IN_LOCAL_REFERENCE',1,true));assert(text:find('MOCKS_ONLY',1,true))
end)
