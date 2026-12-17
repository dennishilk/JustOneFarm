local _,J=...
local R={};J.Repairs=R
function R.Quote()
    if not R.merchant then return nil end
    return J.Number(J.Call("GetRepairAllCost"))
end
function R.Observe()
    local money=J.Number(J.Call("GetMoney"));local quote=R.Quote();local c=R.candidate
    if c and J.Now()-c.started<=10 and quote~=nil then
        local paid=c.beforeQuote-quote
        local personal=money and c.beforeMoney and c.beforeMoney-money
        if paid>0 and (c.guild and personal==0 or not c.guild and personal==paid) then
            J.char.repairProposals=J.char.repairProposals or {}
            c.copper=paid;c.observed=true;c.at=J.Epoch();c.reason=c.guild and "guild_request_and_quote_change" or "repair_request_quote_and_wallet_match"
            table.insert(J.char.repairProposals,1,c);if #J.char.repairProposals>20 then table.remove(J.char.repairProposals) end
            R.candidate=nil;J.Count("repairs","proposals");J.Refresh()
        end
    elseif c and J.Now()-c.started>10 then R.candidate=nil;J.Count("repairs","unmatchedRequests") end
    if money then R.money=money end;if quote~=nil then R.quote=quote end
end
function R.Request(guild)
    if not R.merchant or not R.quote or R.quote<=0 then return end
    R.serial=(R.serial or 0)+1
    R.candidate={id=tostring(J.Epoch())..":"..R.serial,started=J.Now(),beforeQuote=R.quote,beforeMoney=R.money,guild=J.Public(guild) and guild==true or false}
    -- This hook only observes a repair the player initiated; it never invokes a repair.
    R.Observe();J.Call("C_Timer.After",.4,R.Observe)
end
function R.Assign(runID,copper,guild,proposalID)
    copper=J.Copper(copper);if not copper or copper<0 then return false end
    local s=J.Sessions.Active();local h
    if not s or s.id~=runID then
        s=nil;for _,entry in ipairs(J.char.history) do if entry.id==runID then h=entry;s=entry;break end end
    end
    if not s then return false end
    local proposal
    if proposalID then
        for _,p in ipairs(J.char.repairProposals or {}) do if p.id==proposalID then proposal=p;break end end
        if not proposal or proposal.assigned or copper~=proposal.copper or guild~=proposal.guild then return false end
    end
    if not J.Model.Repair(s,copper,guild) then return false end
    if proposal then proposal.assigned=runID;proposal.assignedAt=J.Epoch() end
    s.repairs.assignments=s.repairs.assignments or {};s.repairs.assignments[#s.repairs.assignments+1]={copper=copper,guild=guild,proposal=proposalID,at=J.Epoch()}
    if s==J.Sessions.Active() and s.status=="stopped" then J.Sessions.Save() end
    if J.view and J.view.id==s.id then J.view=s end
    if J.UI and J.UI.currentHistory and J.UI.currentHistory.id==s.id then J.UI.currentHistory=s end
    J.Refresh();return true
end
function R.Enable()
    J.On("MERCHANT_SHOW","repairObserver",function()R.merchant=true;R.quote=R.Quote();R.money=J.Number(J.Call("GetMoney")) end)
    J.On("MERCHANT_CLOSED","repairObserver",function()R.merchant=false end)
    J.On("PLAYER_MONEY","repairObserver",R.Observe)
    J.On("UPDATE_INVENTORY_DURABILITY","repairObserver",R.Observe)
    if not R.hooked and type(hooksecurefunc)=="function" and type(RepairAllItems)=="function" then
        local ok=pcall(hooksecurefunc,"RepairAllItems",R.Request);R.hooked=ok
    end
end
