local PreviousCreateWreckage = CreateWreckage

function CreateWreckage(bp, position, orientation, mass, energy, timeMult, deathHitBox)
    if bp.BlueprintId == 'gga0401' then
        local x, z = position[1], position[3]
        -- Both wreck LODs have a raised underside. Seat the lower hull in the soil.
        local floor = GetTerrainHeight(x, z) + GetTerrainTypeOffset(x, z)
        position = Vector(x, floor - 1.2 * bp.Display.UniformScale, z)
    end
    return PreviousCreateWreckage(bp, position, orientation, mass, energy, timeMult, deathHitBox)
end
