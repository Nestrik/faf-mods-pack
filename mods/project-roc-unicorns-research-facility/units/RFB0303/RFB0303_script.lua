local CStructureUnit = import('/lua/cybranunits.lua').CStructureUnit
local Research = import('/mods/project-roc-unicorns-research-facility/lua/CybranIntelResearch.lua')

RFB0303 = Class(CStructureUnit) {
    OnStopBeingBuilt = function(self, builder, layer)
        local result = CStructureUnit.OnStopBeingBuilt(self, builder, layer)
        if not self.Dead then Research.SyncFacility(self) end
        return result
    end,
    OnWorkBegin = function(self, work)
        local brain = self:GetAIBrain()
        local level = Research.LevelForEnhancement(work)
        if not level or level ~= (brain.RocCybranIntelResearchLevel or 0) + 1
            or (brain.RocCybranIntelResearchFacility and brain.RocCybranIntelResearchFacility ~= self) then
            return false
        end
        local started = CStructureUnit.OnWorkBegin(self, work)
        if started then brain.RocCybranIntelResearchFacility = self end
        return started
    end,
    OnWorkFail = function(self, work)
        Research.Unlock(self)
        CStructureUnit.OnWorkFail(self, work)
    end,
    CreateEnhancement = function(self, enhancement)
        local level = Research.LevelForEnhancement(enhancement)
        local brain = self:GetAIBrain()
        if level and brain.RocCybranIntelResearchFacility == self then
            CStructureUnit.CreateEnhancement(self, enhancement)
            Research.Unlock(self)
            Research.Complete(brain, level)
        else
            Research.SyncFacility(self)
        end
    end,
    OnGiven = function(self, newUnit)
        Research.Unlock(self)
        CStructureUnit.OnGiven(self, newUnit)
    end,
    OnKilled = function(self, instigator, damageType, overkillRatio)
        Research.Unlock(self)
        CStructureUnit.OnKilled(self, instigator, damageType, overkillRatio)
    end,
}
TypeClass = RFB0303
