# RaZlom: longer steps and lower front knees

The installed game copy still had the older gait: 0.55 foot lift, 0.2+rank*0.1 swing duration, no landing anticipation. It also differed from the working weapon, blueprint and footprint files. Backed up both copies separately, then synchronized these four files. No GitHub publication.

Step scheduling now measures trailing displacement along local translation/turn motion, only for the next tripod. Ahead-of-body feet no longer trigger the next step. Threshold 0.55, landing anticipation swing duration+0.80. Swing durations remain 0.45/0.55/0.65; speed blueprint unchanged. Neutral stance offsets reduced from 0.73 to 0.58 of original hip-to-ankle horizontal displacement to leave reach for longer strides. No mesh or bone-length changes.

Front knee IK is limited to 0.18 above its hip by selecting a lower position on the two-link IK circle. Both link lengths and planted ankle position are preserved; physically impossible limits use the lowest reachable knee position. Front foot clearance 0.24, others 0.40, smooth lift curve. Contacts retain damage, sound and shake callbacks.

Lua51 mocked flat-ground checks: straight at 1.3, reverse at 0.65, stationary turn at 20 degrees/sec, moving turn at 10 degrees/sec. Zero maximum extension error and zero planted-foot displacement. Front knee rise <=0.18 in these scenarios. Straight 30 seconds: installed old gait 177 contacts, working previous gait 126, updated gait 103. Mean stride 1.29 / 1.83 / 2.25 respectively. Contact damage fires once per landing, none during settled idle. Lua syntax checked. No in-game test performed; terrain, mesh collisions and rendered native interpolation need a new match check.
