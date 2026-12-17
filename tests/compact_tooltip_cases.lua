local T=...;local J,test,eq=T.J,T.test,T.eq
local function patch(t,k,v,fn)local old=t[k];t[k]=v;local ok,why=pcall(fn);t[k]=old;assert(ok,why)end
local function tooltip()
    local f=T.obj();f.rows={};f.lines={};f.GetItem=function()return 'Test',T.link end
    f.AddLine=function(self,text)self.lines[#self.lines+1]=text end
    f.AddDoubleLine=function(self,label,value)self.rows[#self.rows+1]={label,value}end
    return f
end
test('compact: old saved detail switches do not expand default tooltip',function()
    JustOneFarmDB={schema=2,settings={tooltipStack=true,tooltipSource=true,tooltipAge=true,tooltipScan=true,tooltipExtended=true,tooltipExpected=true}}
    assert(J.InitDB());eq(J.cfg.tooltipDetails,false);J.Prices.Set(T.link,298)
    local f=tooltip();J.AddItemTooltip(f,{stackCount=20});eq(#f.rows,2);eq(f.rows[1][1],J.L.vendorSource);eq(f.rows[2][1],J.L.tooltipAuction)
end)
test('compact: prices are per item, not silently multiplied by stack size',function()
    T.db();J.Prices.Set(T.link,298)
    patch(C_Item,'GetItemInfo',function(link)return 'Food',link,1,1,1,'','','','','',5,0 end,function()
        local f=tooltip();J.AddItemTooltip(f,{stackCount=20});eq(#f.rows,2);eq(f.rows[1][2],J.TooltipMoney(5));eq(f.rows[2][2],J.TooltipMoney(298));eq(#f.lines,1)
    end)
end)
test('compact: coin symbols work without a native coin formatting function',function()
    T.db();patch(_G,'GetCoinTextureString',nil,function()
        local value=J.TooltipMoney(123456);assert(value:find('12|TInterface\\MoneyFrame\\UI-GoldIcon',1,true));assert(value:find('34|TInterface\\MoneyFrame\\UI-SilverIcon',1,true));assert(value:find('56|TInterface\\MoneyFrame\\UI-CopperIcon',1,true));assert(not value:find('00g',1,true))
    end)
end)
test('compact: zero coin denominations are omitted',function()
    T.db();local value=J.TooltipMoney(298);assert(not value:find('GoldIcon',1,true));assert(value:find('SilverIcon',1,true));assert(value:find('CopperIcon',1,true));eq(J.TooltipMoney(10000),'1|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:2:0|t')
end)
test('compact: known zero remains different from unknown or invalid money',function()
    T.db();assert(J.TooltipMoney(0):find('0|T',1,true));eq(J.TooltipMoney(nil),J.L.unknown);eq(J.TooltipMoney(math.huge),J.L.unknown);eq(J.TooltipMoney(T.secret),J.L.unknown)
end)
test('compact: DE materials stay visible without expected value or recommendation rows',function()
    T.db();J.cfg.tooltipExtended=true;J.Prices.Set(T.link,298)
    patch(C_Item,'GetItemInfo',function(link)return 'Item',link,2,40,1,'','','','INVTYPE_CHEST',123,5,4 end,function()
        local f=tooltip();J.AddItemTooltip(f,{stackCount=20});assert(#f.rows>2);local material=false
        for _,row in ipairs(f.rows) do assert(row[1]~=J.L.expected);assert(row[1]~=J.L.bestUse);assert(row[1]~=J.L.source);if row[1]:find('%%') then material=true;eq(row[2],'') end end
        assert(material)
    end)
end)
test('compact: disabling materials hides the entire DE block in normal mode',function()
    T.db();J.cfg.tooltipDE=false;J.cfg.tooltipExpected=true
    patch(C_Item,'GetItemInfo',function(link)return 'Item',link,2,40,1,'','','','INVTYPE_CHEST',123,5,4 end,function()
        local f=tooltip();J.AddItemTooltip(f,{stackCount=1});eq(#f.rows,2);eq(#f.lines,1)
    end)
end)
test('compact: explicit detail mode still supports stack totals and source data',function()
    T.db();assert(J.SetOption('tooltipDetails',true));J.Prices.Set(T.link,298);local f=tooltip();J.AddItemTooltip(f,{stackCount=20})
    local found={};for _,row in ipairs(f.rows) do found[row[1]]=row[2] end
    eq(found[J.L.ahTotal],J.TooltipMoney(5960));assert(found[J.L.source]);assert(found[J.L.age]);assert(found[J.L.lastSuccess])
end)
test('compact: detail preference roundtrips without changing provider or history',function()
    T.db();J.char.history={T.run()};local previous=J.char.history[1];assert(J.SetOption('tooltipDetails',true));local text=J.Export.Settings();J.cfg.tooltipDetails=false;assert(J.Export.Import(text));eq(J.cfg.tooltipDetails,true);eq(J.char.history[1],previous);eq(J.cfg.priceSource,'auto')
end)
test('compact: DE and EN labels are brief and settings render in both modes',function()
    T.db();J.UI.Init();for _,language in ipairs({'deDE','enUS'}) do J.SetLocale(language);assert(J.L.tooltipDetails);assert(J.L.tooltipAuction);assert(J.L.tooltipBound)
        for _,details in ipairs({false,true}) do J.cfg.tooltipDetails=details;J.UI.settingSection='tooltip';J.UI.tab='settings';J.UI.Render() end
    end;J.SetLocale('deDE')
end)
