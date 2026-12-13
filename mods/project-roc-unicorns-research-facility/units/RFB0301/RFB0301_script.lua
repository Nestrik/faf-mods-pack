local TStructureUnit = import('/lua/terranunits.lua').TStructureUnit
local Research = import('/mods/project-roc-unicorns-research-facility/lua/LandSpeedResearch.lua')

RFB0301 = Class(TStructureUnit) {
    OnStopBeingBuilt = function(self, builder, layer)
        local result = TStructureUnit.OnStopBeingBuilt(self, builder, layer)
        if not self.Dead then Research.SyncFacility(self) end
        return result
    end,

    OnWorkBegin = function(self, work)
        local brain = self:GetAIBrain()
        local level = Research.LevelForEnhancement(work)
        if not level or level ~= (brain.RocLandSpeedResearchLevel or 0) + 1
            or (brain.RocLandSpeedResearchFacility and brain.RocLandSpeedResearchFacility ~= self) then
            return false
        end
        local started = TStructureUnit.OnWorkBegin(self, work)
        if started then brain.RocLandSpeedResearchFacility = self end
        return started
    end,

    OnWorkFail = function(self, work)
        Research.Unlock(self)
        TStructureUnit.OnWorkFail(self, work)
    end,

    CreateEnhancement = function(self, enhancement)
        local level = Research.LevelForEnhancement(enhancement)
        local brain = self:GetAIBrain()
        if level and brain.RocLandSpeedResearchFacility == self then
            TStructureUnit.CreateEnhancement(self, enhancement)
            Research.Unlock(self)
            Research.Complete(brain, level)
        else
            Research.SyncFacility(self)
        end
    end,

    OnGiven = function(self, newUnit)
        Research.Unlock(self)
        TStructureUnit.OnGiven(self, newUnit)
    end,

    OnKilled = function(self, instigator, damageType, overkillRatio)
        Research.Unlock(self)
        TStructureUnit.OnKilled(self, instigator, damageType, overkillRatio)
    end,
}
TypeClass = RFB0301
