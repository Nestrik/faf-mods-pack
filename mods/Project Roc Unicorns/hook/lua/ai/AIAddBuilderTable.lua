local previous = AddGlobalBaseTemplate
function AddGlobalBaseTemplate(brain, location, template)
    previous(brain, location, template)
    if not brain.Uveso or brain:GetFactionIndex() ~= 4 or string.lower(template) == 'uvesonull' then return end
    -- Unit mods have no CustomAIs_v2 personality, so load these definitions explicitly.
    import('/mods/Project Roc Unicorns/lua/AI/PlatoonTemplates/PRUUvesoPlatoons.lua')
    import('/mods/Project Roc Unicorns/lua/AI/AIBuilders/PRUUvesoBuilders.lua')
    local groups = {'PRU Uveso PriTok Support'}
    if location == 'MAIN' then
        table.insert(groups,'PRU Uveso Ground Projects')
        table.insert(groups,'PRU Uveso Nyalia Upgrades')
        table.insert(groups,'PRU Uveso Land Production')
    end
    local manager = brain.BuilderManagers[location]
    for _, name in ipairs(groups) do
        if not (manager.BuilderHandles and manager.BuilderHandles[name]) then
            AddGlobalBuilderGroup(brain, location, name)
        end
    end
end
