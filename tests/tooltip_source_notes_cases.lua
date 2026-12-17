local T=...;local J,test=T.J,T.test
local function patch(t,k,v,fn)local old=t[k];t[k]=v;local ok,why=pcall(fn);t[k]=old;assert(ok,why)end
for _,language in ipairs({'deDE','enUS'}) do
    for _,source in ipairs({'deBuiltin','deObserved','deReference'}) do
        for _,details in ipairs({false,true}) do
            test('source notes: '..language..' '..source..' details='..tostring(details)..' stays out of item tooltip',function()
                T.db();J.SetLocale(language);J.cfg.tooltipDetails=details;J.cfg.tooltipExtended=true
                local f=T.obj();local lines={};f.GetItem=function()return 'Test',T.link end
                f.AddLine=function(_,text)lines[#lines+1]=text end;f.AddDoubleLine=function(_,label,value)lines[#lines+1]=label..' '..value end
                patch(J.DE,'Estimate',function()return {source=source,complete=true,value=200,n=3,provenance='PROVENANCE_TEST_MARKER',materials={['item:10940']={chance=.75,min=1,max=2}}}end,function()
                    J.AddItemTooltip(f,{stackCount=1})
                end)
                local text=table.concat(lines,'\n')
                assert(text:find('75.0 %',1,true));assert(text:find('×1–2',1,true))
                assert(not text:find(J.L.deClassicEstimate,1,true));assert(not text:find(J.L.empirical,1,true));assert(not text:find(J.L.deReferenceCaveat,1,true));assert(not text:find('PROVENANCE_TEST_MARKER',1,true))
            end)
        end
    end
    test('source notes: '..language..' data basis and caveat remain visible in DE tab',function()
        T.db();J.SetLocale(language);J.UI.Init();J.UI.tab='disenchant';J.UI.Render()
        local card=J.UI.pool.note[1];assert(card.title:GetText()==J.L.deDataTitle)
        assert(card.body:GetText():find('Classic',1,true));assert(card.body:GetText():find('Forever',1,true));assert(card.body:GetText():find(language=='deDE' and 'Schätzungen' or 'estimates',1,true))
    end)
end
J.SetLocale('deDE')
