local Base = import('/lua/sim/projectiles/MultiBeamProjectile.lua').MultiBeamProjectile
local FX = import('/lua/effecttemplates.lua')
local impactBurst = {
    '/mods/Project Roc Unicorns/effects/emitters/zaslon_spear_hit_emit.bp',
    '/mods/Project Roc Unicorns/effects/emitters/gga0401_impact_flash_emit.bp',
    '/mods/Project Roc Unicorns/effects/emitters/gga0401_impact_ring_emit.bp',
}
ZASpear01 = ClassProjectile(Base) {
    Beams = {
        '/mods/Project Roc Unicorns/effects/emitters/zaslon_spear_core_emit.bp',
        '/mods/Project Roc Unicorns/effects/emitters/zaslon_spear_flow_emit.bp',
    },
    -- Stable shaft plus scrolling sheath; native particles animate and fade in world space.
    FxTrails = {
        '/mods/Project Roc Unicorns/effects/emitters/zaslon_spear_shimmer_emit.bp',
        '/mods/Project Roc Unicorns/effects/emitters/zaslon_spear_wake_emit.bp',
    },
    FxImpactTrajectoryAligned = false,
    FxImpactShield = impactBurst,
    FxImpactLand = FX.SDFSniperShotNormalHit,
    FxImpactNone = FX.SDFSniperShotNormalHit,
    FxImpactProp = FX.SDFSniperShotNormalHitUnit,
    FxImpactUnit = impactBurst,
    FxImpactAirUnit = impactBurst,
    FxUnitHitScale = 0.6,
    FxAirUnitHitScale = 0.6,
    FxShieldHitScale = 0.6,
}
TypeClass = ZASpear01
