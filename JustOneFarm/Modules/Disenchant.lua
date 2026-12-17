local _, J = ...
local D={};J.DE=D
function D.Arm(link)
    if D.pending or not J.cfg.disenchant or J.InCombat() then return false end
    local eligibility=D.Eligibility(link);if eligibility=="deIneligible" then return false end
    local key=J.Prices.Key(link);local bags=J.Inventory.Snapshot()
    if not key or not bags or not bags[key] or bags[key]<1 then return false end
    local s=J.Sessions.Recording();if not s then return false end
    D.pending={key=key,link=link,before=bags[key],materials={},at=J.Now(),session=s.id};J.Print(J.L.deArmed);return true
end
function D.Material(key,link,count)
    local p=D.pending;if not p or J.Now()-p.at>120 then return end
    local r=p.materials[key];if not r then r={key=key,count=0,info=J.Prices.Info(link,"deSource")};r.info.price=J.Prices.Quote(link);p.materials[key]=r end
    r.count=r.count+count;J.Refresh()
end
function D.Cancel()
    local p=D.pending;local s=J.Sessions.Active()
    -- Unconfirmed materials remain visible, excluded from farm profit.
    if p and s and s.id==p.session then for key,r in pairs(p.materials) do J.Model.Acquire(s,key,r.count,r.info,"external") end;s.flags.unassignedDE=true end
    D.pending=nil
end
function D.Finish()
    local p=D.pending;local s=J.Sessions.Active();local bags=J.Inventory.Snapshot()
    if not p or not s or s.id~=p.session or not bags or not p.cast or J.Now()-p.at>120 or p.before-(bags[p.key] or 0)~=1 or not next(p.materials) then J.Print(J.L.deFailed);return false end
    local materials={};for _,r in pairs(p.materials) do materials[#materials+1]=r end
    local external=J.Model.Available(s.lots[p.key])<1
    if not J.Model.Convert(s,p.key,1,materials,external) then return false end
    -- Exact input-variant observations; outcomes preserve co-occurring materials.
    if J.cfg.observationsEnabled then
    local count=0;for _ in pairs(J.db.observations) do count=count+1 end
    if count<500 or J.db.observations[p.key] then
    J.db.observations[p.key]=J.db.observations[p.key] or {n=0,outcomes={},client=s.meta.client,build=s.meta.build}
    local obs=J.db.observations[p.key]
    local build=s.meta.build or "UNKNOWN"
    -- Keep older observations separate. Never pool different client builds.
    if obs.build~=build and (obs.build or #obs.outcomes>0) then
        local archived=obs.versions or {};local oldBuild=obs.build or "UNKNOWN"
        archived[oldBuild]={n=obs.n,outcomes=obs.outcomes,client=obs.client,build=obs.build}
        local count=0;for _ in pairs(archived) do count=count+1 end
        if count>2 then local oldest;for b in pairs(archived) do if b~=oldBuild and (not oldest or b<oldest) then oldest=b end end;if oldest then archived[oldest]=nil end end
        local previous=archived[build];archived[build]=nil
        obs=previous or {n=0,outcomes={},client=s.meta.client,build=build}
        obs.versions=archived;J.db.observations[p.key]=obs
    end
    obs.build=build;obs.n=obs.n+1
    local outcome={};for _,r in ipairs(materials) do outcome[r.key]=r.count end
    table.insert(obs.outcomes,outcome);if #obs.outcomes>500 then table.remove(obs.outcomes,1) end
    end
    end
    D.pending=nil;J.Inventory.deUntil=nil;J.tooltipCache={};J.Print(J.L.deSaved);J.Refresh();return true
end
function D.Analysis(key)
    local obs=J.db.observations[key];if not obs or #obs.outcomes==0 then return nil end
    local _,build=J.Call("GetBuildInfo");build=J.String(build)
    if not build or build~=obs.build then return nil end
    local stats,n={},#obs.outcomes
    for _,outcome in ipairs(obs.outcomes) do for material,qty in pairs(outcome) do
        local r=stats[material] or {hits=0,sum=0,min=qty,max=qty};stats[material]=r
        r.hits=r.hits+1;r.sum=r.sum+qty;r.min=math.min(r.min,qty);r.max=math.max(r.max,qty)
    end end
    local total,complete=0,true
    for material,r in pairs(stats) do
        r.chance=r.hits/n;r.meanQuantity=r.sum/r.hits;r.price=J.Prices.Quote(material)
        if r.price then total=total+r.sum*r.price.copper/n else complete=false end
        -- Wilson 95% interval: sampling uncertainty, not a game drop-table claim.
        local z=1.96;local p=r.chance;local den=1+z*z/n
        local center=(p+z*z/(2*n))/den;local margin=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/den
        r.low,r.high=center-margin,center+margin
    end
    total=J.Copper(total)
    return {n=n,lifetime=obs.n,materials=stats,value=total,complete=complete and total~=nil,source="deObserved"}
end
function D.Eligibility(link,info)
    local key=J.Prices.Key(link);if not key then return "deUnknownEligibility" end
    local obs=J.db.observations[key]
    if obs and obs.build==J.DEData.Build() and #obs.outcomes>0 then return "deConfirmed" end
    local row=J.cfg.deTableEnabled and J.db.deTables[key]
    if J.DEData.Valid(row,key) and row.build==J.DEData.Build() then return "deReferenceEligibility" end
    local id=J.Prices.ID(link)
    if id and J.DEBuiltin.noDisenchant[id] then return "deIneligible" end
    if id and J.DEBuiltin.ownLoot[id] then return "deSpecialUnknown" end
    info=info or J.Prices.Info(link)
    if not info.quality or not info.classID then return "deUnknownEligibility" end
    if info.quality<2 or info.quality>4 or (info.classID~=2 and info.classID~=4) then return "deIneligible" end
    -- Class/quality alone cannot establish exceptions, skill or a successful cast.
    return "deCandidate"
end
function D.Estimate(link,info)
    local key=J.Prices.Key(link);if not key then return nil end
    info=info or J.Prices.Info(link)
    local a=D.Analysis(key) or J.DEData.Analysis(key) or J.DEData.Builtin(link,info)
    if a then a.eligibility=D.Eligibility(link,info);return a end
    return {complete=false,eligibility=D.Eligibility(link,info),source="deNoData",materials={}}
end
function D.Snapshot(link,info)
    if not J.cfg.disenchant or J.InCombat() then return nil end
    local a=D.Estimate(link,info)
    if a and a.complete and a.value then return {copper=a.value,source=a.source,n=a.n,provenance=a.provenance,estimated=a.estimated,build=J.DEData.Build(),at=J.Epoch()} end
end
function D.Compare(info,quote,analysis,feeBps)
    local best
    local factor=1-(feeBps or J.cfg.feeBps)/10000
    local function consider(kind,value,estimated)
        if value~=nil and (not best or value>best.copper) then best={kind=kind,copper=value,estimated=estimated} end
    end
    consider("useVendor",info.vendor,false)
    if not info.bound and quote then consider("useAH",J.Copper(quote.copper*factor),true) end
    if analysis and analysis.complete and analysis.value then consider("useDE",J.Copper(analysis.value*factor),true) end
    return best
end
