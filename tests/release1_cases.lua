local T=...;local J,test,eq=T.J,T.test,T.eq
local P,D=J.Prices,J.DE
local function patch(t,k,v,fn)local old=t[k];t[k]=v;local ok,why=pcall(fn);t[k]=old;assert(ok,why)end
local function info(id,quality,level,class,binding)
    return 'Localized '..id,'item:'..id,quality or 2,level or 40,1,'Type','Subtype',1,class==7 and '' or 'INVTYPE_WEAPON',123,100,class or 2,0,binding or 0,0
end
local function tip(link)
    local f=T.obj();f.countLines=3;f.rows={};f.hooks={};f.calls=0
    f.GetItem=function()return 'Test',link or T.link end
    f.NumLines=function(self)return self.countLines end
    f.AddLine=function(self,text)self.countLines=self.countLines+1;self.rows[#self.rows+1]={text}end
    f.AddDoubleLine=function(self,a,b,r,g,blue)self.countLines=self.countLines+1;self.rows[#self.rows+1]={a,b,r,g,blue}end
    f.HookScript=function(self,event,fn)self.calls=self.calls+1;self.hooks[event]=fn end
    return f
end
test('release1: version comes from TOC metadata, footer contains no development label',function()
    T.db();eq(J.version,C_AddOns.GetAddOnMetadata('JustOneFarm','Version'));eq(J.version,'1.0.2');J.UI.Init();J.UI.Refresh()
    local text=J.UI.testLabel:GetText();assert(text:find('Just One Farm · v'..J.version..' · WoW Forever',1,true));assert(not text:lower():find('alpha',1,true));assert(not text:find(J.L.test,1,true))
end)
for _,class in ipairs({2,4}) do for _,quality in ipairs({2,3,4}) do
    for _,bracket in ipairs(J.DEBuiltin.tables[class][quality]) do
        local low,high=bracket[1],bracket[2]
        test('release1: bundled reference boundary '..class..'/'..quality..'/'..low..'-'..high,function()
            T.db();local total=0;for i=3,#bracket do total=total+bracket[i][1] end;eq(total,100)
            for _,level in ipairs({low,high}) do local a=D.Estimate('item:9000000',{classID=class,quality=quality,level=level});eq(a.source,'deBuiltin');eq(a.estimated,true);assert(next(a.materials)) end
        end)
    end
end end
test('release1: bundled reference needs no import, addon or recorded outcome',function()
    T.db();eq(J.cfg.deTableEnabled,false);eq(next(J.db.observations),nil);local a=D.Estimate('item:9000000',{classID=4,quality=2,level=40});eq(a.source,'deBuiltin');eq(a.complete,false);assert(a.materials['item:11137']);eq(P.scan,nil)
end)
test('release1: reported Forever weapon exception uses Greater Magic essence at 21-30',function()
    T.db();for _,level in ipairs({21,25,26,30}) do local a=D.Estimate('item:9000000',{classID=2,quality=2,level=level});assert(a.materials['item:10939']);eq(a.materials['item:10998'],nil);eq(a.materials['item:11082'],nil);eq(a.estimated,true) end
end)
test('release1: known non-DE and special loot items never receive regular predictions',function()
    T.db();local metadata={classID=2,quality=2,level=40};eq(D.Eligibility('item:11287',metadata),'deIneligible');eq(D.Estimate('item:11287',metadata).source,'deNoData')
    eq(D.Estimate('item:242266',metadata).source,'deNoData');eq(D.Eligibility('item:242266',metadata),'deSpecialUnknown')
end)
test('release1: unsupported low rare and unknown metadata remain unknown',function()
    T.db();eq(D.Estimate('item:9000000',{classID=2,quality=3,level=10}).source,'deNoData');eq(D.Estimate('item:9000000',{classID=7,quality=2,level=40}).source,'deNoData');eq(D.Estimate('item:9000000',{}).source,'deNoData')
end)
test('release1: current observations override bundled reference',function()
    T.db();J.db.observations['item:9000000']={n=1,build='mock-build',outcomes={{['item:2']=1}}};local a=D.Estimate('item:9000000',{classID=4,quality=2,level=40});eq(a.source,'deObserved');eq(a.estimated,nil)
end)
test('release1: DE expectation uses all material prices and midpoint quantity once',function()
    T.db();P.Set('item:11137',100);P.Set('item:11135',200);P.Set('item:11139',300)
    local a=D.Estimate('item:9000000',{classID=4,quality=2,level=40});eq(a.complete,true);eq(a.value,188)
    J.db.manual.UNCONFIGURED['item:11139']=nil;J.tooltipCache={};a=D.Estimate('item:9000000',{classID=4,quality=2,level=40});eq(a.complete,false);assert(a.value>0)
end)
test('release1: recommendation compares alternatives without adding them',function()
    T.db();local best=D.Compare({vendor=100},{copper=400},{complete=true,value=500});eq(best.kind,'useDE');eq(best.copper,500)
    best=D.Compare({vendor=100,bound=true},{copper=99999},{complete=false,value=500});eq(best.kind,'useVendor');eq(best.copper,100)
    J.cfg.feeBps=5000;best=D.Compare({vendor=250},{copper=400},{complete=false});eq(best.kind,'useVendor')
    best=D.Compare({vendor=250},{copper=400},{complete=true,value=300});eq(best.kind,'useVendor')
    best=D.Compare({vendor=250},{copper=400},{complete=true,value=300},0);eq(best.kind,'useAH');eq(best.copper,400)
end)
test('release1: soulbound stock and consumption use vendor, retaining original quote',function()
    T.db();local s=T.run();local l=J.Model.Acquire(s,'item:9000000',2,{vendor=100,price={copper=99999,source='auctioneer'},bindType=1},'farm')
    eq(l.bound,true);eq(l.price.copper,99999);eq(J.Model.Summary(s).loot,200);assert(J.Model.Consume(s,l.key,1));eq(s.farmConsumption,100)
end)
test('release1: binding follows public bag facts and mixed variants stay conservative',function()
    T.db();J.Inventory.slots={['0:1']={key=T.key,bound=false},['0:2']={key=T.key,bound=true}}
    eq(P.Binding(T.link,{bindType=2}),true);J.Inventory.slots={['0:1']={key=T.key,bound=false}};eq(P.Binding(T.link,{bindType=2}),false);eq(P.Binding(T.link,{bindType=1}),true)
end)
test('release1: loot rows hide exhausted stock without deleting historical receipts',function()
    T.db();J.UI.Init();local s=T.run();local l=J.Model.Acquire(s,'item:9000000',2,{vendor=100},'farm');assert(J.Model.Sell(s,l.key,2,200))
    local rows={};patch(J.UI,'Row',function(name,value)rows[#rows+1]={name,value}end,function()J.UI.Begin();J.UI.Loot(s)end)
    eq(#rows,1);eq(l.received,2);eq(l.sold,2);eq(J.Model.Summary(s).sales,200)
    J.cfg.lootShowHistory=true;rows={};patch(J.UI,'Row',function(name,value)rows[#rows+1]={name,value}end,function()J.UI.Begin();J.UI.Loot(s)end)
    eq(rows[1][2],J.L.noLongerHeld);assert(rows[1][1]:find('x0',1,true));eq(l.received,2)
end)
test('release1: unknown item value is distinct from a genuinely known zero',function()
    T.db();local s=T.run();J.Model.Acquire(s,'item:1',1,{},'farm');J.Model.Acquire(s,'item:2',1,{vendor=0},'farm');eq(J.Model.Summary(s).missing,1)
end)
test('release1: automatic DE tooltip shows materials without extended mode',function()
    T.db();J.cfg.tooltipExtended=false
    patch(C_Item,'GetItemInfo',function(link)return info(P.ID(link),2,40,P.ID(link)==100 and 4 or 7)end,function()
        patch(C_Item,'GetItemQualityColor',function()return .1,.8,.2 end,function()
            local f=tip();J.AddItemTooltip(f,{stackCount=1});local text='';local colored=false
            for _,row in ipairs(f.rows) do text=text..row[1]..'\n';if row[1]:find('Localized 11137',1,true) then eq(row[3],.1);colored=true end end
            assert(text:find('×1–2',1,true));assert(text:find('75.0 %',1,true));assert(not text:find(J.L.deClassicEstimate,1,true));assert(colored)
        end)
    end)
end)
test('release1: tooltip deduplicates rebuild callbacks and hooks only once per frame',function()
    T.db();local f=tip();local data={stackCount=2};J.AddItemTooltip(f,data);local n=f.countLines
    J.AddItemTooltip(f,data);eq(f.countLines,n);eq(f.calls,2)
    f.hooks.OnTooltipCleared(f);f.countLines=3;J.AddItemTooltip(f,data);eq(f.countLines,n);eq(f.calls,2)
end)
test('release1: one-second tooltip cache bounds repeated quote work and expires',function()
    T.db();local count=0;patch(P,'Quote',function()count=count+1;return nil end,function()
        J.TooltipValue(T.link);J.TooltipValue(T.link);eq(count,1);T.advance(1.1);J.TooltipValue(T.link);eq(count,2)
    end)
end)
test('release1: optional provider prices update on new reads without rescanning',function()
    T.db();J.cfg.priceSource='auto';local value=100
    patch(_G,'AucAdvanced',{API={GetMarketValue=function()return value end}},function()
        eq(P.Quote(T.link).copper,100);value=200;eq(P.Quote(T.link).copper,200);eq(P.scan,nil);eq(P.Status().last.at,nil)
    end)
end)
test('release1: stale and unknown-age prices are explicitly different',function()
    T.db();local text=P.AgeLabel({at=J.Epoch()-10*86400});assert(text:find(J.L.stalePrice,1,true));eq(P.AgeLabel({}),J.L.priceUnknownAge)
end)
test('release1: same names and equal damage do not merge unrelated effects',function()
    T.db();local s=T.run();s.damage={[101]=500,[102]=500};s.spellInfo={[101]={name='Schildstachel'},[102]={name='Thoriumschildstachel'}}
    patch(C_Spell,'GetSpellName',function()return 'Same display name' end,function()local rows=J.Combat.Rows(s,'damage',true);eq(#rows,2);eq(rows[1].value,500);eq(rows[2].value,500)end)
end)
test('release1: native absorb revisions replace values rather than doubling them',function()
    T.db();local s=T.run();J.Model.Segment(s,'1','absorbed',{[501]=40},5);J.Model.Segment(s,'1','absorbed',{[501]=60},5);eq(s.absorbed[501],60)
    s.spellInfo={[501]={name='Brust – Absorption'}};eq(#J.Combat.Rows(s,'absorbed',false),1)
end)
test('release1: genuine meter gaps get readable explanations and remain partial',function()
    T.db();local s=T.run();s.flags.meterMissing=true;local _,partial=J.Combat.Coverage(s);eq(partial,true);eq(J.Combat.CoverageText(s),J.L.coverage_meterMissing)
    s.flags.meterMissing=nil;s.flags.boundary=true;assert(J.Combat.CoverageText(s):find(J.L.coverage_boundary,1,true));eq(select(2,J.Combat.Coverage(s)),true)
end)
test('release1: original-avatar card fits normal and minimum native viewport with wrapping',function()
    T.db();J.UI.Init();local U=J.UI
    for _,language in ipairs({'deDE','enUS'}) do J.SetLocale(language)
        for _,width in ipairs({536,636}) do U.scroll.w=width;U.scroll.h=426;U.tab='about';U.Begin();U.About();local f=U.aboutCard
            local fields={f.title,f.claim,f.name,f.bio,f.faction,f.description,f.privacy};for _,b in ipairs(f.links) do fields[#fields+1]=b.label end
            for _,field in ipairs(fields) do field.GetStringHeight=function(self)
                local lines=0;for line in (self:GetText()..'\n'):gmatch('(.-)\n') do local _,length=line:gsub('[^\128-\191]','');lines=lines+math.max(1,math.ceil(length*5.7/math.max(1,self.w or 300))) end;return lines*12
            end end
            U.Begin();U.About();assert(-U.y+20<=426,'About exceeds minimum viewport: '..tostring(-U.y+20))
        end
    end
    J.SetLocale('deDE')
end)
test('release1: optional support URL copies exactly without browser action',function()
    T.db();J.UI.Init();J.UI.tab='about';J.UI.Render();eq(#J.UI.projectLinks,4);local b=J.UI.aboutCard.links[4];b.scripts.OnClick(b);eq(J.UI.copy.edit:GetText(),'https://buymeacoffee.com/dennishilk')
end)
test('release1: expert DE tools are optional, not required for normal tooltip data',function()
    T.db();eq(J.cfg.deExpert,false);J.UI.Init();J.UI.tab='disenchant';J.UI.Render();assert(D.Estimate('item:9000000',{classID=2,quality=2,level=40}).materials)
    assert(J.SetOption('deExpert',true));J.UI.Render()
end)
test('release1: async localized material load requests once and rebuilds on its event',function()
    T.db();local loaded=false;local requests={};J.tooltipLoads={}
    patch(C_Item,'GetItemInfo',function(link)
        local id=P.ID(link);if id~=100 and not loaded then return nil end
        return info(id,2,40,id==100 and 4 or 7)
    end,function()patch(C_Item,'RequestLoadItemDataByID',function(id)requests[id]=(requests[id] or 0)+1 end,function()
        local f=tip();local rebuilds=0;f.RebuildFromTooltipInfo=function()rebuilds=rebuilds+1 end
        J.AddItemTooltip(f,{stackCount=1});eq(requests[11137],1);eq(requests[11135],1);eq(requests[11139],1)
        f.hooks.OnTooltipCleared(f);f.countLines=3;J.AddItemTooltip(f,{stackCount=1});eq(requests[11137],1)
        loaded=true;J.Emit('GET_ITEM_INFO_RECEIVED',11137,true);eq(rebuilds,1);eq(J.tooltipLoads[11137],nil)
    end)end)
end)
test('release1: additional foreign tooltip lines do not duplicate this addon',function()
    T.db();local f=tip();local data={stackCount=1};J.AddItemTooltip(f,data);f:AddLine('Another addon');local n=f.countLines
    J.AddItemTooltip(f,data);eq(f.countLines,n)
end)
test('release1: a soulbound pickup item never gains an AH value from an unbound context',function()
    T.db();P.Set(T.link,9999)
    patch(C_Item,'GetItemInfo',function(link)return info(P.ID(link),2,40,2,1)end,function()
        local f=tip();local owner=T.obj();owner.GetBagID=function()return 0 end;owner.GetID=function()return 1 end;f.GetOwner=function()return owner end
        patch(C_Container,'GetContainerItemInfo',function()return {stackCount=1,isBound=false}end,function()
            J.AddItemTooltip(f,{stackCount=1});local found=false;for _,row in ipairs(f.rows) do if row[1]==J.L.tooltipAuction then eq(row[2],J.L.tooltipBound);found=true end end;assert(found)
        end)
    end)
end)
test('release1: equipped bindings are indexed once instead of rescanned for every lot',function()
    T.db();local calls=0
    patch(_G,'ItemLocation',{CreateFromEquipmentSlot=function(_,slot)return {slot=slot} end},function()
        patch(C_Item,'IsBound',function()calls=calls+1;return true end,function()
            J.Inventory.Bindings({[16]='item:100',[17]='item:101'});eq(calls,2)
            for i=1,1000 do eq(P.Binding('item:100',{bindType=2}),true) end;eq(calls,2)
        end)
    end)
end)
test('release1: late item-cache events do not rewrite a stopped run',function()
    local s=T.active();local l=J.Model.Acquire(s,'item:9000000',1,{link='item:9000000'},'farm');s.status='stopped'
    J.Inventory.PricesReady();eq(l.vendor,nil);eq(l.price,nil)
end)
