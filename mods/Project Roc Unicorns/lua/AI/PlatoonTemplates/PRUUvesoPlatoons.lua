local data = import('/mods/Project Roc Unicorns/lua/AI/PRUUveso.lua')
local eligible = {categories.xsl0105 + categories.xsl0208 + categories.xsl0309, categories.xsl0208 + categories.xsl0309, categories.xsl0309}
for tier=1,3 do
    PlatoonTemplate {
        Name='PRU Engineer '..tier, Plan='EngineerBuildAI',
        GlobalSquads={{eligible[tier],1,1,'support','None'}},
    }
end
for _, entry in ipairs(data.Factories) do
    PlatoonTemplate {
        Name='PRU Factory '..entry.id,
        FactionSquads={Seraphim={{entry.id,1,1,'Attack','None'}}},
    }
end
for _, entry in ipairs(data.Upgrades) do
    PlatoonTemplate {
        Name='PRU Upgrade '..entry.from, Plan='UnitUpgradeAI',
        FactionSquads={Seraphim={{entry.from,1,1,'support','None'}}},
    }
end
PlatoonTemplate {
    Name='PRU PriTok Assist', Plan='ManagerEngineerAssistAI',
    GlobalSquads={{categories.gga0406,1,1,'support','None'}},
}


PlatoonTemplate {
    Name='PRU ZaSlon Position', Plan='PRUDeployedAA',
    GlobalSquads={{categories.gga0407,1,1,'Attack','None'}},
}
