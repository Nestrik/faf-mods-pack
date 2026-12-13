local SStructureUnit = import('/lua/seraphimunits.lua').SStructureUnit
local Research = import('/mods/project-roc-unicorns-research-facility/lua/ShieldResearch.lua')

RFB0304 = Class(SStructureUnit) {
    OnStopBeingBuilt = function(self, builder, layer)
        local result = SStructureUnit.OnStopBeingBuilt(self, builder, layer)
        if not self.Dead then Research.SyncFacility(self) end
        return result
    end,

    OnWorkBegin = function(self, work)
        local brain = self:GetAIBrain()
        local level = Research.LevelForEnhancement(work)
        if not level or level ~= (brain.RocShieldResearchLevel or 0) + 1
            or (brain.RocShieldResearchFacility and brain.RocShieldResearchFacility ~= self) then
            return false
        end
        local started = SStructureUnit.OnWorkBegin(self, work)
        if started then brain.RocShieldResearchFacility = self end
        return started
    end,

    OnWorkFail = function(self, work)
        Research.Unlock(self)
        SStructureUnit.OnWorkFail(self, work)
    end,

    CreateEnhancement = function(self, enhancement)
        local level = Research.LevelForEnhancement(enhancement)
        local brain = self:GetAIBrain()
        if level and brain.RocShieldResearchFacility == self then
            SStructureUnit.CreateEnhancement(self, enhancement)
            Research.Unlock(self)
            Research.Complete(brain, level)
        else
            Research.SyncFacility(self)
        end
    end,

    OnGiven = function(self, newUnit)
        Research.Unlock(self)
        SStructureUnit.OnGiven(self, newUnit)
    end,

    OnKilled = function(self, instigator, damageType, overkillRatio)
        Research.Unlock(self)
        SStructureUnit.OnKilled(self, instigator, damageType, overkillRatio)
    end,
}
TypeClass = RFB0304
