local _, J = ...
J.defaults={history=true,historyLimit=100,historyDays=90,resetSave=true,resumeLogin=false,damage=true,healing=true,
 defensive=true,disenchant=true,observationsEnabled=false,scanner=false,scanMethod="auto",resources=false,gear=false,inventory=false,consumables=false,
 tooltip=true,tooltipDetails=false,tooltipExtended=false,tooltipShift=false,lootShowHistory=false,autoStart=false,autoStop=false,widget=true,
 widgetCombatHide=false,widgetActive=false,minimap=true,widgetAlpha=0.96,widgetFont=12,widgetMinimal=false,widgetBackground=true,
 widgetRaw=true,widgetLoot=true,widgetRepairs=true,widgetNet=true,widgetRate=true,widgetZone=true,widgetGoal=true,widgetDurability=true,widgetMainHand=true,widgetOffHand=true,widgetDurabilityBar=false,durabilityWarning=false,
 durabilityWarnChat=true,durabilityWarnScreen=false,durabilityWarnSound=false,durabilityGreen=50,durabilityOrange=25,durabilityRed=10,widgetHideMain=true,minimapAngle=210,
 tooltipVendor=true,tooltipAH=true,tooltipStack=true,tooltipSource=true,tooltipAge=true,tooltipScan=true,tooltipDE=true,tooltipExpected=true,tooltipNoDuplicate=false,
 scanButton=true,groupSpells=true,advanced=false,notifyChat=false,loginMessage=false,notifyScreen=true,notifySound=false,notifyWidget=true,notifyCombatSound=false,goalWarnings=true,
 goalAction="manual",goalDefault="free",goalTarget=60,goalItemID=0,goalItemLink="",defaultSave=true,scale=1,alpha=0.96,widgetScale=1,locked=false,
 feeBps=0,staleDays=7,priceSource="auto",deExpert=false,deTableEnabled=false,providerOrder={"manual","own","auctionator","tsm","auctioneer"},priceMethod="median",language="auto"}
function J.MergeDefaults(dst,src)
    for k,v in pairs(src) do if dst[k]==nil then dst[k]=J.Copy(v) end end;return dst
end
function J.PrepareSettings(cfg)
    -- Existing priorities are an explicit user choice, including older profiles.
    if type(cfg)=="table" and cfg.priceSource==nil and type(cfg.providerOrder)=="table" then cfg.priceSource="custom" end
    return J.ValidateSettings(J.MergeDefaults(type(cfg)=="table" and cfg or {},J.defaults))
end
function J.ValidDurabilityThresholds(cfg)
    for _,key in ipairs({"durabilityGreen","durabilityOrange","durabilityRed"})do
        local n=cfg[key];if type(n)~="number" or n~=n or n<1 or n>100 or n~=math.floor(n) then return false end
    end
    return cfg.durabilityRed<=cfg.durabilityOrange and cfg.durabilityOrange<cfg.durabilityGreen
