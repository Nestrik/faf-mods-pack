local BaseMoveMult = BuffEffects.MoveMult

-- FAF's MoveMult normally changes speed, acceleration and turning. Preserve the
-- latter two at their other-buff values while this research affects speed.
BuffEffects.MoveMult = function(definition, values, unit, buffName, instigator, afterRemove)
    BaseMoveMult(definition, values, unit, buffName, instigator, afterRemove)
    local affects = unit.Buffs.Affects.MoveMult
    if not affects then return end
    local researchMult = 1
    for _, name in { 'RocLandSpeedResearch1', 'RocLandSpeedResearch2', 'RocLandSpeedResearch3' } do
        local affect = affects[name]
        if affect and affect.Mult then
            researchMult = researchMult * affect.Mult ^ affect.Count
        end
    end
    if researchMult ~= 1 then
        local otherMult = BuffCalculate(unit, buffName, 'MoveMult', 1) / researchMult
        unit:SetAccMult(otherMult)
        unit:SetTurnMult(otherMult)
    end
end
