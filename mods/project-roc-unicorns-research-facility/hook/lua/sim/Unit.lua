local BaseUnit = Unit

Unit = Class(BaseUnit) {
    OnStopBeingBuilt = function(self, builder, layer)
        local result = BaseUnit.OnStopBeingBuilt(self, builder, layer)
        if not self.Dead then
            import('/mods/project-roc-unicorns-research-facility/lua/EngineerResearch.lua').SyncEngineer(self)
            import('/mods/project-roc-unicorns-research-facility/lua/ShieldResearch.lua').SyncShield(self, true)
            import('/mods/project-roc-unicorns-research-facility/lua/LandSpeedResearch.lua').SyncUnit(self)
            import('/mods/project-roc-unicorns-research-facility/lua/CybranIntelResearch.lua').SyncUnit(self)
        end
        return result
    end,

    OnGiven = function(self, newUnit)
        BaseUnit.OnGiven(self, newUnit)
        if newUnit and not newUnit.Dead then
            import('/mods/project-roc-unicorns-research-facility/lua/EngineerResearch.lua').SyncEngineer(newUnit)
            import('/mods/project-roc-unicorns-research-facility/lua/ShieldResearch.lua').SyncShield(newUnit, false)
            import('/mods/project-roc-unicorns-research-facility/lua/LandSpeedResearch.lua').SyncUnit(newUnit)
            import('/mods/project-roc-unicorns-research-facility/lua/CybranIntelResearch.lua').SyncUnit(newUnit)
        end
    end,

    CreateShield = function(self, bpShield)
        BaseUnit.CreateShield(self, bpShield)
        import('/mods/project-roc-unicorns-research-facility/lua/ShieldResearch.lua').SyncShield(self, true)
    end,
}
