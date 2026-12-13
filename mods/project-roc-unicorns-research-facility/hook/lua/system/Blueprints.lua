local PreviousModBlueprints = ModBlueprints

function ModBlueprints(allBlueprints)
    PreviousModBlueprints(allBlueprints)
    for _, bp in allBlueprints.Unit do
        local cats = bp.CategoriesHash
        if cats and cats.CYBRAN and cats.LAND and cats.MOBILE and not cats.AIR
            and (cats.TECH2 or cats.TECH3) then
            bp.Intel = bp.Intel or {}
            local intel = bp.Intel
            if not intel.JammerBlips or intel.JammerBlips == 0 then
                intel.RocResearchJammer = true
                intel.JammerBlips = 4
                intel.JamRadius = { Min = 10, Max = 25 }
                intel.ActiveIntel = intel.ActiveIntel or {}
                intel.ActiveIntel.Jammer = true
            end
        end
    end
end
