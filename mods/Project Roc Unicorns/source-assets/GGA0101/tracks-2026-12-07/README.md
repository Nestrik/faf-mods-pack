# Thuunar tracks, 2026-12-07

Native mesh.fx ComputeScrolledTexcoord selects V>0.95 and V>0.90 as the two tracks.
LODs now enable Scrolling. Existing ScrollTreads=true supplies native motion data.
Body UVs are compressed into V<0.75. Fixed wheel inlays occupy V=0.75..0.879;
only the belt uses V=0.905..0.945 and 0.955..0.995. U follows its capsule perimeter.
Road wheels are stationary texture detail, no rotation animators or polling scripts.

New tracks_* material maps preserve original body material channels in the upper
atlas. Original material files remain unchanged for the existing wreck and its
normal-map reference. Independent-channel BC3 mips, 1024x1024, 11 levels.
LOD0 996 triangles, LOD1 100 triangles: no added geometry. Vertex duplication
separates UV boundaries; positions, normals and bone assignments are checked.

build.py records this workspace migration from the ORIGINAL installed files; do
not rerun against the already-remapped model. Its DDS writer is extracted from
work/zaslon-user-paint/build.py. Original meshes/mesh blueprint are backed up in:
F:\FAF-Development\outputs\Thuunar\tracks-20261207-121119

Validation: both SCMs, all material mip levels, fixed/scrolling UV regions and
installed/repository byte equality checked. Side preview is a software render
of exported SCM/DDS, not an in-game screenshot. Native direction and apparent
speed during travel/reverse/turning still need a FAF match check.
