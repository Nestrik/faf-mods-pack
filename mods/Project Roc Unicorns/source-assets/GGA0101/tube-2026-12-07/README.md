# Thuunar hollow missile tube, 2026-12-07

Replaces bone-1 open launch rails with a hollow bevelled tube. Original chassis,
rocket, skeleton, inverse binds and reload animation remain intact. Bore radius
0.68 source units; rocket radius about 0.31. Missile emission bone remains at
Turret-local Z=9; mouth Z=9.05 places emission 0.005 game units inside the open
mouth. No solid front cap. Model uses existing 30-degree mount orientation.

New team-color engravings: three transverse bands at each end of the tube,
concentric circles and curved connecting lines between them; hull ornaments
redrawn in the material atlas. Negative height profile produces engraved packed
G/A normals. Neutral hull RGB (57,60,66) and specular R/G (165,142) sampled from
Dush'Nai's installed optimized material; team mask converted to Seraphim Albedo.A.

Scrolling strips preserved in V>0.90. Fixed hull/wheel UVs occupy the left half;
tube uses right-half V<0.90. Wreck keeps its prior mesh and original textures.
LOD0 1198 triangles, LOD1 256. Six runtime files replaced/added. All material mips,
mesh index bounds, unit normals, fixed tube UVs and preserved skeleton validated.
Software previews are renders of actual exported SCM/DDS, not live FAF checks.
Launch/reload and appearance under game lighting still require a new match.

build.py is the workspace migration from the preceding tracks version, not a
safe rerunnable whole-unit generator. It uses work/zaslon-user-paint/build.py's
DDS writer. Prior meshes/blueprint saved at:
F:\FAF-Development\outputs\Thuunar\tube-20261207-130246
