local SStructureUnit = import('/lua/seraphimunits.lua').SStructureUnit

local names = { 'ShieldResearch1', 'ShieldResearch2', 'ShieldResearch3' }

function LevelForEnhancement(enhancement)
    for level = 1, 3 do
        if names[level] == enhancement then return level end
    end
end

-- The recorded contribution prevents repeated research syncs from compounding.
-- A newly created full shield starts full; existing shields keep their current HP.
function SyncShield(unit, newlyCreated)
    if unit.Dead then return end
    local shield = unit.MyShield
    if not shield or IsDestroyed(shield) then return end
    local brain = unit:GetAIBrain()
    local level = brain and (brain.RocShieldResearchLevel or 0) or 0
    local oldMax = shield:GetMaxHealth()
    local oldHealth = shield:GetHealth()
    local base = oldMax - (shield.RocResearchBonus or 0)
    local bonus = base * 0.1 * level
    local newMax = base + bonus
    shield.RocResearchBonus = bonus
    if newMax == oldMax then return end
    shield:SetMaxHealth(newMax)
    if newlyCreated and oldHealth >= oldMax then
        shield:SetHealth(shield, newMax)
    else
        shield:SetHealth(shield, math.min(oldHealth, newMax))
    end
    if shield:IsOn() then
        shield:UpdateShieldRatio(-1)
        if shield:GetHealth() > 0 and shield:GetHealth() < newMax and shield.RegenThreadSuspended then
            shield.RegenThreadStartTick = shield.RegenThreadStartTick or GetGameTick()
            ResumeThread(shield.RegenThread)
        end
    end
end

function SyncFacility(unit)
    local level = unit:GetAIBrain().RocShieldResearchLevel or 0
    if level > 0 and not unit:HasEnhancement(names[level]) then
        SStructureUnit.CreateEnhancement(unit, names[level])
    end
end

function Unlock(unit)
    local brain = unit:GetAIBrain()
    if brain and brain.RocShieldResearchFacility == unit then brain.RocShieldResearchFacility = nil end
end

function Complete(brain, level)
    if level <= (brain.RocShieldResearchLevel or 0) then return end
    brain.RocShieldResearchLevel = level
    local units = brain:GetListOfUnits(categories.ALLUNITS, false)
    for _, unit in units do
        if not unit.Dead then
            if unit.MyShield then SyncShield(unit, false) end
            if unit:GetUnitId() == 'rfb0304' then SyncFacility(unit) end
        end
    end
end
