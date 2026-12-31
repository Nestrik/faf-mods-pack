-- Private construction and placement templates keep the ordinary faction build list intact.
Projects = {
    { id='gga0408', tier=2, cap=2, priority=151, income=6 },
    { id='gga0409', tier=3, cap=1, priority=150, income=18 },
    { id='gga1104', tier=1, cap=2, priority=155, income=1, energy=32 },
    { id='gga0401', tier=2, cap=2, priority=151, income=6 },
    { id='gga2301', tier=3, cap=2, priority=152, income=5 },
    { id='gga2302', tier=3, cap=2, priority=152, income=5 },
    { id='gga2404', tier=3, cap=1, priority=151, income=8 },
    { id='gga0407', tier=3, cap=2, priority=151, income=9 },
    { id='gga0406', tier=3, cap=1, priority=151, income=9 },
    { id='gga1401', tier=3, cap=1, priority=151, income=12 },
    { id='gga0405', tier=3, cap=1, priority=150, income=18 },
}
Factories = {
    { id='gga0101', cap=4, priority=151, income=0.8 },
    { id='gga0102', cap=3, priority=151, income=2.5 },
}
Upgrades = {
    { from='gga1104', id='gga1204', tier=2, energy=12, income=3 },
    { from='gga1204', id='gga1304', tier=3, energy=240, income=9 },
}

BuildingTemplates = { [4]={} }
local roles = {}
for _, entry in ipairs(Projects) do
    local role = 'PRU_' .. entry.id
    table.insert(BuildingTemplates[4], {role, entry.id})
    table.insert(roles, role)
end
-- FindPlaceToBuild checks the real footprint and terrain at each candidate.
local positions = {roles}
for radius = 8, 40, 4 do
    for offset = -radius, radius, 4 do
        table.insert(positions, {radius, offset, 0})
        table.insert(positions, {-radius, offset, 0})
        if math.abs(offset) < radius then
            table.insert(positions, {offset, radius, 0})
            table.insert(positions, {offset, -radius, 0})
        end
    end
end
BaseTemplates = { [4]={positions} }

function Allowed(brain, id)
    return brain.PRUBuilderSupport and brain:GetFactionIndex() == 4
        and not import('/lua/game.lua').IsRestricted(id, brain:GetArmyIndex())
end
