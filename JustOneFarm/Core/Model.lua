local _, J = ...
local M = {}; J.Model = M
function M.New(id, at, meta)
    return {id=id, started=at, status="running", elapsed=0, combatSeconds=0, meta=meta or {},
      lots={}, ledger={}, wallet={}, damage={}, healing={}, defensive={}, segments={}, notes="", flags={},
      repairs={actual=0, estimated=nil, guild=0,assigned=false}, consumables=0, costs=0, bosses=0, deaths=0, coverage={}}
end
function M.Ledger(s, kind, copper, extra)
    local entry = {kind=kind,copper=J.Copper(copper) or 0,at=J.Epoch(),details=extra}
    s.ledger[#s.ledger+1]=entry
    if #s.ledger>2000 then table.remove(s.ledger,1);s.flags.ledgerTruncated=true end
end
function M.Acquire(s, key, count, info, origin)
    assert(type(key)=="string" and count>0 and count==math.floor(count))
    local l=s.lots[key]
    if not l then
        local size=0;for _ in pairs(s.lots) do size=size+1 end
        if size>=1000 then s.flags.itemLimit=true;return nil end
        if info.bindType==1 or info.bindType==4 then info.bound=true end
        l={key=key,link=info.link or key,name=info.name or key,icon=info.icon,quality=info.quality,
          vendor=info.vendor,price=J.Copy(info.price),bound=info.bound,bindType=info.bindType,equip=info.equip,disenchant=J.Copy(info.disenchant),held=0,quarantine=0,received=0,external=0,sold=0,converted=0,source=info.source or "unknown"}
        s.lots[key]=l
    end
    if origin=="external" then l.external=l.external+count else l.held=l.held+count;l.received=l.received+count end
    return l
end
function M.Outflow(s,key,count)
    local l=s.lots[key]; if not l then return 0 end
    local n=math.min(l.held,count);l.held=l.held-n;l.quarantine=l.quarantine+n
    if n>0 then s.flags.outflow=true end
    return n
end
function M.Available(l) return l and l.held+l.quarantine or 0 end
function M.Take(s,key,n)
    local l=s.lots[key];if not l or n<=0 or n~=math.floor(n) or M.Available(l)<n then return nil end
    local q=math.min(n,l.quarantine);l.quarantine=l.quarantine-q;l.held=l.held-(n-q);return l
end
function M.Sell(s,key,n,copper)
    copper=J.Copper(copper); if not copper or copper<0 then return false end
    local l=M.Take(s,key,n);if not l then return false end
    l.sold=l.sold+n;M.Ledger(s,"sale",copper,{key=key,count=n});return true
end
function M.Return(s,key,n)
    local l=s.lots[key];if not l or n<=0 or n~=math.floor(n) or l.quarantine<n then return false end
    l.quarantine=l.quarantine-n;l.held=l.held+n;return true
end
function M.Convert(s,key,n,materials,external)
    if not external then local l=M.Take(s,key,n);if not l then return false end;l.converted=l.converted+n end
    for _,r in ipairs(materials) do M.Acquire(s,r.key,r.count,r.info,external and "external" or "farm") end
    M.Ledger(s,"disenchant",0,{key=key,external=external,materials=J.Copy(materials)});return true
end
function M.Consume(s,key,n)
    local l=s.lots[key];if not l then return false end
    local value=not l.bound and l.price and l.price.copper or l.vendor
    if value==nil then return false end
    l=M.Take(s,key,n);if not l then return false end
    l.consumed=(l.consumed or 0)+n
    s.farmConsumption=(s.farmConsumption or 0)+value*n
    M.Ledger(s,"farmConsumption",value*n,{key=key,count=n});return true
end
function M.Repair(s,copper,guild)
    copper=J.Copper(copper);if not copper or copper<0 then return false end
    if guild then s.repairs.guild=s.repairs.guild+copper else s.repairs.actual=s.repairs.actual+copper end
    s.repairs.estimated=nil;s.repairs.assigned=true;M.Ledger(s,guild and "guildRepair" or "repair",-copper);return true
end
function M.Summary(s)
    local b={raw=0,sales=0,vendor=0,ah=0,fees=0,missing=0,stale=0,quarantine=0,external=0,dePotential=0,deItems=0}
    for _,e in ipairs(s.ledger) do
        if e.kind=="raw" then b.raw=b.raw+e.copper elseif e.kind=="sale" then b.sales=b.sales+e.copper end
    end
    -- Totals survive bounded ledger retention via aggregate counters set by Ledger.
    if s.totals then b.raw=s.totals.raw or 0;b.sales=s.totals.sale or 0 end
    for _,l in pairs(s.lots) do
        b.quarantine=b.quarantine+l.quarantine;b.external=b.external+l.external
        if l.held>0 then
            if l.disenchant and l.disenchant.copper then b.dePotential=b.dePotential+l.disenchant.copper*l.held;b.deItems=b.deItems+l.held end
            local v=l.vendor;local p=not l.bound and l.price and l.price.copper
            if p and (not v or p>v) then
                b.ah=b.ah+p*l.held;b.fees=b.fees+math.floor(p*l.held*(s.feeBps or 0)/10000+0.5)
                if l.price.stale then b.stale=b.stale+l.held end
            elseif v~=nil then b.vendor=b.vendor+v*l.held
            else b.missing=b.missing+l.held end
        end
    end
    b.repairKnown=s.repairs.assigned==true or s.repairs.actual>0 or s.repairs.guild>0
    b.repairs=s.repairs.actual+(s.repairs.estimated or 0)
    b.consumables=(s.consumables or 0)+(s.farmConsumption or 0);b.costs=s.costs or 0
    b.gross=b.raw+b.sales+b.vendor+b.ah+(s.farmConsumption or 0)
    b.loot=b.vendor+b.ah
    b.uncertain=not b.repairKnown or b.missing>0 or b.quarantine>0
    b.net=b.gross-b.repairs-b.consumables-b.costs-b.fees
    b.realized=b.raw+b.sales-s.repairs.actual-(s.consumables or 0)-b.costs
    b.perHour=s.elapsed>0 and math.floor(b.net*3600/s.elapsed+0.5) or nil
    return b
end
-- Snapshot replacement: updates to the same segment never add the same data twice.
function M.Segment(s,key,kind,rows,duration)
    if not s.segments[key] then
        local count=0;for _ in pairs(s.segments) do count=count+1 end
        if count>=500 then s.flags.segmentLimit=true;return false end
    end
    s.segments[key]=s.segments[key] or {}
    local old=s.segments[key][kind];local target=s[kind] or {}
    if old then for id,value in pairs(old.rows) do
        local nextValue=(target[id] or 0)-value;target[id]=nextValue~=0 and nextValue or nil
    end end
    for id,value in pairs(rows) do target[id]=(target[id] or 0)+value end
    s.segments[key][kind]={rows=J.Copy(rows),duration=duration}
    s[kind]=target;s.coverage[kind]=true
end
local ledger=M.Ledger
function M.Ledger(s,kind,copper,extra)
    s.totals=s.totals or {};s.totals[kind]=(s.totals[kind] or 0)+(J.Copper(copper) or 0)
    ledger(s,kind,copper,extra)
end
