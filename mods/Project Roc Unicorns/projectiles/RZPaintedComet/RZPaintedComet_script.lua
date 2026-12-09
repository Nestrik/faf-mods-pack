local Base = import('/lua/sim/projectiles/EmitterProjectile.lua').EmitterProjectile
local WorldTracer = import('/mods/Project Roc Unicorns/lua/razlom_world_tracer.lua')
local EffectTemplate = import('/lua/effecttemplates.lua')
local Impact = EffectTemplate.SDFExperimentalPhasonProjHit01
RZPaintedComet = ClassProjectile(Base) {
    -- Continuous overlapping corona particles, without the short white ring bursts.
    FxImpactTrajectoryAligned = false,
    FxTrailOffset = 0,
    FxTrails = {
        '/mods/Project Roc Unicorns/effects/emitters/razlom_painted_dark_motes_emit.bp',
        '/mods/Project Roc Unicorns/effects/emitters/razlom_painted_stardust_mist_emit.bp',
        '/mods/Project Roc Unicorns/effects/emitters/razlom_painted_stardust_stars_emit.bp',
    },
    OnCreate = function(self, inWater)
        Base.OnCreate(self, inWater)
        self.WorldTracer = WorldTracer.Start(self)
        CreateAttachedEmitter(self, -1, self.Army,
            '/mods/Project Roc Unicorns/effects/emitters/razlom_painted_orb_shadow_emit.bp')
        CreateEmitterOnEntity(self, self.Army,
            '/effects/emitters/seraphim_experimental_phasonproj_fxtrails_06_emit.bp'):ScaleEmitter(0.65)
        self.Trash:Add(ForkThread(self.StartStaggeredLightning, self))
    end,
    OnImpact = function(self, targetType, targetEntity)
        WorldTracer.Finish(self.WorldTracer,self:GetPosition())
        Base.OnImpact(self,targetType,targetEntity)
    end,
    OnDestroy = function(self)
        WorldTracer.Finish(self.WorldTracer,self:GetPosition())
        Base.OnDestroy(self)
    end,
    -- A finite startup thread, owned by the projectile. Layers never reset together.
    StartStaggeredLightning = function(self)
        local fx = '/mods/Project Roc Unicorns/effects/emitters/'
        if self:BeenDestroyed() then return end
        CreateAttachedEmitter(self, -1, self.Army, fx .. 'razlom_painted_taper_arc_1_emit.bp')
        WaitTicks(1)
        if self:BeenDestroyed() then return end
        CreateEmitterOnEntity(self, self.Army,
            '/effects/emitters/seraphim_experimental_phasonproj_fxtrails_05_emit.bp'):ScaleEmitter(0.50)
        for i, delay in ipairs({ 1, 2, 1, 2 }) do
            WaitTicks(delay)
            if self:BeenDestroyed() then return end
            CreateAttachedEmitter(self, -1, self.Army,
                fx .. 'razlom_painted_taper_arc_' .. (i + 1) .. '_emit.bp')
        end
    end,
    FxImpactLand = Impact,
    FxImpactUnit = Impact,
    FxImpactProp = Impact,
    FxImpactWater = Impact,
    FxLandHitScale = 0.35, FxUnitHitScale = 0.35, FxPropHitScale = 0.35, FxWaterHitScale = 0.35,
    DestroyOnImpact = true,
}
TypeClass = RZPaintedComet
