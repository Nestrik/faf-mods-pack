from pathlib import Path
import sys,shutil
sys.path.insert(0,'F:/FAF-Development/work/faf-upload/mods/Project Roc Unicorns/source-assets/GGA0101')
from launcher_geometry import render_scm
p=Path('work/thuunar-user-paint');dest=p/'preview';dest.mkdir(exist_ok=True)
for f in (p/'stage/units/GGA0101').iterdir():shutil.copy2(f,dest/f.name.replace('_tube_','_'))
for name,az,el in [('front',30,20),('side',90,12)]:
 render_scm(dest/'GGA0101_lod0.scm',dest,p/f'{name}.png',azimuth=az,elevation=el,size=1000)
