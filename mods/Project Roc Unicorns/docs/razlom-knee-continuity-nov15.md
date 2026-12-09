# Knee bend continuity

The front-knee height constraint chose its two possible branches using the instantaneous pole. As that pole crossed the symmetry plane, knees flipped forward/backward. Keep each knee's previous hip-relative, body-local offset; transport it to the new IK circle and rotate the bend toward the preferred pole by at most 0.12 radians per simulation update. When the height cap is needed, select the branch nearest the previous knee. Front legs prefer a downward pole instead of an upward pole that constantly fights the height limit. Existing 0.18 front height safety cap retained.

No foot trajectory, landing anticipation, swing duration, step scheduling, link lengths, speed, geometry, sound or damage changes. Backup contains both working and installed versions. Installed script matches working script byte-for-byte.

Lua51 mock checks: forward, backward, pivot and curved travel; same contact counts and stride lengths as previous version, zero planted-foot displacement and extension errors, front knee rise at most 0.18. Largest per-tick knee displacement across six legs on straight travel decreased from 1.590 to 0.638; pivot 1.539 to 0.535; reverse 1.605 to 0.495; curve 1.336 to 0.752. This is a numerical validation, not an in-game visual test. Native rendered motion and armour clearance still need game verification.
