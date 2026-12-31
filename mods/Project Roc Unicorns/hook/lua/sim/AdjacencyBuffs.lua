-- Uya-Iava only. Keep FAF's size classes and eligibility checks.
local checks = import('/lua/sim/adjacencybufffunctions.lua')
local values = {
    -- SIZE4, SIZE8, SIZE12, SIZE16, SIZE20
    EnergyMaintenance = { -0.20, -0.20, -0.20, -0.20, -0.20 },
    EnergyActive = { -0.20, -0.20, -0.20, -0.1562 * 16 / 15, -0.05 * 16 / 15 },
    EnergyWeapon = { -0.08, -0.08, -0.08, -0.08, -0.08 },
    RateOfFire = { -0.11, -0.11, -0.11, -0.11, -0.044 },
}

local list = {}
_G['PRUGGA1401AdjacencyBuffs'] = list
for effect, amounts in pairs(values) do
    for index, amount in pairs(amounts) do
        local size = index * 4
        local label = 'PRUGGA1401' .. effect
        local name = label .. 'Size' .. size
        local category = 'STRUCTURE SIZE' .. size
        if effect == 'RateOfFire' and size == 4 then
            category = category .. ' ARTILLERY'
        end
        BuffBlueprint {
            Name = name,
            DisplayName = label,
            BuffType = string.upper(effect) .. 'BONUS',
            Stacks = 'ALWAYS',
            Duration = -1,
            EntityCategory = category,
            BuffCheckFunction = checks[effect .. 'BuffCheck'],
            OnBuffAffect = checks.DefaultBuffAffect,
            OnBuffRemove = checks.DefaultBuffRemove,
            Affects = { [effect] = { Add = amount } },
        }
        table.insert(list, name)
    end
end
