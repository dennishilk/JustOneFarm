local _, J = ...
local U={tab="overview",pool={},selected={},sort="value",descending=true};J.UI=U
local function color(frame,r,g,b,a) frame:SetBackdropColor(r,g,b,a or 1) end
local function panel(frame)
    if frame.SetBackdrop then frame:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1});color(frame,.055,.061,.071,.98);frame:SetBackdropBorderColor(.26,.22,.15,1) end
end
local function font(parent,size)
    local t=parent:CreateFontString(nil,"OVERLAY","GameFontNormal");t:SetFont("Fonts\\FRIZQT__.TTF",size or 12,"");t:SetTextColor(.86,.85,.80);t:SetJustifyH("LEFT");t:SetWordWrap(true);return t
end
local function button(parent,label,width,fn)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate");b:SetSize(width or 110,27);panel(b)
    b.label=font(b,11);b.label:SetPoint("CENTER");b.label:SetText(label)
    b.enabled=true;b.tooltip=label
    b:SetScript("OnClick",function(self,...)if self.enabled~=false and fn then fn(self,...)end end);b:SetScript("OnEnter",function(self)color(self,.19,.16,.10,1);if self.tooltip and GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetText(self.tooltip);GameTooltip:Show()end end);b:SetScript("OnLeave",function(self)color(self,.055,.061,.071,.98);if GameTooltip then GameTooltip:Hide()end end)
    return b
end
U.Style,U.Font,U.Button=panel,font,button
local function edit(parent,width)
    local e=CreateFrame("EditBox",nil,parent,"InputBoxTemplate");e:SetSize(width,25);e:SetAutoFocus(false);e:SetMaxLetters(2048);e:SetScript("OnEscapePressed",function(self)self:ClearFocus()end);return e
end
function U.TextWindow(text,title)
    if not U.copy then
        local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate");f:SetSize(720,520);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");panel(f);f:EnableMouse(true);f:SetMovable(true);f:RegisterForDrag("LeftButton");f:SetScript("OnDragStart",f.StartMoving);f:SetScript("OnDragStop",f.StopMovingOrSizing)
        f.title=font(f,14);f.title:SetPoint("TOPLEFT",20,-18)
        local sc=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate");sc:SetPoint("TOPLEFT",20,-52);sc:SetPoint("BOTTOMRIGHT",-40,55)
        local e=CreateFrame("EditBox",nil,sc);e:SetMultiLine(true);e:SetFontObject(ChatFontNormal);e:SetAutoFocus(false);e:SetWidth(650);e:SetMaxLetters(0);e:SetScript("OnEscapePressed",function()f:Hide()end);sc:SetScrollChild(e);f.edit=e
        f.close=button(f,J.L.close,110,function()f:Hide()end);f.close:SetPoint("BOTTOMRIGHT",-20,15)
        U.copy=f
    end
    U.copy.close.label:SetText(J.L.close);U.copy.title:SetText(title or J.L.exportTitle);U.copy.edit:SetText(text or "");U.copy.edit:HighlightText();U.copy:Show();U.copy.edit:SetFocus()
end
function U.Begin()
    U.used={};U.y=-8;U.width=math.max(380,U.scroll:GetWidth()-20)
    for _,pool in pairs(U.pool) do for _,f in ipairs(pool) do f:Hide() end end
    if U.aboutCard then U.aboutCard:Hide() end
end
function U.Get(kind)
    U.pool[kind]=U.pool[kind] or {};U.used[kind]=(U.used[kind] or 0)+1
    local index=U.used[kind];local f=U.pool[kind][index]
    if not f then
        if kind=="label" then f=font(U.content,12)
        elseif kind=="row" then
            f=CreateFrame("Button",nil,U.content,"BackdropTemplate");panel(f)
            f.icon=f:CreateTexture(nil,"ARTWORK");f.icon:SetSize(22,22);f.icon:SetPoint("LEFT",6,0)
            f.name=font(f,12);f.name:SetPoint("LEFT",34,0);f.name:SetWidth(300)
            f.value=font(f,12);f.value:SetPoint("RIGHT",-10,0);f.value:SetJustifyH("RIGHT");f.value:SetWordWrap(false)
            f.bar=f:CreateTexture(nil,"BACKGROUND");f.bar:SetColorTexture(.38,.28,.10,.45);f.bar:SetPoint("TOPLEFT",1,-1);f.bar:SetPoint("BOTTOMLEFT",1,1)
            f:SetScript("OnEnter",function(self)
                if self.link and GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetHyperlink(self.link);if self.tip then GameTooltip:AddLine(self.tip,.7,.7,.7,true) end;GameTooltip:Show()
                elseif self.tip and GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetText(self.tip);GameTooltip:Show() end
            end)
            f:SetScript("OnLeave",function()if GameTooltip then GameTooltip:Hide() end end)
            f.select=CreateFrame("CheckButton",nil,f,"UICheckButtonTemplate");f.select:SetSize(25,25);f.select:SetPoint("LEFT",2,0)
            f.select:SetScript("OnClick",function(self)if self.action then self.action(self:GetChecked()==true)end end)
            f:SetScript("OnClick",function(self)if self.action then self.action() end end)
        elseif kind=="action" then f=button(U.content,"",220,function(self)if self.action then self.action() end end)
        elseif kind=="input" then
            f=CreateFrame("Frame",nil,U.content);f:SetHeight(58)
            f.title=font(f,11);f.title:SetPoint("TOPLEFT",0,0)
            f.edit=edit(f,260);f.edit:SetPoint("TOPLEFT",5,-22)
            f.apply=button(f,J.L.apply,100,function()if f.action then if f.action(f.edit:GetText())~=false then f.edit:ClearFocus()else J.Print(J.L.invalid)end end end);f.apply:SetPoint("LEFT",f.edit,"RIGHT",12,0)
        elseif kind=="progress" then
            f=CreateFrame("StatusBar",nil,U.content);f:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar");f:SetMinMaxValues(0,1)
            f.text=font(f,11);f.text:SetPoint("CENTER")
        elseif kind=="note" then
            f=CreateFrame("Frame",nil,U.content,"BackdropTemplate");panel(f)
            f.title=font(f,14);f.title:SetPoint("TOPLEFT",12,-12)
            f.body=font(f,12);f.body:SetPoint("TOPLEFT",12,-37);f.body:SetTextColor(.74,.73,.69)
        elseif kind=="check" then
            f=CreateFrame("CheckButton",nil,U.content,"UICheckButtonTemplate");f:SetSize(25,25);f.text=font(f,12);f.text:SetPoint("LEFT",f,"RIGHT",6,0)
            f:SetScript("OnClick",function(self)if self.action then self.action(self:GetChecked()==true) end end)
        end
        U.pool[kind][index]=f
    end
    f:ClearAllPoints();f:Show();return f
end
function U.Label(text,title)
    local f=U.Get("label");f:SetPoint("TOPLEFT",6,U.y);f:SetWidth(U.width-16);f:SetHeight(0);f:SetText(text)
    f:SetTextColor(title and .82 or .64,title and .68 or .66,title and .40 or .67)
    f:SetFont("Fonts\\FRIZQT__.TTF",title and 15 or 12,"")
    local height=math.max(title and 26 or 20,f:GetStringHeight()+8);f:SetHeight(height);U.y=U.y-height
end
function U.Note(title,text)
    local f=U.Get("note");f:SetPoint("TOPLEFT",0,U.y);f:SetWidth(U.width)
    f.title:SetWidth(U.width-24);f.title:SetText(title);f.body:SetWidth(U.width-24);f.body:SetText(text)
    local titleHeight=math.max(18,f.title:GetStringHeight())
    f.body:ClearAllPoints();f.body:SetPoint("TOPLEFT",12,-22-titleHeight)
    local height=titleHeight+math.max(18,f.body:GetStringHeight())+36;f:SetHeight(height);U.y=U.y-height-12
    return f
