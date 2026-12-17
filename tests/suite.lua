local J={};local passed,failed=0,0
local clock,epoch=1000,1796900000
local secrets=setmetatable({},{__mode="k"})
function issecretvalue(v)return secrets[v]==true end
function canaccessvalue(v)return not issecretvalue(v)end
function canaccesstable(v)return not issecretvalue(v)end
function GetTime()return clock end
function GetServerTime()return epoch end
function GetLocale()return "deDE" end
function UnitGUID()return "Player-TEST"end
function UnitName()return "PRIVATE TEST NAME"end
function UnitLevel()return 55 end
function UnitClass()return "Paladin","PALADIN"end
function GetRealZoneText()return "Test Dungeon"end
function GetBuildInfo()return "1.60.1","mock-build","mock-date",16001 end
local combat=false
function InCombatLockdown()return combat end
local money=10000
function GetMoney()return money end
local itemCount={};local itemLinks={}
C_Container={GetContainerNumSlots=function(bag)return bag==0 and 5 or 0 end,GetContainerItemInfo=function(bag,slot)
 local link=itemLinks[slot];if link then return {hyperlink=link,stackCount=itemCount[slot]} end
end}
function GetInventoryItemLink()return nil end
C_Item={GetItemInfo=function(link)return "Item "..link,link,2,40,35,"Armor","Plate",1,"INVTYPE_CHEST",123,100 end}
function GetRepairAllCost()return 1000,true end
function GetInventoryItemDurability()return 50,100 end
local timers={}
C_Timer={After=function(delay,fn)timers[#timers+1]={delay=delay,fn=fn}end}
local function flush()local q=timers;timers={};for _,t in ipairs(q)do t.fn()end end
C_Spell={GetSpellName=function(id)return "Spell "..id end}
Enum={DamageMeterType={DamageDone=0,HealingDone=2,DamageTaken=7,Absorbs=4},TooltipDataType={Item=0}}
TooltipDataProcessor={AddTooltipPostCall=function(_,fn)_G.tooltipCallback=fn end}
LOOT_ITEM_SELF="You receive loot: %s."
LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
LOOT_ITEM_CREATED_SELF="You create: %s."
LOOT_ITEM_PUSHED_SELF="You receive item: %s."
YOU_LOOT_MONEY="You loot %s."
LOOT_MONEY_SPLIT="Your share of the loot is %s."
LOOT_MONEY_SPLIT_GUILD="Your share of the loot is %s. (%s deposited to guild bank)"
GOLD_AMOUNT="%d Gold";SILVER_AMOUNT="%d Silver";COPPER_AMOUNT="%d Copper"
UIParent={GetCenter=function()return 960,540 end};Minimap={};ChatFontNormal={};SlashCmdList={}
DEFAULT_CHAT_FRAME={AddMessage=function()end}
local methods={}
function methods:SetScript(event,fn)self.scripts=self.scripts or {};self.scripts[event]=fn end
function methods:RegisterEvent(event)self.registered=self.registered or {};self.registered[event]=true end
function methods:UnregisterEvent(event)if self.registered then self.registered[event]=nil end end
function methods:SetText(text)self.text=text end
function methods:GetText()return self.text or ""end
function methods:SetSize(w,h)self.w,self.h=w,h end
function methods:SetWidth(w)self.w=w end
function methods:SetHeight(h)self.h=h end
function methods:GetWidth()return self.w or 720 end
function methods:GetHeight()return self.h or 460 end
function methods:GetStringHeight()return math.max(16,math.ceil(#(self.text or "")/70)*16)end
function methods:Show()self.shown=true end
function methods:Hide()self.shown=false end
function methods:SetShown(v)self.shown=v end
function methods:IsShown()return self.shown~=false end
function methods:SetChecked(v)self.checked=v end
function methods:GetChecked()return self.checked end
function methods:GetCenter()return 960,540 end
function methods:SetEnabled(enabled)self.enabled=enabled end
function methods:SetPoint(...)self.point={...}end
function methods:HasFocus()return self.focused==true end
function methods:SetFocus()self.focused=true end
function methods:ClearFocus()self.focused=false end
local function obj()
 return setmetatable({shown=true},{__index=function(t,k)if methods[k]then return methods[k]end;if k:match("^[A-Z]")then return function()end end end})
end
function CreateFrame()return obj()end
function methods:CreateFontString()return obj()end
function methods:CreateTexture()return obj()end
GameTooltip=obj()
local files={}
C_AddOns={GetAddOnMetadata=function(_,field)
    for line in io.lines('JustOneFarm/JustOneFarm.toc') do local key,value=line:match('^## ([%w%-]+):%s*(.+)$');if key==field then return value end end
end}
for line in io.lines("JustOneFarm/JustOneFarm.toc")do if line:match("%.lua$")then files[#files+1]=line:gsub("\\","/")end end
for _,path in ipairs(files)do local f,err=loadfile("JustOneFarm/"..path);assert(f,err);f("JustOneFarm",J)end
local M=J.Model
local function eq(a,b)assert(a==b,tostring(a).." != "..tostring(b))end
local function test(name,fn)
 local ok,err=pcall(fn)
 if ok then passed=passed+1;print("PASS "..name)else failed=failed+1;print("FAIL "..name..": "..tostring(err))end
end
local function db()
 JustOneFarmDB=nil;J.readOnly=nil;assert(J.InitDB());J.Inventory.context={};J.DE.pending=nil
 J.Inventory.deUntil=nil;J.Inventory.lootOpen=nil;J.Inventory.awaitDEWindow=nil;J.Combat.Baseline();money=10000;timers={};combat=false
 J.Prices.scan=nil;J.Prices.last=nil;J.Prices.ahOpen=false;J.Repairs.candidate=nil;J.Repairs.merchant=false;itemLinks={};itemCount={}
end
local function run()return M.New("x",epoch,{zone="Test",name="PRIVATE TEST NAME",client="mock"})end
local function lot(s,key,n,p,v) return M.Acquire(s,key,n,{link=key,name=key,vendor=v,price=p and {copper=p,source="manual",at=epoch}},"farm")end
local function active()db();assert(J.Sessions.Start());return J.Sessions.Active()end
local link="|Hitem:100:0:0:0:0:0:0:0:55|h[Test item]|h"
local key=J.Prices.Key(link)
local secret={};secrets[secret]=true

test("all TOC files compile",function()eq(#files,21)end)
test("English/German key parity",function()for k in pairs(J.locales.enUS)do assert(J.locales.deDE[k],k)end;for k in pairs(J.locales.deDE)do assert(J.locales.enUS[k],k)end end)
test("money zero",function()eq(J.Money(0),"0g 00s 00k")end)
test("money silver copper",function()eq(J.Money(12345),"1g 23s 45k")end)
test("money negative",function()eq(J.Money(-1),"-0g 00s 01k")end)
test("missing money",function()eq(J.Money(nil),J.L.unknown)end)
test("duration hours",function()eq(J.Duration(3661),"01:01:01")end)
test("copper rounds",function()eq(J.Copper(1.6),2)end)
test("invalid copper NaN",function()eq(J.Copper(0/0),nil)end)
test("reject secret number",function()eq(J.Number(secret),nil)end)
test("reject secret table",function()eq(J.Readable(secret),false)end)
test("secret field excluded",function()eq(J.Field({x=secret},"x"),nil)end)
test("missing secret guard fails closed",function()local f=issecretvalue;issecretvalue=nil;eq(J.Public(4),false);issecretvalue=f end)
test("missing API returns nil",function()eq(J.Call("Missing.Function"),nil)end)
test("API error counter only",function()TestAPI=function()error("PRIVATE")end;eq(J.Call("TestAPI"),nil);assert(J.errors["API:TestAPI"])end)
test("return holes preserved",function()TestAPI=function()return nil,9,nil,7 end;local a,b,c,d=J.Call("TestAPI");eq(a,nil);eq(b,9);eq(c,nil);eq(d,7)end)
test("item key accepts named-color hyperlink",function()eq(J.Prices.Key("|cnIQ2:"..link.."|r"),key)end)
test("item variants are separate",function()assert(J.Prices.Key("item:100:1")~=J.Prices.Key("item:100:2"))end)
test("bad item key",function()eq(J.Prices.Key("garbage"),nil)end)
test("sale conservation",function()local s=run();lot(s,"item:1",2,300,100);M.Ledger(s,"raw",1000);eq(M.Summary(s).net,1600);assert(M.Sell(s,"item:1",1,250));eq(M.Summary(s).net,1550);eq(s.lots['item:1'].held,1)end)
test("sale cannot exceed farm stock",function()local s=run();lot(s,"item:1",1,300,100);assert(not M.Sell(s,"item:1",2,900));eq(M.Summary(s).net,300)end)
test("outflow quarantines",function()local s=run();lot(s,"item:1",2,300,100);M.Outflow(s,"item:1",1);eq(M.Summary(s).net,300);eq(M.Summary(s).quarantine,1)end)
test("sale resolves quarantine once",function()local s=run();lot(s,"item:1",1,300,100);M.Outflow(s,"item:1",1);assert(M.Sell(s,"item:1",1,100));eq(M.Summary(s).net,100);assert(not M.Sell(s,"item:1",1,100))end)
test("return resolves transfer",function()local s=run();lot(s,"item:1",2,300,100);M.Outflow(s,"item:1",1);assert(M.Return(s,"item:1",1));eq(M.Summary(s).net,600);assert(not M.Return(s,"item:1",1))end)
test("disenchant replaces original",function()local s=run();lot(s,"item:1",1,1000,100);assert(M.Convert(s,"item:1",1,{{key="item:2",count=2,info={price={copper=300}}}},false));eq(M.Summary(s).net,600)end)
test("old item DE excluded",function()local s=run();assert(M.Convert(s,"item:old",1,{{key="item:2",count=2,info={price={copper=300}}}},true));eq(M.Summary(s).net,0);eq(M.Summary(s).external,2)end)
test("repair replaces estimate",function()local s=run();s.repairs.estimated=400;M.Repair(s,300,false);eq(M.Summary(s).repairs,300)end)
test("guild repair no personal charge",function()local s=run();M.Repair(s,400,true);eq(M.Summary(s).net,0);eq(s.repairs.guild,400)end)
test("net subtracts all expenses",function()local s=run();M.Ledger(s,"raw",10000);M.Repair(s,200);s.consumables=100;s.costs=50;eq(M.Summary(s).net,9650)end)
test("AH cut integer copper",function()local s=run();s.feeBps=500;lot(s,"item:1",3,101,0);eq(M.Summary(s).fees,15);eq(M.Summary(s).net,288)end)
test("vendor preferred when higher",function()local s=run();lot(s,"item:1",1,50,100);eq(M.Summary(s).vendor,100);eq(M.Summary(s).ah,0)end)
test("missing price not zero knowledge",function()local s=run();lot(s,"item:1",2,nil,nil);eq(M.Summary(s).missing,2)end)
test("zero vendor known",function()local s=run();lot(s,"item:1",2,nil,0);eq(M.Summary(s).missing,0)end)
test("stale prices counted",function()local s=run();local l=lot(s,"item:1",2,100,0);l.price.stale=true;eq(M.Summary(s).stale,2)end)
test("zero duration no fake rate",function()eq(M.Summary(run()).perHour,nil)end)
test("rate calculation",function()local s=run();s.elapsed=1800;M.Ledger(s,"raw",10000);eq(M.Summary(s).perHour,20000)end)
test("realized excludes unsold stock",function()local s=run();lot(s,"item:1",1,1000,100);eq(M.Summary(s).realized,0)end)
test("bounded ledger keeps totals",function()local s=run();for i=1,2010 do M.Ledger(s,"raw",1)end;eq(#s.ledger,2000);eq(M.Summary(s).raw,2010)end)
test("segment repeated event idempotent",function()local s=run();M.Segment(s,"one","damage",{[1]=100},2);M.Segment(s,"one","damage",{[1]=100},2);eq(s.damage[1],100)end)
test("segment revised not appended",function()local s=run();M.Segment(s,"one","damage",{[1]=100},2);M.Segment(s,"one","damage",{[1]=120},2);eq(s.damage[1],120)end)
test("segment aggregation and removal",function()local s=run();M.Segment(s,"one","damage",{[1]=100,[2]=20},2);M.Segment(s,"two","damage",{[1]=30},3);M.Segment(s,"one","damage",{[1]=90},2);eq(s.damage[1],120);eq(s.damage[2],nil)end)
test("new DB schema",function()db();eq(J.db.schema,2)end)
test("legacy DB preserved",function()JustOneFarmDB={settings={alpha=.8},characters={}};assert(J.InitDB());eq(J.cfg.alpha,.8);eq(J.cfg.history,true)end)
test("future schema unchanged",function()JustOneFarmDB={schema=9,marker=4};assert(not J.InitDB());eq(JustOneFarmDB.marker,4);eq(JustOneFarmDB.schema,9);db()end)
test("identity missing disables record",function()local f=UnitGUID;UnitGUID=function()return nil end;JustOneFarmDB=nil;assert(not J.InitDB());UnitGUID=f;db()end)
test("manual price uses exact key",function()db();J.cfg.market="EU-Test";assert(J.Prices.Set(link,450));eq(J.Prices.Quote(link).copper,450);eq(J.Prices.Quote("item:100:9"),nil)end)
test("market isolation",function()db();J.cfg.market="A";J.Prices.Set(link,450);J.cfg.market="B";eq(J.Prices.Quote(link),nil)end)
test("price timestamp stale",function()db();J.Prices.Set(link,450);J.db.manual[J.Prices.Market()][key].at=epoch-8*86400;assert(J.Prices.Quote(link).stale)end)
test("provider errors fall back",function()db();J.cfg.providerOrder={"auctionator","manual"};Auctionator={API={v1={GetAuctionPriceByItemLink=function()error("test")end}}};J.Prices.Set(link,400);eq(J.Prices.Quote(link).copper,400);Auctionator=nil end)
test("provider source retained",function()db();J.cfg.providerOrder={"auctionator"};Auctionator={API={v1={GetAuctionPriceByItemLink=function()return 123 end,GetAuctionAgeByItemLink=function()return 2 end}}};eq(J.Prices.Quote(link).source,"auctionator");eq(J.Prices.Quote(link).exact,false);Auctionator=nil end)
test("robust statistics even median",function()local r=J.Prices.Stats({{unit=1,count=1},{unit=3,count=2}});eq(r.median,2);eq(r.quantity,3)end)
test("trimmed reference resists outlier",function()local rows={};for i=1,9 do rows[i]={unit=100,count=1}end;rows[10]={unit=100000,count=1};eq(J.Prices.Stats(rows).robust,100)end)
test("localized format pattern",function()assert(("You receive loot: "..link.."."):match(J.FormatPattern(LOOT_ITEM_SELF)))end)
test("localized positional format",function()eq(("Count: 2"):match(J.FormatPattern("Count: %1$d")),"2")end)
test("money parsing components",function()eq(J.Inventory.MoneyText("2 Gold, 3 Silver, 4 Copper"),20304)end)
test("self loot only",function()local s=active();J.Inventory.lootOpen=true;J.Inventory.LootMessage("Someone receives loot: "..link..".");eq(next(s.lots),nil)end)
test("self loot quantity",function()local s=active();J.Inventory.lootOpen=true;J.Inventory.LootMessage("You receive loot: "..link.."x3.");eq(s.lots[key].held,3)end)
test("bank movement never new loot",function()local s=active();J.Inventory.lootOpen=true;J.Inventory.Context("bank",true);J.Inventory.LootMessage("You receive loot: "..link..".");eq(s.lots[key].held,0);eq(s.lots[key].external,1)end)
test("crafted item excluded",function()local s=active();J.Inventory.LootMessage("You create: "..link..".");eq(s.lots[key].external,1)end)
test("raw independent wallet difference",function()local s=active();J.Inventory.Raw("You loot 2 Gold, 3 Silver.");money=999999;J.Inventory.Wallet();eq(M.Summary(s).raw,20300);eq(M.Summary(s).net,20300)end)
test("quest money never raw",function()local s=active();J.Inventory.Raw("Quest reward: 9 Gold.");eq(M.Summary(s).raw,0)end)
test("pause excludes elapsed time",function()local s=active();clock=clock+10;J.Sessions.Pause();clock=clock+100;J.Sessions.Tick();eq(s.elapsed,10)end)
test("resume excludes pause",function()local s=active();clock=clock+10;J.Sessions.Pause();clock=clock+100;J.Sessions.Resume();clock=clock+20;J.Sessions.Tick();eq(s.elapsed,30)end)
test("reset autosaves prior",function()local s=active();M.Ledger(s,"raw",200);J.Sessions.Reset(false);eq(#J.char.history,1);eq(M.Summary(J.char.history[1]).raw,200);eq(M.Summary(J.Sessions.Active()).raw,0)end)
test("discard reset explicit",function()active();J.Sessions.Reset(true);eq(#J.char.history,0)end)
test("reset protection",function()local s=active();J.cfg.resetSave=false;assert(not J.Sessions.Reset(false));eq(J.Sessions.Active(),s)end)
test("save upserts",function()active();J.Sessions.Save();J.Sessions.Save();eq(#J.char.history,1)end)
test("historical price immutable",function()local s=active();lot(s,"item:1",1,100,1);J.Sessions.Save();s.lots['item:1'].price.copper=999;eq(J.char.history[1].lots['item:1'].price.copper,100)end)
test("logout preserves elapsed as paused",function()local s=active();clock=clock+10;J.Sessions.Logout();eq(s.status,"paused");eq(s.elapsed,10)end)
test("login pause no offline time",function()local s=active();J.cfg.resumeLogin=true;clock=clock+10;J.Sessions.Logout();clock=clock+9999;J.Sessions.Login();eq(s.elapsed,10);eq(s.status,"paused")end)
test("history bounded count",function()db();J.cfg.historyLimit=2;for i=1,3 do J.char.history[i]=M.New(tostring(i),epoch,{})end;J.Prune();eq(#J.char.history,2)end)
test("history bounded age",function()db();J.char.history={M.New("old",epoch-100*86400,{})};J.Prune();eq(#J.char.history,0)end)
test("profile deep copy",function()db();J.Profile("test","save");J.cfg.scale=1.5;J.Profile("test","load");eq(J.cfg.scale,1)end)
test("settings export import",function()db();J.cfg.alpha=.8;local text=J.Export.Settings();J.cfg.alpha=.4;assert(J.Export.Import(text));eq(J.cfg.alpha,.8)end)
test("settings invalid atomic",function()db();local a=J.cfg.alpha;assert(not J.Export.Import("JOF1;alpha=0.8;scale=9999"));eq(J.cfg.alpha,a)end)
test("settings cannot execute code",function()db();assert(not J.Export.Import("JOF1;alpha=(function()end)()"))end)
test("export anonymity",function()local s=run();s.notes="PRIVATE NOTES";local text=J.Export.Report(s,"json",true);assert(not text:find("PRIVATE",1,true))end)
test("markdown status and caveats",function()local text=J.Export.Report(run(),"markdown");assert(not text:find(J.L.test,1,true));assert(text:find(J.L.netWarning,1,true))end)
test("CSV formula guard",function()local s=run();lot(s,"=1+1",1,100,0);assert(J.Export.Report(s,"csv"):find("'=1+1",1,true))end)
test("diagnostic omits character name",function()active();local text=J.Diagnostics();assert(not text:find("PRIVATE",1,true));assert(text:find("NOT_PERFORMED",1,true))end)
test("disabled optional modules unregister",function()db();J.cfg.resources=true;J.Resources.Enable();assert(J.events.UNIT_POWER_UPDATE.resources);J.cfg.resources=false;J.Resources.Enable();eq(J.events.UNIT_POWER_UPDATE.resources,nil)end)
test("resource secret skipped",function()local s=active();J.cfg.resources=true;J.Resources.Enable();UnitPowerType=function()return 0 end;UnitPower=function()return secret end;J.Emit("UNIT_POWER_UPDATE","player");eq(s.resources,nil)end)
test("DE expected value joint outcomes",function()db();J.cfg.market="test";J.Prices.Set("item:2",100);J.Prices.Set("item:3",300);J.db.observations['item:1']={n=2,build='mock-build',outcomes={{['item:2']=2,['item:3']=1},{['item:2']=4}},client="mock"};local a=J.DE.Analysis("item:1");eq(a.value,450);eq(a.materials['item:2'].chance,1);eq(a.materials['item:3'].chance,.5)end)
test("DE missing material price unknown",function()db();J.db.observations['item:1']={n=1,build='mock-build',outcomes={{['item:2']=1}}};eq(J.DE.Analysis('item:1').complete,false)end)
test("DE sample Wilson interval",function()db();J.db.observations['item:1']={n=1,build='mock-build',outcomes={{['item:2']=1}}};local a=J.DE.Analysis('item:1');assert(a.materials['item:2'].low<.3)end)
test("UI all visible tabs smoke",function()active();J.UI.Init();J.cfg.resources=true;J.cfg.inventory=true;for _,tab in ipairs({'overview','loot','damage','healing','defensive','disenchant','history','compare','prices','settings','diagnostics','resources','inventory','about'})do J.UI.Show(tab)end end)
test("UI frame pools bounded",function()J.UI.Show('overview');local n=#J.UI.pool.row;for i=1,10 do J.UI.Refresh()end;eq(#J.UI.pool.row,n)end)
test("slash sale integer accounting",function()local s=active();lot(s,key,1,500,100);J.Command('sale '..link..' 1 200');eq(M.Summary(s).sales,200);eq(s.lots[key].held,0)end)
test("slash price invalid rejects",function()db();J.Command('price '..link..' -5');eq(J.Prices.Quote(link),nil)end)
test("DE arm requires source in bags",function()active();itemLinks={};itemCount={};assert(not J.DE.Arm(link))end)
test("DE armed source conversion",function()local s=active();itemLinks={[1]=link};itemCount={[1]=1};lot(s,key,1,1000,100);assert(J.DE.Arm(link));J.DE.pending.cast=true;J.DE.Material('item:2','item:2',2);itemLinks={};itemCount={};assert(J.DE.Finish());eq(s.lots[key].converted,1);eq(s.lots['item:2'].held,2)end)
test("DE old source material exclusion",function()active();itemLinks={[1]=link};itemCount={[1]=1};assert(J.DE.Arm(link));J.DE.pending.cast=true;J.DE.Material('item:2','item:2',2);itemLinks={};itemCount={};assert(J.DE.Finish());eq(J.Sessions.Active().lots['item:2'].held,0)end)
test("DE no successful cast rejected",function()active();itemLinks={[1]=link};itemCount={[1]=1};assert(J.DE.Arm(link));J.DE.Material('item:2','item:2',2);itemLinks={};assert(not J.DE.Finish());J.DE.Cancel()end)
test("run reset blocked by pending DE",function()active();itemLinks={[1]=link};itemCount={[1]=1};assert(J.DE.Arm(link));assert(not J.Sessions.Reset(false));J.DE.Cancel();itemLinks={};itemCount={}end)
local sessions={}
C_DamageMeter={GetAvailableCombatSessions=function()local a={};for id in pairs(sessions)do a[#a+1]={sessionID=id}end;return a end,
 GetCombatSessionFromID=function(id,kind)return {durationSeconds=5,combatSources={{isLocalPlayer=true,sourceGUID="Player-TEST",totalAmount=sessions[id]}}}end,
 GetCombatSessionSourceFromID=function(id,kind)return {combatSpells={{spellID=1,totalAmount=sessions[id]}}}end}
test("native old fights excluded",function()sessions={[1]=500};local s=active();J.Combat.Begin();sessions[2]=100;J.Combat.End();eq(s.damage[1],100)end)
test("native updates replace",function()sessions={};local s=active();J.Combat.Begin();sessions[3]=100;J.Combat.End();sessions[3]=120;J.Combat.Capture();eq(s.damage[1],120)end)
test("combat reads not attempted while locked",function()sessions={};active();combat=true;J.Combat.eligible={[4]=true};J.Combat.Capture();eq(J.Sessions.Active().coverage.damage,nil);combat=false end)
test("fight spanning pause excluded",function()sessions={};local s=active();J.Combat.Begin();J.Sessions.Pause();J.Sessions.Resume();sessions[5]=500;J.Combat.End();eq(s.coverage.damage,nil)end)
test("native secret amount rejected",function()sessions={};local s=active();local f=C_DamageMeter.GetCombatSessionSourceFromID;C_DamageMeter.GetCombatSessionSourceFromID=function()return {combatSpells={{spellID=1,totalAmount=secret}}}end;J.Combat.Begin();sessions[6]=100;J.Combat.End();eq(s.coverage.damage,nil);C_DamageMeter.GetCombatSessionSourceFromID=f end)
test("native missing source is not zero",function()local f=C_DamageMeter.GetCombatSessionFromID;C_DamageMeter.GetCombatSessionFromID=function()return {combatSources={}}end;eq(J.Combat.Read(1,0),nil);C_DamageMeter.GetCombatSessionFromID=f end)
C_AuctionHouse={ReplicateItems=function()end,IsThrottledMessageSystemReady=function()return true end,GetNumReplicateItems=function()return 2 end,
 GetReplicateItemInfo=function(index)return "item",1,index==0 and 2 or 1,2,true,1,"",0,0,index==0 and 200 or 300,0,nil,nil,nil,nil,0,100,true end,
 GetReplicateItemLink=function()return link end}
test("AH scan explicit opt-in",function()db();J.Prices.ahOpen=true;assert(not J.Prices.Scan())end)
test("AH requires configured market",function()db();J.cfg.scanner=true;J.Prices.ahOpen=true;assert(not J.Prices.Scan())end)
test("AH stack prices per unit",function()db();J.cfg.scanner=true;J.cfg.market="test";J.Prices.ahOpen=true;assert(J.Prices.Scan());J.Prices.ReadScan();eq(J.db.prices.test[key].lowest,100);eq(J.db.prices.test[key].median,200)end)
test("AH cancelled snapshot retained",function()db();J.cfg.scanner=true;J.cfg.market="test";J.Prices.ahOpen=true;J.db.prices.test={old=true};assert(J.Prices.Scan());J.Prices.Cancel();J.Prices.ReadScan();eq(J.db.prices.test.old,true)end)
test("AH throttle stops request",function()db();J.cfg.scanner=true;J.cfg.market="test";J.Prices.ahOpen=true;local f=C_AuctionHouse.IsThrottledMessageSystemReady;C_AuctionHouse.IsThrottledMessageSystemReady=function()return false end;assert(not J.Prices.Scan());C_AuctionHouse.IsThrottledMessageSystemReady=f end)
test("AH cooldown across reload",function()db();J.cfg.scanner=true;J.cfg.market="test";J.Prices.ahOpen=true;assert(J.Prices.Scan());J.Prices.Cancel();assert(not J.Prices.Scan())end)
test("UI DE and history populated smoke",function()local s=active();lot(s,key,2,400,100);J.Sessions.Save();J.UI.Init();J.UI.Show('loot');J.UI.Show('history');J.UI.selected[s.id]=true;J.Sessions.Reset(false);J.Sessions.Save();J.UI.selected[J.Sessions.Active().id]=true;J.UI.Show('compare')end)

test("farm consumable has no double expense",function()local s=run();lot(s,'item:1',1,500,100);assert(M.Consume(s,'item:1',1));local b=M.Summary(s);eq(b.gross,500);eq(b.consumables,500);eq(b.net,0);eq(b.realized,0)end)
test("quarantined consumed farm item",function()local s=run();lot(s,'item:1',1,500,100);M.Outflow(s,'item:1',1);assert(M.Consume(s,'item:1',1));eq(M.Summary(s).net,0)end)
test("Auctioneer documented stats adapter",function()db();J.cfg.providerOrder={'auctioneer'};local info=C_Item.GetItemInfo;C_Item.GetItemInfo=function(l)return 'Material',l,2,40,1,'Trade Goods','',20,'',1,100 end;Auctioneer={Statistics=function(self,item)eq(item,100);return {{name='OverTime',Best=function()return 123,'Median'end}}end};local q=J.Prices.Quote(link);eq(q.copper,123);eq(q.metric,'OverTime:Median');C_Item.GetItemInfo=info;Auctioneer=nil end)
test("inventory bag reorder no outflow",function()local s=active();itemLinks={[1]=link};itemCount={[1]=2};J.Inventory.Baseline();lot(s,key,2,100,10);itemLinks={[2]=link};itemCount={[2]=2};J.Inventory.Reconcile();eq(s.lots[key].held,2);itemLinks={};itemCount={}end)
test("inventory negative quarantines",function()local s=active();itemLinks={[1]=link};itemCount={[1]=2};J.Inventory.Baseline();lot(s,key,2,100,10);itemCount[1]=1;J.Inventory.Reconcile();eq(s.lots[key].quarantine,1);itemLinks={};itemCount={}end)
test("equipping preserves held loot",function()local s=active();itemLinks={[1]=link};itemCount={[1]=1};J.Inventory.Baseline();lot(s,key,1,100,10);local f=GetInventoryItemLink;GetInventoryItemLink=function(_,slot)if slot==1 then return link end end;itemLinks={};itemCount={};J.Inventory.Reconcile();eq(s.lots[key].held,1);GetInventoryItemLink=f end)
test("secret inventory snapshot rejected",function()local f=C_Container.GetContainerItemInfo;C_Container.GetContainerItemInfo=function()return secret end;eq(J.Inventory.Snapshot(),nil);C_Container.GetContainerItemInfo=f end)
test("raw guild contribution excluded",function()local s=active();J.Inventory.Raw('Your share of the loot is 3 Gold. (2 Gold deposited to guild bank)');eq(M.Summary(s).raw,30000)end)
test("crafted during loot still excluded",function()local s=active();J.Inventory.lootOpen=true;J.Inventory.LootMessage('You create: '..link..'.');eq(s.lots[key].held,0)end)
test("native mismatch not silently accepted",function()local f=C_DamageMeter.GetCombatSessionSourceFromID;C_DamageMeter.GetCombatSessionSourceFromID=function()return {combatSpells={{spellID=1,totalAmount=5}}}end;sessions={[1]=100};eq(J.Combat.Read(1,0),nil);C_DamageMeter.GetCombatSessionSourceFromID=f end)
test("post reload segment key unique",function()local s=run();M.Segment(s,'1:1','damage',{[1]=20},1);M.Segment(s,'2:1','damage',{[1]=30},1);eq(s.damage[1],50)end)
test("random transaction conservation 300 sequences",function()
 math.randomseed(20261210)
 for i=1,300 do
  local s=run();local n=math.random(1,30);local price=math.random(1,50000);lot(s,'item:1',n,price,0)
  local raw=math.random(0,10000);M.Ledger(s,'raw',raw)
  local sold=math.random(0,n);local revenue=sold*math.random(1,50000);if sold>0 then assert(M.Sell(s,'item:1',sold,revenue))end
  local used=math.random(0,n-sold);if used>0 then assert(M.Consume(s,'item:1',used))end
  local repair=math.random(0,500);M.Repair(s,repair)
  eq(M.Summary(s).net,raw+revenue+(n-sold-used)*price-repair)
 end
end)

test("corrupt scalar settings repaired",function()JustOneFarmDB={settings={alpha='oops',scale=9999,language='xx'},schema=0};assert(J.InitDB());eq(J.cfg.alpha,.96);eq(J.cfg.scale,1);eq(J.cfg.language,'auto')end)
test("DE observations opt in only",function()local s=active();itemLinks={[1]=link};itemCount={[1]=1};assert(J.DE.Arm(link));J.DE.pending.cast=true;J.DE.Material('item:2','item:2',1);itemLinks={};itemCount={};assert(J.DE.Finish());eq(next(J.db.observations),nil)end)
test("DE different builds not pooled",function()
 local s=active();J.cfg.observationsEnabled=true
 local function capture(build)
  s.meta.build=build;itemLinks={[1]=link};itemCount={[1]=1};assert(J.DE.Arm(link));J.DE.pending.cast=true;J.DE.Material('item:2','item:2',1);itemLinks={};itemCount={};assert(J.DE.Finish())
 end
 capture('old-build');capture('mock-build');eq(J.db.observations[key].n,1);eq(J.db.observations[key].versions['old-build'].n,1);eq(J.DE.Analysis(key).n,1)
end)
test("item cap flagged",function()local s=run();for i=1,1000 do lot(s,'item:'..i,1,1,0)end;eq(lot(s,'item:9999',1,1,0),nil);assert(s.flags.itemLimit)end)
test("segment cap flagged",function()local s=run();for i=1,500 do M.Segment(s,tostring(i),'damage',{[1]=1},1)end;M.Segment(s,'501','damage',{[1]=1},1);eq(s.damage[1],500);assert(s.flags.segmentLimit)end)
test("disabling scanner cancels pending scan",function()db();J.cfg.scanner=true;J.cfg.market='test';J.Prices.ahOpen=true;assert(J.Prices.Scan());J.cfg.scanner=false;J.Prices.Enable();eq(J.Prices.scan,nil)end)
test("start stop durability evidence",function()local s=active();assert(s.durabilityStart[1]);J.Sessions.Stop();assert(s.durabilityEnd[1])end)
test("login initialization smoke",function()JustOneFarmDB=nil;J.Emit('PLAYER_LOGIN');assert(J.UI.main);assert(J.cfg);eq(J.db.schema,2)end)
assert(loadfile("tests/alpha2_cases.lua"))({J=J,test=test,eq=eq,db=db,active=active,run=run,lot=lot,link=link,key=key,flush=flush,secret=secret,makeSecret=function(value)secrets[value]=true;return value end,
 advance=function(seconds)clock=clock+seconds end,setCombat=function(value)combat=value;J.Sessions.inCombat=value end,
 setMoney=function(value)money=value end,setBag=function(links,counts)itemLinks=links or {};itemCount=counts or {}end,
 setNative=function(values)sessions=values end,obj=obj})
print(string.format("RESULT %d passed; %d failed; Lua %s; MOCKS ONLY",passed,failed,_VERSION))
if failed>0 then error("TEST_FAILURE")end
