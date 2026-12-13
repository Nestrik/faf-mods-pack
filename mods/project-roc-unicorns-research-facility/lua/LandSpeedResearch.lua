local Buff = import('/lua/sim/buff.lua')
local TStructureUnit = import('/lua/terranunits.lua').TStructureUnit

local names = { 'LandSpeedResearch1', 'LandSpeedResearch2', 'LandSpeedResearch3' }
local buffs = { 'RocLandSpeedResearch1', 'RocLandSpeedResearch2', 'RocLandSpeedResearch3' }

for level = 1, 3 do
    BuffBlueprint {
        Name = buffs[level],
        DisplayName = buffs[level],
        BuffType = 'ROC_LAND_SPEED_RESEARCH',
        Stacks = 'REPLACE',
        Duration = -1,
        Affects = { MoveMult = { Mult = 1 + 0.1 * level } },
    }
end

function LevelForEnhancement(enhancement)
    for level = 1, 3 do
        if names[level] == enhancement then return level end
    end
end

function SyncUnit(unit)
    if unit.Dead then return end
    local cats = unit.Blueprint.CategoriesHash
    if not (cats.MOBILE and cats.LAND) or cats.AIR then return end
    local brain = unit:GetAIBrain()
    local level = brain and (brain.RocLandSpeedResearchLevel or 0) or 0
    local active = unit.Buffs.BuffTable.ROC_LAND_SPEED_RESEARCH or {}
    for i = 1, 3 do
        if i ~= level and active[buffs[i]] then Buff.RemoveBuff(unit, buffs[i], true) end
    end
    if level > 0 and not active[buffs[level]] then Buff.ApplyBuff(unit, buffs[level]) end
end

function SyncFacility(unit)
    local level = unit:GetAIBrain().RocLandSpeedResearchLevel or 0
    if level > 0 and not unit:HasEnhancement(names[level]) then
        TStructureUnit.CreateEnhancement(unit, names[level])
    end
end

function Unlock(unit)
    local brain = unit:GetAIBrain()
    if brain and brain.RocLandSpeedResearchFacility == unit then brain.RocLandSpeedResearchFacility = nil end
end

function Complete(brain, level)
    if level <= (brain.RocLandSpeedResearchLevel or 0) then return end
    brain.RocLandSpeedResearchLevel = level
    local units = brain:GetListOfUnits(categories.MOBILE * categories.LAND, false)
    for _, unit in units do SyncUnit(unit) end
    local facilities = brain:GetListOfUnits(categories.STRUCTURE * categories.UEF, false)
    for _, unit in facilities do
        if not unit.Dead and unit:GetUnitId() == 'rfb0301' then SyncFacility(unit) end
    end
end
