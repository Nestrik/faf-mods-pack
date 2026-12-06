# GroKhot audio and RaZlom gait

Installed the approved original + D sound in PRU_ShaVeyr.xwb; existing cue and attenuation unchanged. Source WAV retained. Native XACT successfully loads and prepares the bank.

RaZlom swing duration increased from 0.3–0.5 s to 0.45–0.65 s, with correspondingly longer velocity-predicted steps. Step trigger distance 0.16 -> 0.24. Lift now uses the smooth swing phase; front clearance 0.24, other feet 0.40 (previously 0.55). Front IK pole height reduced to 45% to keep knees lower. Movement speed and contact-triggered sound/camera shake unchanged.

Lua51 mock straight walk at speed 1.3 for 30 s: landings 177 -> 126, no unreachable foot targets in either run. This checks scheduling and reach, not rendered collision or terrain behavior. In-game review still required, particularly front knee clearance and turns.