end
function U.PriceSources(controls)
    local status=J.Prices.Status();local detected={}
    for _,name in ipairs({"auctioneer","auctionator","tsm"}) do if status.providers[name] then detected[#detected+1]=J.L["provider_"..name] end end
    U.Label(J.L.priceSources,true)
    U.Row(J.L.auctioneerDetected,status.providers.auctioneer and J.L.yes or J.L.no)
    U.Label(J.L.sourceDetected..": "..(#detected>0 and table.concat(detected,", ") or J.L.sourceNone))
    if controls then U.Action(J.L.priceSource..": "..J.L["priceSource_"..J.cfg.priceSource],function()
        local choices={"auto","auctioneer","internal","manual","custom"};for i,value in ipairs(choices) do if value==J.cfg.priceSource then J.SetOption("priceSource",choices[i%#choices+1]);break end end;U.Refresh()
    end) else U.Row(J.L.priceSource,J.L["priceSource_"..J.cfg.priceSource]) end
    local names={};for _,name in ipairs(status.order) do names[#names+1]=J.L["provider_"..name] end
    U.Label(J.L.sourcePriority..": "..table.concat(names," > "))
    if status.last then
        U.Label(J.L.sourceLast..": "..status.last.key.." · "..(status.last.missing and J.L.sourceMissing or J.L["provider_"..status.last.source]))
        if not status.last.missing then U.Row(J.L.age,J.Prices.AgeLabel(status.last)) end
    else U.Label(J.L.sourceNoQuote) end
end
function U.Row(name,value,opts)
    opts=opts or {};local f=U.Get("row");f:SetPoint("TOPLEFT",0,U.y);f:SetSize(U.width,opts.height or 32)
    f.icon:SetTexture(opts.icon);f.icon:SetShown(opts.icon~=nil);f.name:ClearAllPoints();f.name:SetPoint("LEFT",opts.icon and 34 or 10,0)
    f.name:SetWidth(U.width*.54-34);f.name:SetText(name);f.value:SetWidth(U.width*.43-12);f.value:SetWordWrap(true);f.value:SetText(value or "");f.value:SetTextColor(opts.gold and .90 or .82,opts.gold and .73 or .82,opts.gold and .36 or .80)
    f.bar:SetColorTexture(opts.red or .38,opts.green or .28,opts.blue or .10,.45);f.bar:SetWidth(math.max(1,(U.width-2)*(opts.share or 0)));f.bar:SetShown(opts.share~=nil)
    f.link,f.tip,f.action=opts.link,opts.tip,opts.action
    f.select:SetShown(opts.checked~=nil);if opts.checked~=nil then f.select:SetChecked(opts.checked);f.select.action=opts.select;f.name:ClearAllPoints();f.name:SetPoint("LEFT",32,0)end
    local height=opts.height or math.max(32,f.name:GetStringHeight()+12,f.value:GetStringHeight()+12);f:SetHeight(height)
    U.y=U.y-height-3;return f
end
function U.Action(label,fn)
    local f=U.Get("action");f:SetPoint("TOPLEFT",0,U.y);f:SetWidth(math.min(U.width,430));f.label:SetText(label);f.action=fn;U.y=U.y-34
end
function U.Check(key)
    local f=U.Get("check");f:SetPoint("TOPLEFT",0,U.y);f:SetChecked(J.cfg[key]);f.text:SetText(J.L[key] or key)
    f.text:SetWidth(U.width-40)
    f.text:ClearAllPoints();f.text:SetPoint("TOPLEFT",f,"TOPRIGHT",6,-4)
    f.action=function(value)if not J.SetOption(key,value) then J.Print(J.L.capturePending)end;U.Refresh()end
    U.y=U.y-math.max(29,f.text:GetStringHeight()+10)
end
function U.Enable(b,enabled)
    b.enabled=enabled;b:SetEnabled(enabled);b:SetAlpha(enabled and 1 or .4)
end
function U.Input(label,value,fn,linkInput)
    local f=U.Get("input");f:SetPoint("TOPLEFT",5,U.y);f:SetWidth(U.width)
    f.title:SetText(label);f.apply.label:SetText(J.L.apply)
    if not f.edit:HasFocus() then f.edit:SetText(tostring(value or "")) end
    f.action=fn;f.edit.isLinkInput=linkInput
    f.edit:SetScript("OnEditFocusGained",function(self)if self.isLinkInput then U.linkTarget=self end end)
    f.edit:SetScript("OnEditFocusLost",function(self)if U.linkTarget==self then U.linkTarget=nil end end)
    f.edit:SetScript("OnReceiveDrag",function(self)U.DropItem(self)end)
    U.y=U.y-62;return f.edit
end
function U.NumberOption(key,low,high)
    U.Input(J.L[key] or key,J.cfg[key],function(text)
        local value=tonumber((text:gsub(",",".")));if not value or value<low or value>high then return false end
        return J.SetOption(key,value)
    end)
end
function U.Actions(entries)
    local n=#entries;local width=(U.width-(n-1)*8)/n
    for i,entry in ipairs(entries) do
        local b=U.Get("action");b:SetPoint("TOPLEFT",(i-1)*(width+8),U.y);b:SetWidth(width);b.label:SetText(entry[1]);b.action=entry[2];b.tooltip=entry[3] or entry[1];U.Enable(b,entry[2]~=nil)
    end
    U.y=U.y-34
end
function U.Progress(s)
    if not s or not s.goal or s.goal.kind=="free" then return end
    local current,left,fraction=J.Goals.Progress(s);local g=s.goal
    U.Label(J.Goals.Label(g)..(g.itemID and " · "..J.Text(g.itemLink or tostring(g.itemID)) or ""),true)
    local money=g.kind=="raw" or g.kind=="net"
    local fmt=g.kind=="time" and J.Duration or money and J.Money or J.FormatNumber
    U.Row(fmt(current).." / "..fmt(g.target),fmt(left).." "..J.L.remaining)
    local b=U.Get("progress");b:SetPoint("TOPLEFT",0,U.y);b:SetSize(U.width,20);b:SetValue(fraction)
    b:SetStatusBarColor(g.reached and .28 or .66,g.reached and .55 or .45,.16);b.text:SetText(string.format("%.1f %%",fraction*100));U.y=U.y-29
    if g.reached then U.Label(J.L.goalReachedShort.." · "..J.Duration(g.overrun or 0).." "..J.L.goalOverrun) end
    if s.finishRequested then U.Action(J.L.confirmLootFinish,J.Goals.ConfirmFinish) end
end
function U.Info(text)
    U.Row(J.L.info,"i",{tip=text})
end
function U.DropItem(field)
    local kind,id,link=J.Call("GetCursorInfo");kind=J.String(kind);id=J.Number(id);link=J.String(link)
    if kind=="item" and (link or id) then field:SetText(link or "item:"..id);J.Call("ClearCursor") end
end
function U.SelectLink(link)
    if U.linkTarget and U.linkTarget:IsShown() and J.String(link) then U.linkTarget:SetText(link);return true end
end
function U.Session() return J.view or J.Sessions.Active() end
function U.Overview(s)
    if not s then U.Label(J.L.noSession,true);U.Action(J.L.goalConfig,U.NewRunDialog);return end
    local b=J.Model.Summary(s)
    U.Label(J.Text(s.notes~="" and s.notes or s.meta.zone).." · "..tostring(s.meta.level or "?").." · "..U.Status(s),true)
    U.Progress(s)
    U.Row(J.L.duration,J.Duration(s.elapsed));U.Row(J.L.combatTime,J.Duration(s.combatSeconds))
    U.Row(J.L.raw,J.MoneyUI(b.raw));U.Row(J.L.loot,J.MoneyUI(b.loot))
    if b.missing>0 then U.Label(J.L.priceMissing..": "..b.missing.." · "..J.L.knownSubtotal) end
    if b.deItems>0 then U.Row(J.L.dePotential,J.MoneyUI(b.dePotential),{tip=J.L.dePotentialHelp.."\n"..J.L.count..": "..b.deItems}) end
    U.Row(J.L.repairs,b.repairKnown and J.MoneyUI(-b.repairs) or s.repairs.estimated and J.MoneyUI(-s.repairs.estimated).." *" or J.L.repairUnknown)
    U.Row(J.L.costs,J.MoneyUI(-(b.consumables+b.costs+b.fees)))
    U.Row(J.L.net,J.MoneyUI(b.net),{gold=true});U.Row(J.L.perHour,J.MoneyUI(b.perHour),{gold=true})
    if b.uncertain then U.Label(J.L.uncertainNet) end
    local count,partial=J.Combat.Coverage(s);U.Row(partial and J.L.coveragePartial or J.L.coverageNative,tostring(count),{tip=J.L.coverageUnknown})
    if partial then U.Label(J.Combat.CoverageText(s)) end
    local actions={{J.L.loot,function()U.Show("loot")end}}
    for _,kind in ipairs({"damage","healing","defensive"}) do if J.cfg[kind] then local k=kind;actions[#actions+1]={J.L[k],function()U.Show(k)end}end end
    U.Actions(actions)
    if s.goal and s.goal.kind=="runs" and s==J.Sessions.Recording() then U.Action(J.L.confirmRun,J.Goals.CompleteRun)end
    if #(s.equipmentChanges or {})>0 then U.Row(J.L.equipmentChanges,tostring(#s.equipmentChanges));U.Action(J.L.equipmentShow,function()U.TextWindow(J.Export.EquipmentText(s))end)end
    U.Action(J.L.repairAssign,U.RepairDialog)
    U.Action(J.cfg.advanced and J.L.hideDetails or J.L.showDetails,function()J.SetOption("advanced",not J.cfg.advanced);U.Refresh()end)
    if J.cfg.advanced then
        for _,key in ipairs({"sales","vendor","ah","gross","realized","fees","guildRepair","missing","stale","quarantine","external"}) do
            U.Row(J.L[key],(key=="missing" or key=="stale" or key=="quarantine" or key=="external") and tostring(b[key]) or J.MoneyUI(key=="guildRepair" and s.repairs.guild or b[key]))
        end
        U.Row(J.L.bosses,tostring(s.bosses));U.Row(J.L.deaths,tostring(s.deaths));U.Label(J.L.kills)
        U.Info(J.L.netWarning.."\n"..J.L.returnHint.."\n"..J.L.repairWarning)
        if s.gear then U.Label(J.L.gearCaptured);for slot,link in pairs(s.gear) do U.Row(tostring(slot),J.Text(link),{link=link})end end
    end
end
function U.Loot(s)
    if not s then U.Label(J.L.noSession);return end
    U.Label(J.L.priceSnapshot,true)
    U.Check("lootShowHistory")
    local rows={};local query=U.filter:GetText():lower()
    for _,l in pairs(s.lots) do
        if (l.held>0 or J.cfg.lootShowHistory) and (query=="" or J.Text(l.name):lower():find(query,1,true)) and (not U.minQuality or (l.quality or -1)>=U.minQuality) and (not U.sourceFilter or l.source==U.sourceFilter) then rows[#rows+1]=l end
    end
    table.sort(rows,function(a,b)
        local va=U.sort=="count" and a.received or U.sort=="name" and J.Text(a.name) or U.sort=="quality" and (a.quality or -1) or U.sort=="unit" and (a.price and a.price.copper or a.vendor or 0) or (a.price and a.price.copper or a.vendor or 0)*a.held
        local vb=U.sort=="count" and b.received or U.sort=="name" and J.Text(b.name) or U.sort=="quality" and (b.quality or -1) or U.sort=="unit" and (b.price and b.price.copper or b.vendor or 0) or (b.price and b.price.copper or b.vendor or 0)*b.held
        if va==vb then return a.key<b.key end
        if U.descending then return va>vb else return va<vb end
    end)
    for i=1,math.min(#rows,200) do
        local l=rows[i];local marketPrice=not l.bound and l.price;local price=marketPrice;local p=price and price.copper
        if l.vendor~=nil and (not p or l.vendor>=p) then p=l.vendor;price=nil end
        local age=price and price.at and string.format("%.1f %s",(s.snapshotAt or J.Epoch())/86400-price.at/86400,J.L.days) or J.L.priceUnknownAge
        U.Row(J.Text(l.name).." x"..l.held,l.held>0 and J.MoneyUI(p and p*l.held) or J.L.noLongerHeld,{link=l.link,icon=l.icon,
            tip=J.L.held..": "..l.held.." · "..J.L.external..": "..l.external.."\n"..J.L.received..": "..l.received.." · "..J.L.source..": "..(J.L[l.source] or l.source).."\n"..J.L.source..": "..(price and (price.source..":"..(price.metric or "")) or J.L.vendorSource).." · "..age.."\n"..J.L.quarantine..": "..l.quarantine})
        U.Label((l.bound and (J.L.soulbound.." · ") or "")..(price and (J.L["provider_"..price.source] or price.source) or l.vendor~=nil and J.L.vendorSource or J.L.priceMissing).." · "..age..(price and price.stale and " · "..J.L.stalePrice or ""))
        local comparison=J.DE.Compare({vendor=l.vendor,bound=l.bound},marketPrice,l.disenchant and {value=l.disenchant.copper,complete=true},s.feeBps or 0)
        if comparison then U.Label(J.L.bestUse..": "..J.L[comparison.kind].." · "..J.MoneyUI(comparison.copper)..(comparison.estimated and (" · "..J.L.estimateShort) or "")) end
    end
    if #rows==0 then U.Label(J.L.noData) end
    if #rows>200 then U.Label("200 / "..#rows.." · "..J.L.search) end
    U.Info(J.L.moneyUnclassified)
end
function U.Meter(s,kind)
    if not s then U.Label(J.L.noSession);return end
    local count,partial=J.Combat.Coverage(s)
    U.Row(partial and J.L.coveragePartial or J.L.coverageNative,tostring(count),{tip=J.L.coverageUnknown})
    if partial then U.Label(J.Combat.CoverageText(s)) end
    U.Info(kind=="healing" and J.L.healingCaveat or kind=="damage" and J.L.combatCaveat or J.L.defensiveCaveat)
    if kind=="defensive" then
        for _,k in ipairs({"taken","absorbed"})do
            local total=0;for _,v in pairs(s[k] or {})do total=total+v end
            U.Row(k=="taken" and J.L.damageTaken or J.L.absorbs,s.coverage[k] and J.FormatNumber(total) or J.L.notMeasured,{red=.18,green=.30,blue=.55,share=s.coverage[k] and 1 or nil})
        end
        local rows=J.Combat.Rows(s,"absorbed",false);table.sort(rows,function(a,b)return a.value>b.value end)
        for i=1,math.min(200,#rows) do local r=rows[i];U.Row(r.name,J.FormatNumber(r.value),{icon=r.icon,tip="Spell-ID: "..r.id}) end
        return
    end
    U.Action(J.cfg.groupSpells and J.L.spellDetails or J.L.groupSpells,function()J.SetOption("groupSpells",not J.cfg.groupSpells);U.Refresh()end)
    local rows=J.Combat.Rows(s,kind,J.cfg.groupSpells);local total=0
    for _,row in ipairs(rows)do total=total+row.value end
    if not s.coverage[kind] then U.Label(J.L.noCombat);return end
    U.Row(J.L.total,J.FormatNumber(total),{gold=true})
    table.sort(rows,function(a,b)
        local x=U.sort=="name" and a.name or a.value;local y=U.sort=="name" and b.name or b.value
        if x==y then return a.id<b.id end
        if U.descending then return x>y else return x<y end
    end)
    for _,r in ipairs(rows)do
        local share=total>0 and r.value/total or 0;local detail={"Spell-ID: "..r.id,J.L.groupHelp}
        for _,v in ipairs(r.variants)do detail[#detail+1]=tostring(v.id)..": "..J.FormatNumber(v.value)end
        U.Row(r.name..(not J.cfg.groupSpells and " ["..r.id.."]" or ""),J.FormatNumber(r.value)..string.format(" · %.1f %%",share*100),{share=share,icon=r.icon,tip=table.concat(detail,"\n"),red=kind=="healing" and .12 or .54,green=kind=="healing" and .46 or .32,blue=.12})
    end
end
function U.Disenchant(s)
    U.Note(J.L.deDataTitle,J.L.deDataHelp);U.Label(J.L.dePickerHelp)
    U.deField=U.Input(J.L.itemDrop,U.deLink or "",function(text)
        local id=tonumber(text);U.deLink=id and "item:"..id or text;return J.Prices.Key(U.deLink)~=nil
    end,true)
    if U.deLink and J.Prices.Key(U.deLink) then
        local a=J.DE.Estimate(U.deLink);U.Row(J.L.deEligibility,J.L[a.eligibility])
        U.Row(J.L.deValue,a.complete and J.MoneyUI(a.value) or a.source=="deNoData" and J.L.unknown or J.L.unknownMaterials)
        U.Label(J.L[a.source]..(a.n and (" · n="..a.n) or "")..(a.provenance and (" · "..a.provenance) or ""))
        if not a.complete then
            local info=J.Prices.Info(U.deLink);local p=J.Prices.Quote(U.deLink);local value=p and p.copper
            if info.vendor~=nil and (not value or info.vendor>value) then value=info.vendor end
            U.Row(J.L.deFallback,J.MoneyUI(value))
        end
        if J.db.deTables[J.Prices.Key(U.deLink)] then U.Action(J.L.deTableExport,function()U.TextWindow(J.DEData.Export(J.Prices.Key(U.deLink)),J.L.deTableExport)end) end
    end
    U.Action(J.cfg.deExpert and J.L.hideDetails or J.L.deExpert,function()J.SetOption("deExpert",not J.cfg.deExpert);U.Refresh()end)
    if not J.cfg.deExpert then return end
    U.Check("observationsEnabled");U.Check("deTableEnabled")
    U.Action(J.L.deTableImport,U.DETableDialog)
    U.Action(J.L.armDE,function()local text=U.deField:GetText();U.deLink=tonumber(text)and "item:"..tonumber(text)or text;if not J.DE.Arm(U.deLink)then J.Print(J.L.invalid)end;U.Refresh()end)
    if J.DE.pending then U.Row(J.Text(J.DE.pending.link),J.DE.pending.cast and J.L.pending or J.L.deArmed)
        U.Action(J.L.finishDE,J.DE.Finish);U.Action(J.L.abortDE,function()J.DE.Cancel();U.Refresh()end)
    end
    U.Label(J.L.observations,true)
    local any=false
    for key in pairs(J.db.observations) do
        any=true;local a=J.DE.Analysis(key);if a then U.Row(J.Text(J.Prices.Info(key).name),J.L.sample..": "..a.n,{link=key})
        for material,r in pairs(a.materials) do U.Label(string.format("%s · %.1f%% (95%%: %.1f–%.1f%%) · %d–%d · %s",J.Text(J.Prices.Info(material).name),r.chance*100,r.low*100,r.high*100,r.min,r.max,J.Money(r.price and r.price.copper))) end
        U.Row(J.L.expected,a.complete and J.Money(a.value) or J.L.unknownMaterials);U.Label(J.L.empirical)
        else U.Label(J.L.unknown.." · "..key) end
    end
    if not any then U.Label(J.L.sampleUnknown) end
end
function U.History()
    U.Info(J.L.compareHint.."\n"..J.L.deleteHint.."\n"..J.L.retention)
    local rows={};local query=U.filter:GetText():lower()
    for _,run in ipairs(J.char.history)do
        if query=="" or J.Text((run.notes or "").." "..(run.meta.zone or "").." "..(run.meta.name or "")):lower():find(query,1,true)then rows[#rows+1]=run end
    end
    local function metric(run)
        if U.sort=="duration" then return run.elapsed elseif U.sort=="net" then return J.Model.Summary(run).net elseif U.sort=="rate" then return J.Model.Summary(run).perHour or -math.huge end
        return run.started
    end
    table.sort(rows,function(a,b)local x,y=metric(a),metric(b);if x==y then return a.id>b.id end;if U.descending then return x>y else return x<y end end)
    for _,s in ipairs(rows)do
        local run=s;local _,partial=J.Combat.Coverage(run)
        U.Row(J.Text(run.notes~="" and run.notes or run.meta.zone),J.MoneyUI(J.Model.Summary(run).net),{checked=U.selected[run.id]==true,select=function(checked)U.selected[run.id]=checked;U.currentHistory=run;U.Refresh()end,action=function()U.currentHistory=run;U.Refresh()end,tip=partial and J.L.coveragePartial or J.L.coverageUnknown})
        U.Label(J.Date(run.started).." | "..J.Duration(run.elapsed).." | "..J.Text(run.meta.name).." | "..tostring(run.meta.level or "?"))
        U.Label(J.Goals.Label(run.goal).." | "..(run.goal and run.goal.reached and J.L.goalReachedShort or J.L.goalNotReached)..(partial and " | "..J.L.coveragePartial or ""))
    end
    local run=U.currentHistory
    if run then
        U.Actions({{J.L.restore,function()J.view=run;U.Show("overview")end},{J.L.export,function()U.TextWindow(J.Export.Report(run,"markdown",U.anonymous))end},{J.L.compare,function()U.Show("compare")end}})
        U.Action(J.L.revalue,function()
            local copy=J.Copy(run);copy.id=copy.id.."-revalue-"..J.Epoch();copy.notes=(copy.notes or "").." · "..J.L.newValuation;copy.revaluedAt=J.Epoch();copy.originalID=run.id
            for _,lot in pairs(copy.lots)do lot.price=J.Prices.Quote(lot.link)end
            table.insert(J.char.history,1,copy);J.Prune();J.view=copy;U.Show("overview")
        end)
        U.Action(J.L.delete,function()
            if U.deleteID==run.id and J.Now()-(U.deleteAt or 0)<5 then
                for i,entry in ipairs(J.char.history)do if entry.id==run.id then table.remove(J.char.history,i);break end end
                U.selected[run.id]=nil;U.currentHistory=nil;U.deleteID=nil;if J.view and J.view.id==run.id then J.view=nil end
            else U.deleteID=run.id;U.deleteAt=J.Now();J.Print(J.L.confirmDelete)end;U.Refresh()
        end)
    end
    if #rows==0 then U.Label(J.L.noHistory)end
end
function U.Compare()
    U.Info(J.L.compareHint)
    local runs={};for _,run in ipairs(J.char.history)do if U.selected[run.id]then runs[#runs+1]=run end end
    if #runs<2 then U.Label(J.L.compareHint);return end
    local a,b=runs[1],runs[2];local x,y=J.Model.Summary(a),J.Model.Summary(b)
    U.Label(J.Text(a.meta.zone).." / "..J.Text(b.meta.zone),true)
    U.Row(J.L.duration,J.Duration(a.elapsed).." / "..J.Duration(b.elapsed));U.Row(J.L.combatTime,J.Duration(a.combatSeconds).." / "..J.Duration(b.combatSeconds))
    for _,key in ipairs({"raw","repairs","loot","net","perHour"})do
        U.Row(J.L[key] or key,J.MoneyUI(x[key]).." / "..J.MoneyUI(y[key]))
        if x[key] and y[key] then U.Label(J.L.netDifference..": "..J.Money(y[key]-x[key])..(x[key]~=0 and string.format(" (%+.1f %%)",(y[key]-x[key])*100/math.abs(x[key])) or ""))end
    end
    for _,kind in ipairs({"damage","healing","absorbed"})do
        local one,two=0,0;for _,v in pairs(a[kind] or {})do one=one+v end;for _,v in pairs(b[kind] or {})do two=two+v end
        U.Row(J.L[kind],(a.coverage[kind] and J.FormatNumber(one)or J.L.notMeasured).." / "..(b.coverage[kind]and J.FormatNumber(two)or J.L.notMeasured))
    end
    U.Row(J.L.goalConfig,J.Goals.Label(a.goal).." / "..J.Goals.Label(b.goal));U.Info(J.L.coverageUnknown)
end
function U.MarketControls()
    U.Info(J.L.marketHelp);U.Row(J.L.market,J.Prices.Market())
    U.marketRegion=U.marketRegion or J.Prices.Region() or "EU"
    U.Action(J.L.region..": "..U.marketRegion,function()local regions={"EU","US","KR","TW","CN"};for i,value in ipairs(regions)do if U.marketRegion==value then U.marketRegion=regions[i%#regions+1];break end end;U.Refresh()end)
    U.Action(J.L.ruleset..": "..(U.marketRules or J.L.choose),function()local options={"Normal-PvE","PvP","RP-PvE","RP-PvP"};local index=0;for i,v in ipairs(options)do if U.marketRules==v then index=i end end;U.marketRules=options[index%#options+1];U.Refresh()end)
    U.Action(J.L.marketConfirm,function()if not J.Prices.ConfigureMarket(U.marketRegion,U.marketRules)then J.Print(J.L.scanMarket)else U.editMarket=false end;U.Refresh()end)
    U.Input(J.L.marketCustom,J.cfg.market or "",function(text)
        if J.Prices.scan or #text>40 or not text:match("^[%w_%-]+$")then return false end
        J.cfg.market=text;J.cfg.marketConfirmed=true;U.editMarket=false;return true
    end)
end
function U.Prices()
    U.PriceSources(true)
    if J.Prices.Market()=="UNCONFIGURED" or U.editMarket then U.MarketControls()else U.Action(J.L.market..": "..J.Prices.Market(),function()U.editMarket=true;U.Refresh()end)end
    local meta=J.Prices.ScanMeta();U.Row(J.L.lastSuccess,meta.lastSuccess and J.Date(meta.lastSuccess)or J.L.never)
    U.Actions({{J.L.scan,function()local ok,why=J.Prices.Scan();if not ok then J.Print(why)end;U.Refresh()end},{J.L.cancel,J.Prices.scan and function()J.Prices.Cancel();U.Refresh()end or nil}})
    U.Action(J.L.scanMethod..": "..(J.L["scanMethod_"..(J.cfg.scanMethod or "auto")] or J.cfg.scanMethod),function()
        if J.Prices.scan then return end
        local choices={"auto","browse","replicate"};for i,value in ipairs(choices)do if value==(J.cfg.scanMethod or "auto")then J.SetOption("scanMethod",choices[i%#choices+1]);break end end;U.Refresh()
    end)
    local cooldown=J.Prices.CooldownRemaining();if cooldown>0 then U.Row(J.L.scanCountdown,J.Prices.CooldownText());U.Info(J.L.scanLocalOnly)end
    U.Info(J.L.scanSummaryScope)
    local scan=J.Prices.scan or J.Prices.current or J.Prices.last
    if scan then
        U.Row(J.L.scanStatusDetails,J.L[scan.status]or scan.status)
        if not scan.actual and J.Prices.Reports().lastAttempt then U.Row(J.L.scanLastAttempt,J.Date(J.Prices.Reports().lastAttempt.at));scan=J.Prices.Reports().lastAttempt end
        U.Row(J.L.scanElapsed,J.Duration(J.Prices.scan and J.Now()-(scan.start or J.Now())or scan.duration))
        U.Row(J.L.scanReceived,tostring(scan.received or 0));U.Row(J.L.scanProcessed,tostring(scan.processed or 0));U.Row(J.L.scanUnique,tostring(scan.unique or 0));U.Row(J.L.scanSkipped,tostring(scan.skipped or 0).." / "..tostring(scan.pendingCount or(scan.pending and #scan.pending)or 0))
        U.Row(J.L.scanMethod,J.L["scanMethod_"..(scan.method or J.Prices.Method())] or scan.method)
        if scan.method=="browse" then U.Row(J.L.scanUnmapped,tostring(scan.unmappedVariants or 0).." / "..tostring(scan.ambiguousAliases or 0))end
        if scan.reason then U.Info(J.L.scanErrorDetails..": "..(J.L["scanReason_"..scan.reason] or scan.reason))end
    end
    local failure=J.Prices.Reports().lastFailure
    if failure then U.Row(J.L.scanLastFailure,(J.L[failure.status]or failure.status).." · "..J.Date(failure.finishedAt));U.Info(J.L.scanErrorDetails..": "..(J.L["scanReason_"..(failure.reason or "")]or failure.reason or J.L.unknown))end
    local rows,loading=J.Prices.Catalog(U.filter:GetText(),U.sort,U.descending)
    if loading then U.Info(J.L.scanCatalogLoading)end
    for i=1,math.min(150,#rows)do local r=rows[i];U.Row(J.Text(r.name),J.MoneyUI(J.Prices.DisplayPrice(r.value)),{link=r.value.link,tip=r.value.scope=="browse_summary_minimum" and J.L.scanSummaryScope or nil})end
    U.Info(J.L.priceHelp)
end
function U.Settings()
    local sections={"general","farming","notifications","widget","prices","tooltip","modulesTitle","dataSettings"}
    U.settingSection=U.settingSection or "general"
    for first=1,#sections,3 do
        local actions={};for i=first,math.min(first+2,#sections)do local key=sections[i];actions[#actions+1]={J.L[key],function()U.settingSection=key;U.Refresh()end}end;U.Actions(actions)
    end
    local section=U.settingSection;U.Label(J.L[section],true)
    if section=="general" then
        U.Action(J.L.language..": "..J.cfg.language,function()J.SetOption("language",J.cfg.language=="auto" and "deDE" or J.cfg.language=="deDE" and "enUS" or "auto");U.Refresh()end)
        U.NumberOption("scale",.6,1.8);U.NumberOption("alpha",.2,1);U.Check("locked");U.Check("minimap")
        U.Action(J.L.resetPosition,function()J.cfg.x,J.cfg.y=0,0;J.cfg.wx,J.cfg.wy=350,0;U.main:ClearAllPoints();U.main:SetPoint("CENTER",UIParent,"CENTER",0,0);U.widget:ClearAllPoints();U.widget:SetPoint("CENTER",UIParent,"CENTER",350,0)end)
        U.Action(J.L.minimapReset,function()J.cfg.minimapAngle=210;U.UpdateMinimap()end)
        U.Action(J.L.personal.." / "..J.L.account,function()J.PersonalProfile(not J.char.settings);U.Refresh()end)
        U.Input(J.L.profile,U.profileName or "",function(text)U.profileName=J.Text(text);return J.Profile(U.profileName,"save")end)
        for name in pairs(J.db.profiles)do local profileName=name;U.Action(J.L.profile..": "..name,function()J.Profile(profileName,"load");U.Refresh()end)end
        for _,preset in ipairs({{"profileMinimal",{}},{"profileAoE",{damage=true,healing=true,defensive=true}},{"profileEnchanter",{disenchant=true,tooltip=true,observationsEnabled=true}},{"profileCollector",{inventory=true}},{"profileInvestment",{inventory=true,scanner=true}},{"profileFull",{damage=true,healing=true,defensive=true,disenchant=true,resources=true,gear=true,inventory=true}}})do
            local name,flags=preset[1],preset[2];local enabled={};for key,value in pairs(flags)do if value then enabled[#enabled+1]=J.L[key]or key end end;table.sort(enabled)
            U.Action(J.L[name],function()for _,key in ipairs({"damage","healing","defensive","disenchant","resources","gear","inventory","scanner","observationsEnabled"})do J.SetOption(key,flags[key]or false)end;U.Refresh()end)
            U.Label(J.L.profileDescription..": "..(#enabled>0 and table.concat(enabled,", ")or J.L.overview))
        end
    elseif section=="farming" then
        U.Action(J.L.goalConfig,U.NewRunDialog)
        for _,key in ipairs({"autoStart","autoStop","resetSave","resumeLogin","history"})do U.Check(key)end
        U.Info(J.L.goalSafety)
    elseif section=="notifications" then
        for _,key in ipairs({"notifyChat","loginMessage","notifyScreen","notifySound","notifyWidget","notifyCombatSound","goalWarnings"})do U.Check(key)end
    elseif section=="widget" then
        for _,key in ipairs({"widget","widgetActive","widgetCombatHide","widgetHideMain","widgetMinimal","widgetBackground","widgetRaw","widgetLoot","widgetRepairs","widgetNet","widgetRate","widgetZone","widgetGoal","widgetDurability","widgetMainHand","widgetOffHand","widgetDurabilityBar","durabilityWarning","durabilityWarnChat","durabilityWarnScreen","durabilityWarnSound"})do U.Check(key)end
        U.NumberOption("durabilityGreen",1,100);U.NumberOption("durabilityOrange",1,99);U.NumberOption("durabilityRed",1,99);U.Info(J.L.durabilityThresholdHelp)
        U.NumberOption("widgetScale",.6,2);U.NumberOption("widgetAlpha",.2,1);U.NumberOption("widgetFont",9,20)
        U.Action(J.L.widgetResetPosition,function()J.cfg.wx,J.cfg.wy=350,0;U.widget:ClearAllPoints();U.widget:SetPoint("CENTER",UIParent,"CENTER",350,0);U.WidgetRefresh()end)
    elseif section=="prices" then
        U.PriceSources(true)
        U.MarketControls();U.Check("scanner");U.Check("scanButton")
        U.NumberOption("feeBps",0,10000);U.NumberOption("staleDays",1,365)
        U.Action(J.L.method..": "..J.cfg.priceMethod,function()J.cfg.priceMethod=J.cfg.priceMethod=="median" and "lowest" or J.cfg.priceMethod=="lowest" and "robust" or "median";U.Refresh()end)
        if J.cfg.priceSource=="custom" then U.Label(J.L.providerOrder,true)
        for i,name in ipairs(J.cfg.providerOrder)do
            local index=i;U.Row(tostring(i)..". "..name,"")
            U.Actions({{J.L.moveUp,i>1 and function()local list=J.cfg.providerOrder;list[index],list[index-1]=list[index-1],list[index];U.Refresh()end or nil},{J.L.moveDown,i<#J.cfg.providerOrder and function()local list=J.cfg.providerOrder;list[index],list[index+1]=list[index+1],list[index];U.Refresh()end or nil}})
        end
        end
    elseif section=="tooltip" then
        for _,key in ipairs({"tooltip","tooltipVendor","tooltipAH","tooltipDE","tooltipDetails","tooltipShift","tooltipNoDuplicate"})do U.Check(key)end
        if J.cfg.tooltipDetails then for _,key in ipairs({"tooltipStack","tooltipSource","tooltipAge","tooltipScan","tooltipExpected","tooltipExtended"})do U.Check(key)end end
    elseif section=="modulesTitle" then
        for _,key in ipairs({"damage","healing","defensive","resources","disenchant","observationsEnabled","inventory","gear","consumables","history"})do U.Check(key)end
    elseif section=="dataSettings" then
        U.NumberOption("historyLimit",1,500);U.NumberOption("historyDays",1,3650)
        U.Action(J.L.settingsExport,function()U.TextWindow(J.Export.Settings(),J.L.settingsExport)end)
        U.Input(J.L.settingsImport,"",function(text)return J.Export.Import(text)end)
        U.Action(J.L.deleteData,function()
            if U.deleteCharacterAt and J.Now()-U.deleteCharacterAt<5 then J.char.history={};J.char.holdings=nil;J.char.holdingsPrevious=nil;U.selected={};U.currentHistory=nil;J.view=nil;U.deleteCharacterAt=nil
            else U.deleteCharacterAt=J.Now();J.Print(J.L.deleteDataConfirm)end;U.Refresh()
        end)
        U.Info(J.L.noPrivacy)
    end
end
function U.Diagnose()
    U.Note(J.L.diagnostics,J.L.notTested.."\n"..J.L.noPrivacy);U.PriceSources(false)
    local tables,observations=0,0;for _ in pairs(J.db.deTables) do tables=tables+1 end;for _ in pairs(J.db.observations) do observations=observations+1 end
    U.Row(J.L.deDataTitle,tostring(observations).." / "..tostring(tables),{tip=J.L.deCountsHelp})
    U.Action(J.L.export,function()U.TextWindow(J.Diagnostics())end);U.Label(J.L.legacyTest)
    local version,build,_,interface=J.Call("GetBuildInfo")
    U.Row(J.L.client,(J.String(version)or "?").." / "..(J.String(build)or "?"));U.Row(J.L.interface,tostring(J.Number(interface)or "?"));U.Row(J.L.schema,tostring(J.schema))
    for _,group in ipairs({{"Loot","C_Container.GetContainerItemInfo","C_Item.GetItemInfo"},{"Combat","C_DamageMeter.GetAvailableCombatSessions","C_DamageMeter.GetCombatSessionSourceFromID","C_SpellBook.FindBaseSpellByID"},{"AH","C_AuctionHouse.ReplicateItems","C_AuctionHouse.GetReplicateItemInfo","C_AuctionHouse.GetReplicateItemLink"}})do
        U.Label(group[1],true);for i=2,#group do local path=group[i];U.Row(path,type(J.Resolve(path))=="function" and "PRESENT" or "MISSING")end
    end
    for category,counts in pairs(J.db.diagnostics or {})do U.Label(category,true);for key,value in pairs(counts)do U.Row(key,tostring(value))end end
    U.Action(J.L.scanMethod..": "..(J.L["scanMethod_"..(J.cfg.scanMethod or "auto")] or J.cfg.scanMethod),function()
        if J.Prices.scan then return end
        local choices={"auto","browse","replicate"};for i,value in ipairs(choices)do if value==(J.cfg.scanMethod or "auto")then J.SetOption("scanMethod",choices[i%#choices+1]);break end end;U.Refresh()
    end)
    local cooldown=J.Prices.CooldownRemaining();if cooldown>0 then U.Row(J.L.scanCountdown,J.Prices.CooldownText());U.Info(J.L.scanLocalOnly)end
    U.Info(J.L.scanSummaryScope)
    local scan=J.Prices.scan or J.Prices.current or J.Prices.last
    if scan then U.Label("AH",true);for _,key in ipairs({"status","reason","market","events","responseAt","received","processed","skipped","unique","duration","lastRowReason"})do if scan[key]~=nil then U.Row(key,J.L[scan[key]]or tostring(scan[key]))end end end
    local active=J.Sessions.Active();if active then U.Label(J.L.coverage,true);for key,issues in pairs(active.segmentIssues or {})do for kind,reason in pairs(issues)do U.Row(key.." / "..kind,reason)end end end
    U.Label(J.L.errors,true);for code,count in pairs(J.errors)do U.Row(code,tostring(count))end
end
function U.Render()
    U.Begin();local s=U.Session()
    if U.tab=="overview" then U.Overview(s)
    elseif U.tab=="loot" then U.Loot(s)
    elseif U.tab=="damage" or U.tab=="healing" or U.tab=="defensive" then U.Meter(s,U.tab)
    elseif U.tab=="history" then U.History()
    elseif U.tab=="compare" then U.Compare()
    elseif U.tab=="prices" then U.Prices()
    elseif U.tab=="settings" then U.Settings()
    elseif U.tab=="disenchant" then U.Disenchant(s)
    elseif U.tab=="diagnostics" then U.Diagnose()
    elseif U.tab=="resources" then
        U.Label(J.L.resourceCaveat)
        for power,r in pairs(s and s.resources or {}) do U.Row(tostring(power),J.L.resourceMin..": "..r.min.." · "..J.L.resourceMean..": "..string.format("%.1f",r.sum/r.n)) end
    elseif U.tab=="inventory" then
        U.Label(J.L.bankWarning);U.Label(J.L.investmentHelp);U.Action(J.L.snapshot,J.CaptureHoldings)
        local h=J.char.holdings
        if h then
            U.Label(J.L.snapshotAt..": "..tostring(h.at))
            for key,r in pairs(h.items) do U.Row(J.Text(r.info.name).." × "..r.count,J.Money(r.price and r.price.copper*r.count or r.info.vendor and r.info.vendor*r.count),{link=key});if r.basis then U.Label(J.L.purchaseCost..": "..J.Money(r.basis)) end end
        end
    elseif U.tab=="about" then U.About()
    end
    U.content:SetHeight(math.max(U.scroll:GetHeight(),-U.y+20))
    local bar=U.scroll.ScrollBar;if type(bar)=="table" or type(bar)=="userdata" then bar:SetShown(U.tab~="about" or -U.y+20>U.scroll:GetHeight()) end
end
function U.Tabs()
    local list={"overview","loot","prices"}
    for _,key in ipairs({"damage","healing","defensive","resources","disenchant","history"}) do if J.cfg[key] then list[#list+1]=key end end
    if J.cfg.history then list[#list+1]="compare" end
    if J.cfg.inventory then list[#list+1]="inventory" end
    for _,key in ipairs({"settings","diagnostics","about"}) do list[#list+1]=key end
    U.tabs=U.tabs or {}
    for _,b in ipairs(U.tabs) do b:Hide() end
    local found=false
    for i,key in ipairs(list) do
        if key==U.tab then found=true end
        local b=U.tabs[i];if not b then b=button(U.main,"",132,function(self)U.Show(self.tab)end);U.tabs[i]=b end
        b.tab=key;b.label:SetText(J.L[key]);b:ClearAllPoints();b:SetPoint("TOPLEFT",12,-58-(i-1)*31);b:Show()
        if key==U.tab then color(b,.22,.17,.08,1) else color(b,.055,.061,.071,.98) end
    end
    if not found then U.tab="overview" end
end
function U.Status(s)
    if not s then return J.L.idle end
    if s.status=="paused" then return J.L.paused elseif s.status=="stopped" then return J.L.stopped end
    if s.phase=="finishPending" then return J.L.finishPending elseif s.phase=="awaitLoot" then return J.L.awaitLoot elseif s.phase=="goalReached" then return J.L.goalReachedState end
    return J.L.running
end
function U.SortOptions()
    if U.tab=="loot" then return {"value","name","count","quality","unit"}
    elseif U.tab=="history" then return {"date","duration","net","rate"}
    elseif U.tab=="prices" or U.tab=="damage" or U.tab=="healing" then return {"value","name"}end
end
function U.Controls()
    local s=J.Sessions.Active();local options={}
    if U.tab=="about" then options={}
    elseif J.view then options={"export","back"}
    elseif not s then options={"reset"}
    elseif s.status=="running" then options={"pause",s.finishRequested and "finishLoot"or "stop","more"}
    elseif s.status=="paused" then options={"resume","stop","more"}
    else options={"save","export","reset"}end
    for _,b in pairs(U.controls)do b:Hide()end
    local offset=18
    for _,key in ipairs(options)do local b=U.controls[key];b.label:SetText(J.L[key]or (key=="finishLoot"and J.L.confirmLootFinish or J.L.overview));b:ClearAllPoints();b:SetPoint("BOTTOMLEFT",offset,23);local width=key=="finishLoot"and 240 or 164;b:SetWidth(width);offset=offset+width+10;b.tooltip=b.label:GetText();b:Show();U.Enable(b,true)end
    local search=U.tab=="loot" or U.tab=="prices" or U.tab=="history"
    U.filter:SetShown(search);U.filterLabel:SetShown(search)
    local sortable=U.SortOptions()~=nil;U.sortButton:SetShown(sortable);U.direction:SetShown(sortable)
    if sortable then U.sortButton.label:SetText((J.L["sort_"..U.sort]or J.L[U.sort]or U.sort).." | "..(U.descending and J.L.descending or J.L.ascending))end
    local note=U.tab=="overview" and not J.view and s~=nil
    U.note:SetShown(note);U.noteButton:SetShown(note)
    U.scroll:ClearAllPoints();U.scroll:SetPoint("TOPLEFT",168,U.tab=="about" and -58 or -106);U.scroll:SetPoint("BOTTOMRIGHT",-36,U.tab=="about" and 76 or 105)
end
function U.Refresh()
    if not U.main or not J.cfg then return end
    if U.main:IsShown() then
        U.Tabs();U.Controls();U.Render();U.status:SetText(U.Status(U.Session()))
        U.main:SetScale(J.cfg.scale);U.main:SetAlpha(J.cfg.alpha)
        U.filterLabel:SetText(J.L.search);U.testLabel:SetText(J.displayName.." · v"..J.version.." · WoW Forever");U.noteButton.label:SetText(J.L.setLabel)
    end
    U.WidgetRefresh();if U.minimap then U.minimap:SetShown(J.cfg.minimap);U.UpdateMinimap()end
    U.dirty=false
end
function U.Show(tab)
    if not U.main then return end
    if tab and tab~=U.tab then
        U.sorts=U.sorts or {};U.sorts[U.tab]={key=U.sort,descending=U.descending};U.tab=tab
        local sort=U.sorts[tab]or {key=tab=="history"and "date"or "value",descending=true};U.sort=sort.key;U.descending=sort.descending
    end
    U.scroll:SetVerticalScroll(0);U.main:Show();U.Refresh()
end
function U.Init()
    local f=CreateFrame("Frame","JustOneFarmWindow",UIParent,"BackdropTemplate");U.main=f
    f:SetSize(J.cfg.width or 860,J.cfg.height or 640);f:SetPoint("CENTER",UIParent,"CENTER",J.cfg.x or 0,J.cfg.y or 0);panel(f);f:SetFrameStrata("MEDIUM");f:EnableMouse(true);f:SetMovable(true);f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton");f:SetScript("OnDragStart",function(self)if not J.cfg.locked then self:StartMoving()end end)
    f:SetScript("OnDragStop",function(self)self:StopMovingOrSizing();local x,y=self:GetCenter();local px,py=UIParent:GetCenter();J.cfg.x=x-px;J.cfg.y=y-py end)
    f:SetResizable(true);if f.SetResizeBounds then f:SetResizeBounds(760,560,1400,1100)end
    local resize=button(f,"+",25);resize.tooltip=J.L.scale;resize:SetPoint("BOTTOMRIGHT",-3,3);resize:SetScript("OnMouseDown",function()if not J.cfg.locked then f:StartSizing("BOTTOMRIGHT")end end);resize:SetScript("OnMouseUp",function()f:StopMovingOrSizing();J.cfg.width=f:GetWidth();J.cfg.height=f:GetHeight();U.Refresh()end)
    local title=font(f,22);title:SetPoint("TOPLEFT",18,-14);title:SetText(J.displayName);title:SetTextColor(.85,.70,.42)
    U.status=font(f,11);U.status:SetPoint("TOPRIGHT",-55,-20);U.status:SetWidth(390);U.status:SetJustifyH("RIGHT")
    local close=button(f,"X",26,function()f:Hide();U.WidgetRefresh()end);close.tooltip=J.L.closeHint;close:SetPoint("TOPRIGHT",-15,-12)
    local sc=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate");U.scroll=sc;sc:SetPoint("TOPLEFT",168,-106);sc:SetPoint("BOTTOMRIGHT",-36,105)
    U.content=CreateFrame("Frame",nil,sc);U.content:SetSize(660,500);sc:SetScrollChild(U.content)
    U.filterLabel=font(f,11);U.filterLabel:SetPoint("TOPLEFT",170,-61)
    U.filter=edit(f,160);U.filter:SetPoint("TOPLEFT",220,-54);U.filter:SetScript("OnTextChanged",function()J.Refresh()end)
    U.sortButton=button(f,J.L.sort,240,function()
        local options=U.SortOptions();if not options then return end;local index=0;for i,k in ipairs(options)do if k==U.sort then index=i end end;U.sort=options[index%#options+1];U.Refresh()
    end);U.sortButton:SetPoint("TOPRIGHT",-40,-54)
    U.direction=button(f,"+/-",45,function()U.descending=not U.descending;U.Refresh()end);U.direction:SetPoint("RIGHT",U.sortButton,"LEFT",-8,0);U.direction.tooltip=J.L.ascending.." / "..J.L.descending
    U.note=edit(f,300);U.note:SetPoint("BOTTOMLEFT",175,66);U.note:SetMaxLetters(120)
    U.noteButton=button(f,J.L.setLabel,190,function()local run=J.Sessions.Active();if run then run.notes=J.Text(U.note:GetText());U.Refresh()end end);U.noteButton:SetPoint("LEFT",U.note,"RIGHT",12,0)
    U.controls={}
    local actions={start=J.Sessions.Start,pause=J.Sessions.Pause,resume=J.Sessions.Resume,stop=function()J.Sessions.Stop()end,save=function()J.Sessions.Save(true);J.Print(J.L.saved)end,reset=U.NewRunDialog,export=function()U.TextWindow(J.Export.Report(U.Session(),"markdown",U.anonymous))end,more=U.More,back=function()J.view=nil;U.Show("overview")end,finishLoot=J.Goals.ConfirmFinish}
    for key,fn in pairs(actions)do local action=fn;local b=button(f,J.L[key]or key,160,function()action();U.Refresh()end);U.controls[key]=b;b:Hide()end
    U.testLabel=font(f,9);U.testLabel:SetPoint("BOTTOMLEFT",20,6);U.testLabel:SetWidth(680)
    U.CreateWidget();U.CreateMinimap()
    if not U.linkHook and type(hooksecurefunc)=="function" and type(HandleModifiedItemClick)=="function"then U.linkHook=pcall(hooksecurefunc,"HandleModifiedItemClick",U.SelectLink)end
    f:Show();U.Refresh()
    U.ticker=CreateFrame("Frame");local elapsed=0
    U.ticker:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt;if elapsed<.5 then return end;elapsed=0
        J.Sessions.Tick()
        if f:IsShown()and (U.dirty or U.tab=="overview" or U.tab=="prices"and (J.Prices.scan or J.Prices.CooldownRemaining()>0))then U.Refresh()else U.WidgetRefresh()end
    end)
end
function U.CreateWidget()
    local w=CreateFrame("Frame",nil,UIParent,"BackdropTemplate");U.widget=w;w:SetSize(290,220);w:SetPoint("CENTER",UIParent,"CENTER",J.cfg.wx or 350,J.cfg.wy or 0);panel(w);w:EnableMouse(true);w:SetMovable(true);w:SetClampedToScreen(true);w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart",function(self)if not J.cfg.locked then self:StartMoving()end end)
    w:SetScript("OnDragStop",function(self)self:StopMovingOrSizing();local x,y=self:GetCenter();local px,py=UIParent:GetCenter();J.cfg.wx=x-px;J.cfg.wy=y-py end)
    w.title=font(w,13);w.title:SetPoint("TOPLEFT",12,-10);w.title:SetText(J.displayName);w.title:SetTextColor(.85,.7,.42)
    w.close=button(w,"X",23,function()J.cfg.widget=false;w:Hide()end);w.close.tooltip=J.L.closeHint;w.close:SetPoint("TOPRIGHT",-8,-7)
    w.text=font(w,12);w.text:SetPoint("TOPLEFT",12,-35);w.text:SetWidth(266);w.text:SetWordWrap(false)
    w.durabilityRows={}
    for _,key in ipairs({"overall","mainHand","offHand"})do
        local row=CreateFrame("Frame",nil,w);w.durabilityRows[key]=row;row:EnableMouse(true)
        row.label=font(row,12);row.label:SetPoint("LEFT");row.label:SetWordWrap(false)
        row.value=font(row,12);row.value:SetPoint("RIGHT");row.value:SetJustifyH("RIGHT");row.value:SetWordWrap(false)
        row:SetScript("OnEnter",function(self)J.Durability.Tooltip(self)end)
        local leave=function(self)if J.Durability.tooltipOwner==self then J.Durability.tooltipOwner=nil;if GameTooltip then GameTooltip:Hide()end end end
        row:SetScript("OnLeave",leave);row:SetScript("OnHide",leave)
        row.bar=CreateFrame("StatusBar",nil,row);row.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar");row.bar:SetMinMaxValues(0,100);row.bar:SetPoint("TOPLEFT",row,"BOTTOMLEFT",0,0)
        row.bar.bg=row.bar:CreateTexture(nil,"BACKGROUND");row.bar.bg:SetAllPoints();row.bar.bg:SetColorTexture(.15,.16,.17,.85)
    end
    w.durability=w.durabilityRows.overall;w.durabilityBar=w.durability.bar
    w.progress=CreateFrame("StatusBar",nil,w);w.progress:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar");w.progress:SetMinMaxValues(0,1);w.progress:SetSize(266,10);w.progress:SetPoint("BOTTOMLEFT",12,48)
    w.pause=button(w,J.L.pause,112,function()if not J.Sessions.Pause()then J.Sessions.Resume()end;U.Refresh()end);w.pause:SetPoint("BOTTOMLEFT",12,12)
    w.stop=button(w,J.L.stop,142,function()local run=J.Sessions.Active();if run and run.finishRequested then J.Goals.ConfirmFinish()else J.Sessions.Stop()end;U.Refresh()end);w.stop:SetPoint("BOTTOMRIGHT",-12,12)
end
function U.WidgetRefresh()
    if not U.widget then return end
    local w=U.widget;local run=J.Sessions.Active()
    local visible=J.cfg.widget and (not J.cfg.widgetActive or run and run.status~="stopped")and (not J.cfg.widgetCombatHide or not J.InCombat())and(not J.cfg.widgetHideMain or not U.main:IsShown())
    w:SetShown(visible);w:SetScale(J.cfg.widgetScale);w:SetAlpha(J.cfg.widgetAlpha)
    if not visible then return end
    w:SetBackdropColor(.055,.061,.071,J.cfg.widgetBackground and .98 or 0)
    w.text:SetFont("Fonts\\FRIZQT__.TTF",J.cfg.widgetFont,"")
    local width=math.max(340,J.cfg.widgetFont*28);w:SetWidth(width);w.text:SetWidth(width-24);w.progress:SetWidth(width-24)
    local lines={}
    if run then
        local b=J.Model.Summary(run)
        if J.cfg.widgetZone and not J.cfg.widgetMinimal then lines[#lines+1]=J.Text(run.meta.zone)end
        lines[#lines+1]=J.Duration(run.elapsed).." | "..U.Status(run)
        local goal=run.goal and run.goal.kind~="free" and J.cfg.widgetGoal
        w.progress:SetShown(goal)
        if goal then local value,left,fraction=J.Goals.Progress(run);w.progress:SetValue(fraction);w.progress:SetStatusBarColor(run.goal.reached and .2 or .65,run.goal.reached and .6 or .45,.15);lines[#lines+1]=J.Goals.Label(run.goal)..string.format(" %.0f %%",fraction*100).." | "..(run.goal.kind=="time"and J.Duration(left)or J.FormatNumber(left)).." "..J.L.remaining end
        if not J.cfg.widgetMinimal then
            for _,r in ipairs({{"widgetRaw","raw",b.raw},{"widgetLoot","loot",b.loot},{"widgetRepairs","repairs",b.repairKnown and -b.repairs or nil},{"widgetNet","net",b.net},{"widgetRate","perHour",b.perHour}})do
                if J.cfg[r[1]]then local label=J.L["widgetLabel_"..r[2]]or J.L[r[2]];lines[#lines+1]=label..": "..(r[2]=="repairs"and not b.repairKnown and J.L.repairUnknown or J.MoneyUI(r[3]))end
            end
        end
        U.Enable(w.pause,run.status=="running"or run.status=="paused");U.Enable(w.stop,run.status~="stopped")
        w.pause.label:SetText(run.status=="paused"and J.L.resume or J.L.pause);w.stop.label:SetText(run.finishRequested and J.L.finishLootShort or J.L.stop)
    else lines={J.L.noSession};w.progress:Hide();U.Enable(w.pause,false);U.Enable(w.stop,false)end
    w.text:SetText(table.concat(lines,"\n"))
    local textHeight=#lines*(J.cfg.widgetFont+5);w.text:SetHeight(textHeight);w.text:SetJustifyV("TOP")
    local extra=0;local d=J.Durability;local cache=d.cache or {};local slots=cache.slots or {}
    for _,spec in ipairs({{"overall","widgetDurability","durabilityOverall"},{"mainHand","widgetMainHand","durabilityMainHand",16},{"offHand","widgetOffHand","durabilityOffHand",17}})do
        local row=w.durabilityRows[spec[1]];local show=J.cfg[spec[2]];row:SetShown(show)
        if show then
            local item=spec[4] and (slots[spec[4]] or {kind="unknown"}) or nil
            local percent=cache.minimum;if spec[4] then percent=item.percent end
            local _,r,g,b=d.Band(percent)
            row:ClearAllPoints();row:SetPoint("TOPLEFT",w,"TOPLEFT",12,-39-textHeight-extra);row:SetSize(width-24,J.cfg.widgetFont+8)
            row.label:SetFont("Fonts\\FRIZQT__.TTF",J.cfg.widgetFont,"");row.label:SetText(J.L[spec[3]]);row.label:SetWidth((width-24)*.46)
            row.value:SetFont("Fonts\\FRIZQT__.TTF",J.cfg.widgetFont,"");row.value:SetWidth((width-24)*.54)
            row.value:SetText(spec[4] and d.ValueText(item) or d.AverageText().." / "..d.ValueText());row.value:SetTextColor(r,g,b)
            row.bar:SetSize(width-24,8);row.bar:SetShown(J.cfg.widgetDurabilityBar and percent~=nil);row.bar:SetValue(percent or 0);row.bar:SetStatusBarColor(r,g,b)
            extra=extra+4+J.cfg.widgetFont+8+(row.bar:IsShown() and 12 or 0)
        elseif d.tooltipOwner==row then d.tooltipOwner=nil;if GameTooltip then GameTooltip:Hide()end end
    end
    w:SetHeight(math.max(125,35+textHeight+extra+(w.progress:IsShown() and 66 or 48)))
end
function U.UpdateMinimap()
    if not U.minimap then return end
    local angle=(J.cfg.minimapAngle or 210)*math.pi/180
    local width=Minimap and Minimap.GetWidth and Minimap:GetWidth()or 140
    local radius=math.min(180,math.max(40,(tonumber(width)or 140)/2+8))
    U.minimap:ClearAllPoints();U.minimap:SetPoint("CENTER",Minimap,"CENTER",math.cos(angle)*radius,math.sin(angle)*radius)
end
function U.CreateMinimap()
    if not Minimap then return end
    local b=CreateFrame("Button",nil,Minimap);U.minimap=b;b:SetSize(32,32);b:SetFrameStrata("MEDIUM")
    local icon=b:CreateTexture(nil,"ARTWORK");icon:SetSize(20,20);icon:SetPoint("CENTER");icon:SetTexture("Interface\\Icons\\INV_Misc_Coin_01");icon:SetTexCoord(.08,.92,.08,.92)
    if b.CreateMaskTexture and icon.AddMaskTexture then local mask=b:CreateMaskTexture();if mask then mask:SetAllPoints(icon);mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask");icon:AddMaskTexture(mask)end end
    local border=b:CreateTexture(nil,"OVERLAY");border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder");border:SetSize(54,54);border:SetPoint("TOPLEFT",0,0)
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp");b:RegisterForDrag("LeftButton")
    b:SetScript("OnClick",function(_,which)if which=="RightButton"then U.More(true)elseif U.main:IsShown()then U.main:Hide();U.WidgetRefresh()else J.view=nil;U.Show()end end)
    b:SetScript("OnDragStart",function(self)
        self:SetScript("OnUpdate",function()
            local x,y=J.Call("GetCursorPosition");x,y=J.Number(x),J.Number(y)
            if not x or not y or not Minimap.GetCenter then return end
            local mx,my=Minimap:GetCenter();local scale=J.Number(J.Call("UIParent.GetEffectiveScale",UIParent))or 1
            local atan2=math.atan2 or function(a,b)
                if b>0 then return math.atan(a/b)elseif b<0 then return math.atan(a/b)+(a>=0 and math.pi or -math.pi)elseif a>0 then return math.pi/2 elseif a<0 then return -math.pi/2 end;return 0
            end
            J.cfg.minimapAngle=(atan2(y/scale-my,x/scale-mx)*180/math.pi)%360;U.UpdateMinimap()
        end)
    end)
    b:SetScript("OnDragStop",function(self)self:SetScript("OnUpdate",nil);U.UpdateMinimap()end)
    b:SetScript("OnEnter",function()GameTooltip:SetOwner(b,"ANCHOR_LEFT");GameTooltip:SetText(J.displayName);GameTooltip:AddLine(J.L.minimapHelp,1,1,1,true);GameTooltip:Show()end);b:SetScript("OnLeave",function()GameTooltip:Hide()end)
    U.UpdateMinimap()
end
function U.Popup(field,title,width,height)
    if J.InCombat()then J.Print(J.L.combatBlocked);return nil end
    if not U[field]then
        local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate");f:SetSize(width,height);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");panel(f);f:EnableMouse(true);f:SetMovable(true);f:RegisterForDrag("LeftButton");f:SetScript("OnDragStart",f.StartMoving);f:SetScript("OnDragStop",f.StopMovingOrSizing)
        f.title=font(f,17);f.title:SetPoint("TOPLEFT",18,-16)
        f.close=button(f,"X",25,function()f:Hide()end);f.close:SetPoint("TOPRIGHT",-12,-12);U[field]=f
    end
    local f=U[field];f.title:SetText(title);f:Show();return f
end
function U.NewRunDialog()
    local f=U.Popup("goalDialog",J.L.goalConfig,510,420);if not f then return end
    if not f.ready then
        f.kind=J.cfg.goalDefault or "free";f.action=J.cfg.goalAction or "manual";f.savePrevious=true
        f.kindButton=button(f,"",460,function()
            local kinds={"free","time","raw","net","item","runs"};local index=0;for i,v in ipairs(kinds)do if f.kind==v then index=i end end;f.kind=kinds[index%#kinds+1];f:Refresh()
        end);f.kindButton:SetPoint("TOPLEFT",22,-55)
        f.targetLabel=font(f,12);f.targetLabel:SetPoint("TOPLEFT",22,-98)
        f.target=edit(f,180);f.target:SetPoint("TOPLEFT",260,-92);f.target:SetText(tostring(J.cfg.goalTarget or 60))
        f.itemLabel=font(f,11);f.itemLabel:SetPoint("TOPLEFT",22,-137);f.itemLabel:SetText(J.L.itemDrop)
        f.item=edit(f,440);f.item:SetPoint("TOPLEFT",27,-154);f.item:SetText(J.cfg.goalItemLink or "")
        f.item:SetScript("OnEditFocusGained",function(self)U.linkTarget=self end);f.item:SetScript("OnEditFocusLost",function(self)if U.linkTarget==self then U.linkTarget=nil end end);f.item:SetScript("OnReceiveDrag",function(self)U.DropItem(self)end)
        f.presets={};for i,minutes in ipairs({10,15,20,30,45,60,90,120})do local duration=minutes;local b=button(f,tostring(minutes),102,function()f.target:SetText(tostring(duration))end);b:SetPoint("TOPLEFT",22+((i-1)%4)*118,-137-math.floor((i-1)/4)*34);f.presets[i]=b end
        f.behaviour=button(f,"",460,function()local actions={"manual","notify","finish","save"};local index=1;for i,v in ipairs(actions)do if f.action==v then index=i end end;f.action=actions[index%#actions+1];f:Refresh()end);f.behaviour:SetPoint("TOPLEFT",22,-224)
        f.previous=button(f,"",460,function()f.savePrevious=not f.savePrevious;f:Refresh()end);f.previous:SetPoint("TOPLEFT",22,-263)
        f.info=font(f,11);f.info:SetPoint("TOPLEFT",22,-307);f.info:SetWidth(462);f.info:SetText(J.L.goalSafety)
        f.start=button(f,J.L.start,140,function()U.StartConfigured()end);f.start:SetPoint("BOTTOMRIGHT",-22,18)
        f.ready=true
        function f:Refresh()
            self.kindButton.label:SetText(J.L["goal_"..self.kind]);self.targetLabel:SetText(self.kind=="time"and J.L.goalMinutes or(self.kind=="raw"or self.kind=="net")and J.L.goalGold or J.L.goalCount)
            self.target:SetShown(self.kind~="free");self.targetLabel:SetShown(self.kind~="free")
            self.item:SetShown(self.kind=="item");self.itemLabel:SetShown(self.kind=="item")
            for _,b in ipairs(self.presets)do b:SetShown(self.kind=="time")end
            self.behaviour.label:SetText(J.L[({manual="goalManual",notify="goalNotify",finish="goalFinish",save="goalSave"})[self.action]])
            self.previous.label:SetText(self.savePrevious and J.L.previousSave or J.L.previousDiscard);self.previous:SetShown(J.Sessions.Active()~=nil)
            self.start.label:SetText(J.L.start);self.info:SetText(J.L.goalSafety)
        end
    end
    f:Refresh()
end
function U.StartConfigured()
    local f=U.goalDialog;if not f or J.InCombat()then return false end
    local n=tonumber((f.target:GetText():gsub(",",".")))or 0
    if f.kind=="time"then n=n*60 elseif f.kind=="raw"or f.kind=="net"then n=n*10000 end
    local item=f.item:GetText();local id=tonumber(item);local goal=J.Goals.New(f.kind,J.Copper(n),id or item,f.action)
    if not goal then J.Print(J.L.invalidGoal);return false end
    if J.DE.pending then J.Print(J.L.capturePending);return false end
    if J.Sessions.Active()and f.savePrevious then J.Sessions.Save(true)end
    if not J.Sessions.Reset(true,goal)then return false end
    J.cfg.goalDefault=f.kind;J.cfg.goalTarget=tonumber((f.target:GetText():gsub(",",".")))or 60;J.cfg.goalItemLink=item;J.cfg.goalAction=f.action
    J.char.recentGoals=J.char.recentGoals or {};table.insert(J.char.recentGoals,1,J.Copy(goal));if #J.char.recentGoals>5 then table.remove(J.char.recentGoals)end
    f:Hide();U.tab="overview";U.Show();return true
end
function U.More(fromMinimap)
    local f=U.Popup("moreDialog",J.L.more,340,270);if not f then return end
    if not f.ready then
        local actions={{"save",function()J.Sessions.Save(true);J.Print(J.L.saved)end},{"export",function()U.TextWindow(J.Export.Report(U.Session(),"markdown",U.anonymous))end},{"reset",U.NewRunDialog},{"widget",function()J.cfg.widget=not J.cfg.widget;U.WidgetRefresh()end},{"settings",function()U.Show("settings")end}}
        f.buttons={};for i,entry in ipairs(actions)do local key,fn=entry[1],entry[2];local b=button(f,"",294,function()f:Hide();fn()end);b:SetPoint("TOPLEFT",22,-52-(i-1)*38);b.key=key;f.buttons[i]=b end;f.ready=true
    end
    for _,b in ipairs(f.buttons)do b.label:SetText(b.key=="widget"and(J.cfg.widget and J.L.widgetHide or J.L.widgetShow)or J.L[b.key]);U.Enable(b,b.key~="save"and b.key~="export"or U.Session()~=nil)end
end
function U.RepairDialog()
    local f=U.Popup("repairDialog",J.L.repairAssign,520,340);if not f then return end
    if not f.ready then
        f.index=1;f.proposalIndex=0;f.guild=false
        f.runButton=button(f,"",470,function()f.index=f.index%math.max(1,#f.runs)+1;f:Refresh()end);f.runButton:SetPoint("TOPLEFT",22,-55)
        f.proposalButton=button(f,"",470,function()
            f.proposalIndex=f.proposalIndex%math.max(1,#f.proposals)+1;local proposal=f.proposals[f.proposalIndex]
            if proposal then f.proposal=proposal;f.amount:SetText(tostring(proposal.copper));f.guild=proposal.guild else f.proposal=nil end;f:Refresh()
        end);f.proposalButton:SetPoint("TOPLEFT",22,-96)
        f.amountLabel=font(f,12);f.amountLabel:SetPoint("TOPLEFT",22,-142)
        f.amount=edit(f,180);f.amount:SetPoint("TOPLEFT",280,-135);f.amount:SetText("")
        f.funding=button(f,"",220,function()f.guild=not f.guild;f.proposal=nil;f:Refresh()end);f.funding:SetPoint("TOPLEFT",22,-181)
        f.manual=button(f,J.L.manual,220,function()f.proposal=nil;f:Refresh()end);f.manual:SetPoint("TOPRIGHT",-22,-181)
        f.info=font(f,11);f.info:SetPoint("TOPLEFT",22,-228);f.info:SetWidth(470)
        f.confirm=button(f,J.L.apply,150,function()
            local run=f.runs[f.index];local n=tonumber(f.amount:GetText())
            if run and n and J.Repairs.Assign(run.id,n,f.guild,f.proposal and f.proposal.id)then f:Hide();U.Refresh()else J.Print(J.L.invalid)end
        end);f.confirm:SetPoint("BOTTOMRIGHT",-22,18)
        f.ready=true
        function f:Refresh()
            local run=self.runs[self.index];self.runButton.label:SetText(run and J.Date(run.started).." | "..J.Text(run.meta.zone)or J.L.noSession)
            self.proposalButton.label:SetText(self.proposal and J.Money(self.proposal.copper)or J.L.repairProposals)
            self.funding.label:SetText(self.guild and J.L.guildCost or J.L.personalCost);self.info:SetText(J.L.repairExplain);self.amountLabel:SetText(J.L.repairCopper)
        end
    end
    local seen={};f.runs={};local active=J.Sessions.Active()
    if active then f.runs[#f.runs+1]=active;seen[active.id]=true end
    for _,run in ipairs(J.char.history)do if not seen[run.id]then f.runs[#f.runs+1]=run end end
    f.proposals={};for _,proposal in ipairs(J.char.repairProposals or {})do if not proposal.assigned then f.proposals[#f.proposals+1]=proposal end end
    f.index=math.min(f.index,math.max(1,#f.runs));f:Refresh()
end
function U.Toast(text,kind)
    if not U.toast then local f=CreateFrame("Frame",nil,UIParent);f:SetSize(430,32);f:SetPoint("TOP",UIParent,"TOP",0,-80);f:EnableMouse(false);f.text=font(f,13);f.text:SetAllPoints();f.text:SetJustifyH("CENTER");U.toast=f end
    local f=U.toast;f:SetHeight(kind=="durability" and 82 or 32);f.text:SetWordWrap(true);f.text:SetText(text);f:Show();U.toastSerial=(U.toastSerial or 0)+1;local serial=U.toastSerial
    J.Call("C_Timer.After",4,function()if U.toastSerial==serial then f:Hide()end end)
end
function U.AHButton()
    local parent=AuctionHouseFrame or AuctionFrame
    if not parent or not J.cfg.scanButton or not J.cfg.scanner then return end
    if not U.ahButton then U.ahButton=button(parent,J.displayName,130,function()U.Show("prices")end);U.ahButton:SetPoint("TOPRIGHT",parent,"TOPRIGHT",-45,24)end
    U.ahButton.tooltip=J.L.scan;U.ahButton:Show()
end
