local previous = AddGlobalBaseTemplate
function AddGlobalBaseTemplate(brain, location, template)
    previous(brain, location, template)
    -- Standard FAF builder managers and Uveso share these verified APIs.
    -- Do not inject a second manager into M28 or other independent AIs.
    local standard = {easy=true, medium=true, tech=true, turtle=true, rush=true,
        adaptive=true, random=true, techcheat=true, turtlecheat=true,
        rushcheat=true, adaptivecheat=true, randomcheat=true}
    local setup = ScenarioInfo.ArmySetup[brain.Name]
    local personality = brain.Personality or (setup and setup.AIPersonality)
    if brain.M28AI or not (brain.Uveso or standard[personality])
        or brain:GetFactionIndex() ~= 4 or string.lower(template) == 'uvesonull' then return end
    brain.PRUBuilderSupport = true
    -- Unit mods have no CustomAIs_v2 personality, so load these definitions explicitly.
    import('/mods/Project Roc Unicorns/lua/AI/PlatoonTemplates/PRUUvesoPlatoons.lua')
    import('/mods/Project Roc Unicorns/lua/AI/AIBuilders/PRUUvesoBuilders.lua')
    local groups = {'PRU Uveso PriTok Support', 'PRU Deployed AA'}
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
