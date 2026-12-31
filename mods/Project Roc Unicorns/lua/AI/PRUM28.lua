local function free(u)
    return not u.Dead and u:GetFractionComplete()==1 and u:IsIdleState()
        and not u:IsPaused() and not u:IsUnitState('Upgrading') and not (u:GetCommandQueue() or {})[1]
end

-- Only a completed Pri-Tok owned by M28 can request assist orders.
function Assist(u)
    local b=u:GetAIBrain()
    local eng=categories.xsl0105+categories.xsl0208+categories.xsl0309
    while not u.Dead and u:GetAIBrain()==b and b.M28AI and not b:IsDefeated() do
        if free(u) and b:GetEconomyStoredRatio('ENERGY')>.55 then
            local best,score
            for _,e in ipairs(b:GetListOfUnits(eng,false)) do
                if not e.Dead and e:IsUnitState('Building') then
                    local dist=VDist3(u:GetPosition(),e:GetPosition())
                    if dist<100 and (not score or dist<score) then best,score=e,dist end
                end
            end
            if best then IssueGuard({u},best) end
        end
        WaitTicks(120)
    end
end
