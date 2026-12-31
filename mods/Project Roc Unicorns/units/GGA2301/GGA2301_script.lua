local Structure = import('/lua/seraphimunits.lua').SStructureUnit
local Gun = import('/lua/seraphimweapons.lua').SDFUltraChromaticBeamGenerator
local Beam = Gun.BeamType
local emitters = '/mods/Project Roc Unicorns/effects/emitters/'
local fx = emitters .. 'ith_'
-- Variant L paired plates.
local showPlates = true
local rates = {75, 135, 210, 315, 450, 600}
local spinStep = 288  -- degrees/s gained per second, 4 turns/s after 5 seconds
local tips = {'TipL','TipR','TipB'}

local ThermalBeam = Class(Beam) {
    FxBeam = {fx .. '6_beam.bp'},
    FxBeamStartPoint = {fx .. 'muzzle_glow_emit.bp'},
    FxBeamStartPointScale = 0.76,
    FxBeamEndPoint = {fx .. 'contact_emit.bp', fx .. 'hit3_emit.bp'},

    SetHeat = function(self, n, stage)
        if self.Stage ~= stage then
            -- BeamLoop contains the five-second rise and loops only its sustain.
            -- Keep the sustain through the end-of-fire grace period.
            if stage == 1 and self.Stage and self.Stage > 1 and self.Victim then
                self:SetAmbientSound(nil, nil)
                self:SetAmbientSound(self.Weapon.Blueprint.Audio.BeamLoop, nil)
            end
            self.Stage = stage
            local unit = self.unit
            if unit.Spin then unit.Spin:SetTargetSpeed(spinStep * math.min(5, stage)) end
            LOG('IshalHeat unit=' .. unit:GetEntityId() .. ' tick=' .. GetGameTick() .. ' stage=' .. stage .. ' dps=' .. rates[stage])
        end
        local line = self.LineSlot and self.BeamEffectsBag[self.LineSlot]
        if not line or self.HeatTick == n then return end
        self.HeatTick = n
        if n < 15 then n = 0 end
        if n == 0 and self.LineIndex == 0 then return end
        local path = fx .. '6_beam.bp'
        if n > 0 then path = fx .. 'heat' .. n .. '_beam.bp' end
        local nextLine = CreateBeamEmitter(path, self.Army)
        AttachBeamToEntity(nextLine, self, 0, self.Army)
        self.BeamEffectsBag[self.LineSlot] = nextLine
        self.LineIndex = n
        self:SetBeamFx(nextLine, false)
        line:Destroy()
    end,

    StopArcs = function(self)
        local arcs = self.IshalArcs
        self.IshalArcs = nil
        if arcs then
            for i = 1, 3 do
                if arcs[i] then arcs[i]:Destroy() end
            end
        end
    end,

    StartArcs = function(self)
        self:StopArcs()
        local arcs = {}
        self.IshalArcs = arcs
        local u = self.unit
        local army = self.Army
        local start = 0
        ForkThread(function()
            local frames = {0, 7, 14}
            while self.IshalArcs == arcs and not u.Dead do
                for i = 1, 3 do
                    local frame = frames[i]
                    if frame >= 18 then frame = frame - 18 end
                    local path = fx .. 'fork' .. frame .. '_beam.bp'
                    local bolt = AttachBeamEntityToEntity(u, tips[i], u, 'Halo', army, path)
                    if arcs[i] then arcs[i]:Destroy() end
                    arcs[i] = bolt
                    frames[i] = frame + 3
                end
                WaitTicks(1)
            end
        end)
    end,

    OnEnable = function(self)
        self.LastTick = nil
        self.Hits = 0
        local u = self.unit
        local a = self.Army
        -- FAF appends the active line after both endpoint groups.
        Beam.OnEnable(self)
        local bag = self.BeamEffectsBag
        self.LineSlot = table.getn(bag)
        self.LineIndex = 0
        for i = 1, 3 do
            local spine = fx .. 'arc' .. (i-1) .. '_beam.bp'
            table.insert(bag, AttachBeamEntityToEntity(u, tips[i], u, 'Halo', a, spine))
        end
        table.insert(bag, CreateAttachedEmitter(u, 'Halo', a, fx .. 'corona_emit.bp'):ScaleEmitter(0.5))
        u:SetEnergyMaintenanceConsumptionOverride(300)
        u:SetMaintenanceConsumptionActive()
        self:StartArcs()
        table.insert(bag, CreateAttachedEmitter(u, 'Turret_Muzzle', a, fx .. 'dust3_emit.bp'):OffsetEmitter(0, 0, -0.18))
        table.insert(bag, CreateAttachedEmitter(u, 'Turret_Muzzle', a, fx .. 'spray3_emit.bp'))
    end,

    OnImpact = function(self, kind, victim)
        local tick = GetGameTick()
        if self.LastTick == tick then return end
        -- Count actual impacts, including continuous ground fire.
        if victim ~= self.Victim or kind ~= self.LastKind or self.LastTick ~= tick-1 then
            self.Hits = 0
        end
        self.Victim = victim
        self.LastKind = kind
        self.LastTick = tick
        local n = self.Hits
        local stage = math.min(6, 1 + math.floor(n / 10))
        self:SetHeat(n, stage)
        if not self.DamageTable then self:SetDamageTable() end
        local dps = rates[stage]
        self.DamageTable.DamageAmount = victim and (math.floor((n+1)*dps/10) - math.floor(n*dps/10)) or 0
        self.Hits = math.min(50,n+1)
        Beam.OnImpact(self, kind, victim)
    end,

    StopDrain = function(self)
        local u = self.unit
        if u and not u.Dead and u.MaintenanceConsumption then
            u:SetMaintenanceConsumptionInactive()
        end
    end,

    OnDisable = function(self)
        self:StopArcs()
        self:StopDrain()
        self.Victim = nil
        self.LastKind = nil
        self.LastTick = nil
        if self.unit and not self.unit.Dead and self.unit.Spin then
            self.unit.Spin:SetTargetSpeed(0)
        end
        self.LineSlot = nil
        self.LineIndex = nil
        self.HeatTick = nil
        self.Stage = nil
        Beam.OnDisable(self)
    end,

    OnDestroy = function(self)
        if self.LineSlot then self:OnDisable() end
        Beam.OnDestroy(self)
    end,
}

GGA2301 = ClassUnit(Structure) {
    OnStopBeingBuilt = function(self, builder, layer)
        Structure.OnStopBeingBuilt(self, builder, layer)
        if not showPlates then
            for index = 1, 3 do
                self:HideBone('PlatePair' .. index, true)
            end
        end
        self.Spin = CreateRotator(self, 'Halo', 'y', nil, 0, spinStep, 0)
        self.Trash:Add(self.Spin)
    end,

    Weapons = {
        MainGun = ClassWeapon(Gun) {
            BeamType = ThermalBeam,
        },
    },
}
TypeClass = GGA2301
