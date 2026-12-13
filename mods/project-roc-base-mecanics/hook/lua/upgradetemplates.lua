local hydroUpgrades = {
    { 'ueb1102', 'reb1202', 'reb1302' },
    { 'uab1102', 'rab1202', 'rab1302' },
    { 'urb1102', 'rrb1202', 'rrb1302' },
    { 'xsb1102', 'rsb1202', 'rsb1302' },
}

for faction, chain in ipairs(hydroUpgrades) do
    table.insert(StructureUpgradeTemplates[faction], { chain[1], chain[2] })
    table.insert(StructureUpgradeTemplates[faction], { chain[2], chain[3] })
end

table.insert(StructureUpgradeTemplates[1], { 'ueb1302', 'reb1402' })
table.insert(StructureUpgradeTemplates[2], { 'uab1302', 'rab1402' })
table.insert(StructureUpgradeTemplates[3], { 'urb1302', 'rrb1402' })
table.insert(StructureUpgradeTemplates[4], { 'xsb1302', 'rsb1402' })
