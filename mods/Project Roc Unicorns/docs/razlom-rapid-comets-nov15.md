# RaZlom rapid comet revision

Main gun: native projectile weapon cycle, 10 shots/s, 300 damage, range 64 unchanged. Uses GGP2302 from GroKhot directly: velocity 34.5, area damage radius 4, surface spread radius 3, lifetime 8; no angular spread. MainMuzzle shares the rotor centre in the exported skeleton. Old charge beam/state machine removed; rotors spin during firing. Aux range remains 40 each.

Step placement anticipates another 0.15 seconds of travel beyond swing duration, increasing forward reach without increasing cadence or foot lift. No geometry edits.

Movement: disable automatic attack initiation on all weapons. Reverse speed and backup distance zero, turn radius 3 and steering settings based on native Ythotha. Explicit attack pursuit remains read-only with respect to player command queues. Occluded automatic targets may be replaced without issuing unit orders. The exact reported movement-order cancellation was not reproduced; verify move-away and behind-unit commands in game.

Validation: Lua syntax, blueprint values (3000 main DPS, auxiliary range 40), mock 30-second straight walk / reverse / 20-degree-per-second turn: no unreachable IK targets. Working and installed copies compared byte-for-byte. Native in-game cadence, pathfinding and collision clearance require user testing.
