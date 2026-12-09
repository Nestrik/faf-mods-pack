local previous = EngineerManager.BuilderParamCheck
EngineerManager.BuilderParamCheck = function(self, builder, params)
    local unit = params[1]
    if self.Brain.Uveso and unit and unit.UnitId == 'gga0406' and builder:GetPlatoonTemplate() ~= 'PRU PriTok Assist' then
        return false
    end
    return previous(self, builder, params)
end
