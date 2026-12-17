local _,J=...
local U=J.UI
U.projectLinks={
    {label="Website",url="https://www.dennishilk.com"},
    {label="GitHub",url="https://github.com/dennishilk"},
    {label="YouTube",url="https://www.youtube.com/@dennishilk"},
    {label="Support",url="https://buymeacoffee.com/dennishilk"},
}
function U.About()
    local f=U.aboutCard
    if not f then
        f=CreateFrame("Frame",nil,U.content,"BackdropTemplate");U.Style(f);U.aboutCard=f
        f.avatarFrame=CreateFrame("Frame",nil,f,"BackdropTemplate");U.Style(f.avatarFrame)
        f.portrait=f.avatarFrame:CreateTexture(nil,"ARTWORK");f.portrait:SetTexture("Interface\\AddOns\\JustOneFarm\\Assets\\DeveloperAvatar.tga");f.portrait:SetPoint("TOPLEFT",3,-3);f.portrait:SetPoint("BOTTOMRIGHT",-3,3)
        f.title=U.Font(f,20);f.claim=U.Font(f,11);f.name=U.Font(f,17);f.bio=U.Font(f,11);f.bio:SetTextColor(.76,.73,.66)
        f.faction=U.Font(f,12);f.faction:SetTextColor(.84,.39,.28)
        f.description=U.Font(f,11);f.privacy=U.Font(f,10);f.privacy:SetTextColor(.68,.73,.65)
        f.links={}
        for i,link in ipairs(U.projectLinks) do
            local url=link.url
            f.links[i]=U.Button(f,"",300,function()U.TextWindow(url,J.L.copyURL)end)
            f.links[i].label:ClearAllPoints();f.links[i].label:SetPoint("LEFT",12,0);f.links[i].label:SetJustifyH("LEFT")
        end
    end
    f:ClearAllPoints();f:SetPoint("TOPLEFT",0,U.y);f:SetWidth(U.width);f:Show()
    local function text(field,value,left,top,width)
        field:ClearAllPoints();field:SetPoint("TOPLEFT",left,-top);field:SetWidth(width or U.width-left-14);field:SetText(value)
        return top+field:GetStringHeight()
    end
    text(f.title,J.displayName,14,12);text(f.claim,"Farm smarter, not harder.",14,38)
    local size=U.width<500 and 88 or 100
    f.avatarFrame:ClearAllPoints();f.avatarFrame:SetPoint("TOPLEFT",14,-62);f.avatarFrame:SetSize(size,size)
    local left=size+28;local y=text(f.name,"Dennis Hilk (nebu)",left,62)+7
    y=text(f.bio,J.L.aboutDeveloper.."\nWoW Forever · EU Normal PvE\n"..J.L.character..": Dennis Hilk\n"..J.L.guild..": Ostfriesen Raid",left,y)+7
    y=text(f.faction,J.L.aboutHorde,left,y)+10
    local linksTop=math.max(62+size+12,y)
    y=linksTop
    for i,link in ipairs(U.projectLinks) do
        local b=f.links[i];b:ClearAllPoints();b:SetPoint("TOPLEFT",14,-y);b:SetWidth(U.width-28)
        b.label:SetWidth(U.width-52);b.label:SetText((i==4 and J.L.support or link.label).."  ·  "..link.url);b.tooltip=J.L.copyURL
        b.label:SetTextColor(i==1 and .88 or i==3 and .86 or .77,i==2 and .80 or .66,i==3 and .57 or .44)
        local height=math.max(25,b.label:GetStringHeight()+8);b:SetHeight(height);y=y+height+3
    end
    y=text(f.description,J.L.aboutDescription,14,y+9)+10
    y=text(f.privacy,J.L.aboutPrivacyCompact,14,y)+14
    f:SetHeight(y);U.y=U.y-y
end
function U.DETableDialog()
    local f=U.Popup("deTableDialog",J.L.deTableImport,660,490);if not f then return end
    if not f.ready then
        f.help=U.Font(f,12);f.help:SetPoint("TOPLEFT",18,-50);f.help:SetWidth(610)
        local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate");scroll:SetPoint("TOPLEFT",20,-140);scroll:SetPoint("BOTTOMRIGHT",-40,72)
        f.edit=CreateFrame("EditBox",nil,scroll);f.edit:SetMultiLine(true);f.edit:SetFontObject(ChatFontNormal);f.edit:SetAutoFocus(false);f.edit:SetWidth(590);f.edit:SetMaxLetters(12000);scroll:SetScrollChild(f.edit)
        f.edit:SetScript("OnEscapePressed",function()f:Hide()end)
        f.result=U.Font(f,11);f.result:SetPoint("BOTTOMLEFT",18,50);f.result:SetWidth(610)
        f.apply=U.Button(f,"",180,function()
            if J.DEData.Import(f.edit:GetText()) then f.result:SetText(J.L.deTableSaved);U.Refresh() else f.result:SetText(J.L.deTableInvalid) end
        end);f.apply:SetPoint("BOTTOMRIGHT",-18,14);f.ready=true
    end
    f.help:SetText(J.L.deImportHelp);f.apply.label:SetText(J.L.apply);f.result:SetText("")
    f.edit:SetText("");f.edit:SetFocus()
end
