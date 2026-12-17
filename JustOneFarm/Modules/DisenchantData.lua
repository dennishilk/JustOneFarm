local _,J=...
local T={};J.DEData=T
local function integer(text,maximum)
    local n=tonumber(text);if n and n==math.floor(n) and n>=1 and n<=maximum then return n end
end
function T.Build()
    local _,build=J.Call("GetBuildInfo");return J.String(build)
end
-- A small declarative format, never Lua code. Imports replace one exact variant atomically.
function T.Parse(text)
    if type(text)~="string" or #text>12000 or text:find("[%z\1-\8\11\12\14-\31]") then return nil end
    local lines={};for line in text:gmatch("[^\r\n]+") do if not line:match("^%s*$") then lines[#lines+1]=line end end
    if lines[1]~="JOFDE1" or #lines<5 or #lines>24 then return nil end
    local build=lines[2]:match("^build=([%w%.%_%-]+)$")
    local source=lines[3]:match("^source=(.+)$")
    local item=lines[4]:match("^item=(item:[%d:%-]+)$");local key=J.Prices.Key(item)
    if not build or #build>40 or build~=T.Build() or not source or #source>160 or source:find("[|<>]") or not key or key~=item or #key>512 or not integer(J.Prices.ID(key),10000000) then return nil end
    local row={build=build,source=source,key=key,outcomes={},at=J.Epoch(),total=0}
    for i=5,#lines do
        local weight,body=lines[i]:match("^(%d+)|(.+)$");weight=integer(weight,100000)
        if not weight then return nil end
        local materials,count={},0
        for token in (body..","):gmatch("(.-),") do
            local material,qty=token:match("^(item:[%d:%-]+)=(%d+)$");qty=integer(qty,1000)
            local canonical=J.Prices.Key(material)
            if not canonical or canonical~=material or #canonical>512 or not integer(J.Prices.ID(canonical),10000000) or canonical==key or not qty or materials[canonical] then return nil end
            count=count+1;if count>8 then return nil end;materials[canonical]=qty
        end
        if count==0 then return nil end
        row.outcomes[#row.outcomes+1]={weight=weight,materials=materials};row.total=row.total+weight
    end
    return T.Valid(row,key) and row or nil
end
function T.Import(text)
    if J.InCombat() or J.DE.pending then return false end
    local row=T.Parse(text);if not row then return false end
    local count=0;for _ in pairs(J.db.deTables) do count=count+1 end
    if count>=200 and not J.db.deTables[row.key] then return false end
    J.db.deTables[row.key]=row;J.tooltipCache={};J.Refresh();return true
end
function T.Export(key)
    local row=J.db.deTables[key];if not T.Valid(row,key) then return nil end
    local out={"JOFDE1","build="..row.build,"source="..row.source,"item="..key}
    for _,outcome in ipairs(row.outcomes) do
        local materials={};for material in pairs(outcome.materials) do materials[#materials+1]=material end;table.sort(materials)
        for i,material in ipairs(materials) do materials[i]=material.."="..outcome.materials[material] end
        out[#out+1]=outcome.weight.."|"..table.concat(materials,",")
    end
    return table.concat(out,"\n")
end
function T.Valid(row,key)
    if type(row)~="table" or type(key)~="string" or #key>512 or J.Prices.Key(key)~=key or not integer(J.Prices.ID(key),10000000) or row.key~=key or type(row.build)~="string" or #row.build>40 or not row.build:match("^[%w%.%_%-]+$") or type(row.source)~="string" or not row.source:find("%S") or #row.source>160 or row.source:find("[%c|<>]") or type(row.outcomes)~="table" or #row.outcomes<1 or #row.outcomes>20 then return false end
    for _,outcome in ipairs(row.outcomes) do
        if type(outcome)~="table" or type(outcome.weight)~="number" or not integer(outcome.weight,100000) or type(outcome.materials)~="table" then return false end
        local count=0;for material,qty in pairs(outcome.materials) do
            if type(material)~="string" or #material>512 or not integer(J.Prices.ID(material),10000000) or J.Prices.Key(material)~=material or material==key or type(qty)~="number" or not integer(qty,1000) then return false end
            count=count+1;if count>8 then return false end
        end
        if count==0 then return false end
    end
    return true
end
function T.Analysis(key)
    if not J.cfg.deTableEnabled then return nil end
    local row=J.db.deTables[key];if not T.Valid(row,key) or row.build~=T.Build() then return nil end
    local stats,total={},0
    for _,outcome in ipairs(row.outcomes) do
        total=total+outcome.weight
        for material,qty in pairs(outcome.materials) do
            local r=stats[material] or {hits=0,sum=0,min=qty,max=qty};stats[material]=r
            r.hits=r.hits+outcome.weight;r.sum=r.sum+qty*outcome.weight;r.min=math.min(r.min,qty);r.max=math.max(r.max,qty)
        end
    end
    local value,complete=0,true
    for material,r in pairs(stats) do
        r.chance=r.hits/total;r.meanQuantity=r.sum/r.hits;r.price=J.Prices.Quote(material)
        if r.price then value=value+r.sum*r.price.copper/total else complete=false end
    end
    value=J.Copper(value)
    return {materials=stats,value=value,complete=complete and value~=nil,source="deReference",provenance=row.source,build=row.build}
end
function T.Builtin(link,info)
    local id=J.Prices.ID(link);local data=J.DEBuiltin
    if not id or not info or data.noDisenchant[id] or data.ownLoot[id] then return nil end
    local rows=data.tables[info.classID];rows=rows and rows[info.quality]
    if not rows or not info.level then return nil end
    local bracket
    for _,row in ipairs(rows) do if info.level>=row[1] and info.level<=row[2] then bracket=row;break end end
    if not bracket then return nil end
    local materials,total,complete={},0,true
    for i=3,#bracket do
        local r=bracket[i];local key="item:"..r[4];local price=J.Prices.Quote(key)
        local mean=(r[2]+r[3])/2
        materials[key]={chance=r[1]/100,min=r[2],max=r[3],meanQuantity=mean,price=price}
        if price then total=total+r[1]/100*mean*price.copper else complete=false end
    end
    total=J.Copper(total)
    return {materials=materials,value=total,complete=complete and total~=nil,source="deBuiltin",estimated=true,eligibility="deCandidate",provenance="DisenchantForever / Classic reference",revision="97276233877110f4c6022e8ff9fb8b5e2efc0d1f"}
end
