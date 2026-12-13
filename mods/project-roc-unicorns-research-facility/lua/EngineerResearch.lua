local Buff = import('/lua/sim/buff.lua')
local AStructureUnit = import('/lua/aeonunits.lua').AStructureUnit

local names = { 'EngineerResearch1', 'EngineerResearch2', 'EngineerResearch3' }
local buffs = { 'RocEngineerResearch1', 'RocEngineerResearch2', 'RocEngineerResearch3' }

for level = 1, 3 do
    BuffBlueprint {
        Name = buffs[level],
        DisplayName = buffs[level],
        BuffType = 'ROC_ENGINEER_RESEARCH',
        Stacks = 'REPLACE',
        Duration = -1,
        Affects = { BuildRate = { Mult = 1 + 0.5 * level } },
    }
end

function LevelForEnhancement(enhancement)
    for level = 1, 3 do
        if names[level] == enhancement then return level end
    end
end

function IsEngineer(unit)
    local cats = unit.Blueprint.CategoriesHash
    return cats.MOBILE and cats.ENGINEER and (cats.TECH1 or cats.TECH2 or cats.TECH3)
        and not cats.COMMAND and not cats.SUBCOMMANDER and not cats.EXPERIMENTAL
end

function SyncEngineer(unit)
    if unit.Dead or not IsEngineer(unit) then return end
    local brain = unit:GetAIBrain()
    local level = brain and (brain.RocEngineerResearchLevel or 0) or 0
    local active = unit.Buffs.BuffTable.ROC_ENGINEER_RESEARCH or {}
    for i = 1, 3 do
        if i ~= level and active[buffs[i]] then Buff.RemoveBuff(unit, buffs[i], true) end
    end
    if level > 0 and not active[buffs[level]] then Buff.ApplyBuff(unit, buffs[level]) end
end

function SyncFacility(unit)
    local level = unit:GetAIBrain().RocEngineerResearchLevel or 0
    if level > 0 and not unit:HasEnhancement(names[level]) then
        AStructureUnit.CreateEnhancement(unit, names[level])
    end
end

function Unlock(unit)
    local brain = unit:GetAIBrain()
    if brain and brain.RocEngineerResearchFacility == unit then brain.RocEngineerResearchFacility = nil end
end

function Complete(brain, level)
    if level <= (brain.RocEngineerResearchLevel or 0) then return end
    brain.RocEngineerResearchLevel = level
    local engineers = brain:GetListOfUnits(categories.MOBILE * categories.ENGINEER, false)
    for _, unit in engineers do SyncEngineer(unit) end
    local facilities = brain:GetListOfUnits(categories.STRUCTURE * categories.AEON, false)
    for _, unit in facilities do
        if not unit.Dead and unit:GetUnitId() == 'rfb0302' then SyncFacility(unit) end
    end
end
