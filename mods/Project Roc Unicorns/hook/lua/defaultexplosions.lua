-- These custom wrecks have one bone, unlike their articulated live skeletons.
local PreviousCreateWreckageEffects = CreateWreckageEffects
local RaZlomWreckSmoke = import('/lua/effecttemplates.lua').DefaultWreckageEffectsLrg01

function CreateWreckageEffects(unit, prop)
    local bp = unit.Blueprint or unit:GetBlueprint()
    local isThuunar = bp.BlueprintId == 'gga0101'
    if bp.BlueprintId ~= 'gga0405' and bp.BlueprintId ~= 'gga0408' and not isThuunar then
        return PreviousCreateWreckageEffects(unit, prop)
    end
    -- Never use a live leg/ring bone index on the single-bone wreck.
    if not prop or prop:BeenDestroyed() then return end
    for i = 1, (isThuunar and 1 or 2) do
        local emitter = CreateEmitterAtBone(prop, 0, unit.Army, RaZlomWreckSmoke[i])
        emitter:ScaleEmitter(isThuunar and 0.25 or 1)
        emitter:SetEmitterParam('LIFETIME', 60)
        prop.Trash:Add(emitter)
    end
end
