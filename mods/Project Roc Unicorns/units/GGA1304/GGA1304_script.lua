local Base = import('/lua/seraphimunits.lua').SMassFabricationUnit
local speeds = {45, -90, 135}
local sizes = {1, 0.872, 0.699}
local glow = '/mods/Project Roc Unicorns/units/GGA1104/nyalia_glow_emit.bp'

local function update(self, active)
    if not self.NyaliaRings or self.NyaliaActive == active then return end
    self.NyaliaActive = active
    for i = 1, 3 do
        self.NyaliaRings[i]:SetTargetSpeed(active and speeds[i] or 0)
        if active then
            local light = CreateAttachedEmitter(self, 'Ring' .. i, self.Army, glow)
            light:ScaleEmitter(sizes[i])
            self.NyaliaLights[i] = light
        elseif self.NyaliaLights[i] then
            self.NyaliaLights[i]:Destroy()
            self.NyaliaLights[i] = nil
        end
    end
end

GGA1304 = ClassUnit(Base) {
    OnStopBeingBuilt = function(self, builder, layer)
        Base.OnStopBeingBuilt(self, builder, layer)
        self.NyaliaRings = {}
        self.NyaliaLights = {}
        for i = 1, 3 do
            local rot = CreateRotator(self, 'Ring' .. i, 'y', nil, 0, math.abs(speeds[i]), 0)
            self.Trash:Add(rot)
            self.NyaliaRings[i] = rot
        end
        update(self, self.ConsumptionActive)
    end,

    OnConsumptionActive = function(self)
        Base.OnConsumptionActive(self)
        update(self, true)
    end,

    OnConsumptionInActive = function(self)
        Base.OnConsumptionInActive(self)
        update(self, false)
    end,

    OnProductionPaused = function(self)
        Base.OnProductionPaused(self)
        update(self, false)
    end,

    OnProductionUnpaused = function(self)
        Base.OnProductionUnpaused(self)
        update(self, true)
    end,

    OnDestroy = function(self)
        if self.NyaliaLights then
            for i = 1, 3 do
                if self.NyaliaLights[i] then self.NyaliaLights[i]:Destroy() end
            end
        end
        Base.OnDestroy(self)
    end,
}

TypeClass = GGA1304
