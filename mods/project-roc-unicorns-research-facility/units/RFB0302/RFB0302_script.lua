local AStructureUnit = import('/lua/aeonunits.lua').AStructureUnit
local Research = import('/mods/project-roc-unicorns-research-facility/lua/EngineerResearch.lua')

RFB0302 = Class(AStructureUnit) {
    OnStopBeingBuilt = function(self, builder, layer)
        local result = AStructureUnit.OnStopBeingBuilt(self, builder, layer)
        if not self.Dead then Research.SyncFacility(self) end
        return result
    end,

    OnWorkBegin = function(self, work)
        local brain = self:GetAIBrain()
        local level = Research.LevelForEnhancement(work)
        if not level or level ~= (brain.RocEngineerResearchLevel or 0) + 1
            or (brain.RocEngineerResearchFacility and brain.RocEngineerResearchFacility ~= self) then
            return false
        end
        local started = AStructureUnit.OnWorkBegin(self, work)
        if started then brain.RocEngineerResearchFacility = self end
        return started
    end,

    OnWorkFail = function(self, work)
        Research.Unlock(self)
        AStructureUnit.OnWorkFail(self, work)
    end,

    CreateEnhancement = function(self, enhancement)
        local level = Research.LevelForEnhancement(enhancement)
        local brain = self:GetAIBrain()
        if level and brain.RocEngineerResearchFacility == self then
            AStructureUnit.CreateEnhancement(self, enhancement)
            Research.Unlock(self)
            Research.Complete(brain, level)
        else
            -- Transfers restore enhancements for the old unit; research belongs to the army.
            Research.SyncFacility(self)
        end
    end,

    OnGiven = function(self, newUnit)
        Research.Unlock(self)
        AStructureUnit.OnGiven(self, newUnit)
    end,

    OnKilled = function(self, instigator, damageType, overkillRatio)
        Research.Unlock(self)
        AStructureUnit.OnKilled(self, instigator, damageType, overkillRatio)
    end,
}
TypeClass = RFB0302
