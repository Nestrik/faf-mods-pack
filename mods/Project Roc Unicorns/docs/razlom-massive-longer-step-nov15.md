# RaZlom contact crushing and forward reach

The Massive UI label and Footprint.Flags=1 were already present. Added an exact 8x8 amphibious footprint profile with IgnoreStructures, matching the existing unit footprint. No other units changed.

Procedural foot contacts now invoke DamageArea with the stock Ythotha footfall settings: 3500 ExperimentalFootfall damage, radius 1, DamageFriendly=false. Once per completed contact, together with the existing step sound and shake. No idle aura.

Forward placement anticipation increased from swing duration +0.15 s to duration +0.50 s. At speed 1.3 this moves placement 0.455 units farther forward. Swing duration, speed, low front foot clearance and lowered front knee pole unchanged.

Validation: Lua51 syntax; straight, reverse and turning mock gait with zero reach errors; damage callback count equals contact count; no additional damage during settled idle; footprint caps=LAND+SEABED, flags=IgnoreStructures. Both installed and working files byte verified. Full pathing, crushing and animation must still be checked in a new game.
