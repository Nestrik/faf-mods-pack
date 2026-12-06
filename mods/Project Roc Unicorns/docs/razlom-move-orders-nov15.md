# Rearward movement and weapon order isolation

User reports move commands disappearing shortly after beginning a turn toward a destination behind the unit. Latest available game log game_28125216.log has no RaZlom script exception confirming the cause. Native engine navigation has not been reproduced in this session.

Compared installed FAF units.nx2 URL0402 physics: TurnRate=25, TurnRadius=5, MaxSpeedReverse=1.25 vs forward 2.5; BackUpDistance spelling is correct in current FAF. Adopt its turn rate/radius and half-forward reverse speed (RaZlom 0.65 vs 1.3). Remove custom RotateOnSpot, RotateBodyWhileMoving, MaxSteerForce and MinSpeedPercent overrides, leaving native defaults as on current Megalith. Forward speed, acceleration, braking, footprint and Massive behaviour unchanged. This is a navigation correction candidate, not a confirmed reproduction/fix of engine command cancellation.

The custom weapon pursuit/alternative-target updater now returns immediately for active non-Attack orders, including Move/Patrol/Guard and unknown order kinds. It only restores normal weapon range/state if the previous order had activated attack pursuit. No clear/reissue of player commands, no forced teleports. Native automatic firing remains enabled.

Validation: Lua51 syntax, mocked command gate for Move/Patrol/Guard/unknown, leaving blocked-attack pursuit, command queue identity preserved. Backups saved separately for working and installed copies, installed files byte verified. Gait, knee solver, animation, model and audiovisual files untouched. Needs a new-match test of short/long rearward orders and queued waypoints on clear land and near obstacles.