end
function J.ValidateSettings(cfg)
    local ranges={scale={.6,1.8},alpha={.2,1},widgetScale={.6,2},historyLimit={1,500},historyDays={1,3650},feeBps={0,10000},staleDays={1,365},widgetAlpha={.2,1},widgetFont={9,20},minimapAngle={0,360},goalTarget={.0001,1000000000},goalItemID={0,10000000}}
    for key,default in pairs(J.defaults) do
        if type(cfg[key])~=type(default) then cfg[key]=J.Copy(default) end
        if ranges[key] then local r=ranges[key];if cfg[key]~=cfg[key] or cfg[key]<r[1] or cfg[key]>r[2] then cfg[key]=default end end
    end
    if not J.ValidDurabilityThresholds(cfg) then for _,key in ipairs({"durabilityGreen","durabilityOrange","durabilityRed"})do cfg[key]=J.defaults[key]end end
    local valid={manual=true,own=true,auctionator=true,tsm=true,auctioneer=true};local order,seen={},{}
    for _,p in ipairs(cfg.providerOrder) do if valid[p] and not seen[p] then order[#order+1]=p;seen[p]=true end end
    cfg.providerOrder=#order>0 and order or J.Copy(J.defaults.providerOrder)
    if cfg.scanMethod~="auto" and cfg.scanMethod~="browse" and cfg.scanMethod~="replicate" then cfg.scanMethod="auto"end
    if not ({auto=true,auctioneer=true,internal=true,manual=true,custom=true})[cfg.priceSource] then cfg.priceSource="auto" end
    if cfg.language~="auto" and cfg.language~="deDE" and cfg.language~="enUS" then cfg.language="auto" end
    if cfg.priceMethod~="median" and cfg.priceMethod~="lowest" and cfg.priceMethod~="robust" then cfg.priceMethod="median" end
    for _,key in ipairs({"x","y","wx","wy"}) do if cfg[key]~=nil and (type(cfg[key])~="number" or cfg[key]~=cfg[key] or math.abs(cfg[key])>100000) then cfg[key]=nil end end
    for _,key in ipairs({"width","height"}) do if cfg[key]~=nil and (type(cfg[key])~="number" or cfg[key]<620 or cfg[key]>1800) then cfg[key]=nil end end
    return cfg
end
function J.InitDB()
    if type(JustOneFarmDB)=="table" and (tonumber(JustOneFarmDB.schema) or 0)>J.schema then
        J.readOnly=true;J.Print(J.L.futureDB);return false
    end
    local db=type(JustOneFarmDB)=="table" and JustOneFarmDB or {}
    local originalSchema=tonumber(db.schema) or 0
    -- Historical run/price payloads stay untouched; canonical aliases are derived at lookup.
    if originalSchema<2 then
        db.migrationLog=db.migrationLog or {};db.migrationLog[#db.migrationLog+1]={from=originalSchema,to=2,at=J.Epoch(),history="preserved"}
        db.schema=2
    end
    db.schema=J.schema
    db.settings=J.PrepareSettings(db.settings)
    for _,k in ipairs({"characters","prices","manual","observations","deTables","profiles","errors"}) do if type(db[k])~="table" then db[k]={} end end
    J.ValidateSettings(db.settings)
    if originalSchema<2 then
        for _,character in pairs(db.characters) do
            if type(character)=="table" and type(character.active)=="table" then character.active.migratedFromAlpha1=true end
        end
    end
    JustOneFarmDB=db;J.db=db;J.errors=db.errors
    local guid=J.String(J.Call("UnitGUID","player"))
    -- Never mix characters when the client withholds identity.
    if not guid or guid=="" then J.readOnly=true;J.Print(J.L.identityMissing);return false end
    J.character=guid
    db.characters[guid]=db.characters[guid] or {history={}}
    J.char=db.characters[guid];J.char.history=J.char.history or {}
    if J.char.settings then J.char.settings=J.PrepareSettings(J.char.settings) end
    J.cfg=J.char.settings or db.settings
    J.SetLocale(J.cfg.language)
    if J.Prices then J.Prices.index={};J.Prices.lastQuote=nil end
    J.tooltipCache={}
    J.Prune();return true
end
function J.Prune()
    local h=J.char.history;local limit=J.Clamp(tonumber(J.cfg.historyLimit) or 100,1,500)
    local cutoff=J.Epoch()-J.Clamp(tonumber(J.cfg.historyDays) or 90,1,3650)*86400
    for i=#h,1,-1 do if h[i].started<cutoff or i>limit then table.remove(h,i) end end
end
function J.Profile(name,action)
    name=J.Text(name):sub(1,40);if name=="" then return false end
    if action=="save" then J.db.profiles[name]=J.Copy(J.cfg);return true end
    if action=="load" and J.db.profiles[name] then
        local new=J.PrepareSettings(J.Copy(J.db.profiles[name]))
        for _,key in ipairs({"damage","healing","defensive","resources","gear","inventory","disenchant"}) do if J.cfg[key]~=new[key] then J.Sessions.Pause();break end end
        if J.char.settings then J.char.settings=new else J.db.settings=new end;J.cfg=new
        J.ApplyModules();return true
    end
    return false
end
function J.PersonalProfile(enabled)
    if enabled then J.char.settings=J.Copy(J.cfg);J.cfg=J.char.settings
    else J.char.settings=nil;J.cfg=J.db.settings end;J.ApplyModules()
end
