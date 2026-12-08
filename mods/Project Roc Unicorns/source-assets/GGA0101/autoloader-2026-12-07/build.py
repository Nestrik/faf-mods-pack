from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
import struct,io,ast,json,math
root=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development')
src=root/'units/GGA0101';out=Path('work/thuunar-autoloader/stage/units/GGA0101');out.mkdir(parents=True,exist_ok=True)
tree=ast.parse(Path('work/zaslon-user-paint/build.py').read_text());exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='dds'],type_ignores=[]),'<dds>','exec'))
W,H=2048,1024
maps={}
for name in ['albedo','specteam','normalsTS']:
 a=np.zeros((H,W,4),dtype=np.uint8)
 if name=='normalsTS':a[:]=[128,128,255,128]
 old=Image.open(src/f'GGA0101_tracks_{name}.dds').convert('RGBA');a[:,:1024]=np.asarray(old)
 # Native scrolling always addresses the FULL texture width; keep 32 links
 # per circuit by resizing the two strip bands independently of body/wheels.
 band=old.crop((0,922,1024,1024))
 a[922:]=np.asarray(Image.merge('RGBA',tuple(c.resize((W,102),Image.Resampling.LANCZOS) for c in band.split())))
 maps[name]=a
mask=Image.new('L',(W,H));d=ImageDraw.Draw(mask)
def line(points,width=4):d.line(points,fill=255,width=width,joint='curve')
def ellipse(cx,cy,rx,ry,width=4):d.ellipse((cx-rx,cy-ry,cx+rx,cy+ry),outline=255,width=width)
def dot(cx,cy,r=5):d.ellipse((cx-r,cy-r,cx+r,cy+r),fill=255)
def curve(points,width=4):line(points,width)
# New engraved crop-circle design on the two exposed hull-metal tiles.
# Shapes are authored in the existing code-native atlas, not baked lighting.
for tile in [0,3]:
 x0=(tile%4)*256;y0=0
 for sign in [-1,1]:
  pts=[]
  for t in np.linspace(0,1,160):
   pts.append((x0+128+sign*(25+55*np.sin(np.pi*t)**1.35),y0+25+334*t))
  curve(pts,4)
  curve([(x0+128+sign*(18+43*np.sin(np.pi*t)**1.35),y0+32+320*t) for t in np.linspace(0,1,160)],2)
 for cy,r in [(102,25),(269,18)]:
  ellipse(x0+128,cy,r,r*1.35,4);ellipse(x0+128,cy,r*.52,r*.70,3);dot(x0+128,cy,5)
 line([(x0+128,138),(x0+128,232)],3)
 for y in [170,205]:dot(x0+128,y,4)
 for sign in [-1,1]:
  line([(x0+128+sign*7,16),(x0+128+sign*14,28),(x0+128+sign*7,40)],2)
  line([(x0+128+sign*7,344),(x0+128+sign*14,356),(x0+128+sign*7,368)],2)
# Tube unrolled to the right half: three transverse bands at each end.
for y in [50,79,108,629,658,687]:line([(1024,y),(2047,y)],6)
for center in [1152,1664]:
 for cy,r in [(285,44),(478,25)]:
  ellipse(center,cy,r,r,5);ellipse(center,cy,r*.63,r*.63,3);ellipse(center,cy,9,9,3)
 for side in [-1,1]:
  for offset in [0,11]:
   curve([(center+side*(20+offset+55*np.sin(np.pi*t)**1.25),140+466*t) for t in np.linspace(0,1,180)],3)
  for cy in [200,380,550]:dot(center+side*58,cy,4)
 line([(center,333),(center,448)],3)
 dot(center,390,5)
 # Restrained radial ticks, not a solid luminous panel.
 for theta in np.linspace(0,2*np.pi,20,endpoint=False):
  line([(center+51*np.cos(theta),285+51*np.sin(theta)),(center+58*np.cos(theta),285+58*np.sin(theta))],2)
mask=mask.filter(ImageFilter.GaussianBlur(.6));m=np.asarray(mask)/255.
alb=maps['albedo'];spec=maps['specteam'];norm=maps['normalsTS']
# Sample the actual neutral hull swatch of Dush'Nai, shader-channel aware.
reference=np.asarray(Image.open(root/'units/GGA0401/GGA0401_optimized_lod0_albedo.dds').convert('RGBA'))
refspec=np.asarray(Image.open(root/'units/GGA0401/GGA0401_optimized_lod0_specteam.dds').convert('RGBA'))
metal=np.median(reference[40:200,30:250,:3].reshape(-1,3),axis=0)
finish=np.median(refspec[40:200,30:250,:2].reshape(-1,2),axis=0)
for tile in range(8):
 x0=tile%4*256;y0=tile//4*384
 factors=[1,.5,1.3,1,.95,.5,.5,.4]
 alb[y0:y0+384,x0:x0+256,:3]=np.clip(metal*factors[tile],0,255)
 alb[y0:y0+384,x0:x0+256,3]=255 if tile==4 else 0
 spec[y0:y0+384,x0:x0+256]=[int(finish[0]),int(finish[1]),0,0]
 norm[y0:y0+384,x0:x0+256]=[128,128,255,128]
alb[:750,1024:,:3]=metal;spec[:750,1024:]=[int(finish[0]),int(finish[1]),0,0]
# Both inner-wall and rim material samples stay outside scrolling rows.
alb[780:900,1100:1400]=[20,24,29,0];spec[780:900,1100:1400]=[55,55,0,0]
alb[780:900,1450:1800]=[57,60,66,0];spec[780:900,1450:1800]=[95,80,0,0]
active=m>.001;alb[:,:,3][active]=np.maximum(alb[:,:,3][active],(m[active]*255).astype(np.uint8))
# Recessed height (negative mask), with softened bevels in packed G/A normal.
height=-np.asarray(mask.filter(ImageFilter.GaussianBlur(1.2)))/255.
gy,gx=np.gradient(height);nx=-gx*1.1;ny=-gy*1.1;inv=1/np.sqrt(1+nx*nx+ny*ny)
region=np.asarray(mask.filter(ImageFilter.GaussianBlur(4)))>0
norm[:,:,3][region]=((nx[region]*inv[region]*.5+.5)*255).astype(np.uint8)
norm[:,:,1][region]=((ny[region]*inv[region]*.5+.5)*255).astype(np.uint8)
# Fixed white light on the four road-wheel rims and hubs, never team tinted.
yy,xx=np.mgrid[768:900,0:1024]
z=xx/1024*12-6; wy=2.6-(yy-768)/132*2.6
rr=np.min(np.stack([np.sqrt((z-c)**2+(wy-1.3)**2) for c in [-4.5,-1.5,1.5,4.5]]),axis=0)
glow=((rr>.53)&(rr<.67))|(rr<.20)
alb[768:900,:1024][glow]=[230,230,230,0]
spec[768:900,:1024][glow]=[90,75,225,0]
for name,a in maps.items():dds(a,out/f'GGA0101_tube_{name}.dds')
mask.save('work/thuunar-autoloader/engraving-mask.png')
rotation=np.array([[1,0,0],[0,np.cos(np.pi/6),np.sin(np.pi/6)],[0,-np.sin(np.pi/6),np.cos(np.pi/6)]])
pivot=np.array([0,3.650000095,-2.700000048])
def face(points,uvs,outward,verts):
 points=np.array(points);uvs=np.array(uvs)
 if np.dot(np.cross(points[1]-points[0],points[2]-points[0]),outward)<0:points=points[::-1];uvs=uvs[::-1]
 for ids in [(0,1,2),(0,2,3)]:
  p=points[list(ids)];uv=uvs[list(ids)]
  n=np.cross(p[1]-p[0],p[2]-p[0]);n/=np.linalg.norm(n)
  e1,e2=p[1]-p[0],p[2]-p[0];d1,d2=uv[1]-uv[0],uv[2]-uv[0];det=d1[0]*d2[1]-d2[0]*d1[1]
  if abs(det)>1e-10:t=(e1*d2[1]-e2*d1[1])/det;b=(e2*d1[0]-e1*d2[0])/det
  else:t=e1;b=np.cross(n,t)
  t/=max(np.linalg.norm(t),1e-8);b/=max(np.linalg.norm(b),1e-8)
  for pos,q in zip(p,uv):verts.append([*(rotation@pos+pivot),*(rotation@n),*(rotation@t),*(rotation@b),*q,*q,1,0,0,0])
report=[]
for lod,sides in [(0,20),(1,10)]:
 raw=(Path('F:/FAF-Development/outputs/Thuunar/tube-20261207-130246/installed')/f'GGA0101_lod{lod}.scm').read_bytes();h=list(struct.unpack_from('<4s11I',raw));v=np.array([struct.unpack_from('<16f4B',raw,h[4]+68*i) for i in range(h[6])]);idx=np.frombuffer(raw,dtype='<u2',offset=h[7],count=h[8]).reshape(-1,3)
 keep=idx[np.all(v[idx,16]!=1,axis=1)];new=v[keep.flatten()].copy()
 static=new[:,13]<.9;new[static,12]*=.5;new[static,14]*=.5
 vertices=list(new)
 # Closed solid wall profile around an OPEN bore. Bevelled front lip, no cap.
 profile=[(-1.6,.85),(-1.4,.94),(-.95,.94),(7.95,.82),(8.85,.88),(9.05,.86),(9.05,.72),(8.84,.68),(-1.6,.68)]
 for j in range(len(profile)):
  z0,r0=profile[j];z1,r1=profile[(j+1)%len(profile)]
  for k in range(sides):
   a0=2*np.pi*k/sides;a1=2*np.pi*(k+1)/sides
   pts=[(r0*np.cos(a0),r0*np.sin(a0),z0),(r1*np.cos(a0),r1*np.sin(a0),z1),(r1*np.cos(a1),r1*np.sin(a1),z1),(r0*np.cos(a1),r0*np.sin(a1),z0)]
   if j<5:
    uv=[(.5+k/sides*.5,(z0+1.6)/10.65*.72),(.5+k/sides*.5,(z1+1.6)/10.65*.72),(.5+(k+1)/sides*.5,(z1+1.6)/10.65*.72),(.5+(k+1)/sides*.5,(z0+1.6)/10.65*.72)]
   else:
    x=.58 if j in [6,7] else .78;uv=[(x,.80),(x+.02,.80),(x+.02,.84),(x,.84)]
   mid=(a0+a1)/2
   if j in [5,8]:outward=np.array([0,0,1 if j==5 else -1])
   else:outward=np.array([np.cos(mid),np.sin(mid),0])*(-1 if j in [6,7] else 1)
   first=len(vertices)
   face(pts,uv,outward,vertices)
   # Smooth the circumference while retaining the profile's real bevel edges.
   if j not in [5,8]:
    radial=z1-z0;axial=-(r1-r0)
    if radial*outward[0]*np.cos(mid)+radial*outward[1]*np.sin(mid)<0:radial=-radial;axial=-axial
    for row in vertices[first:]:
     local=rotation.T@(np.array(row[:3])-pivot);angle=np.arctan2(local[1],local[0])
     n=np.array([radial*np.cos(angle),radial*np.sin(angle),axial]);n/=max(np.linalg.norm(n),1e-8)
     row[3:6]=rotation@n

 # Tapered polygonal fairings and rear feed pods, all on the original turret bone.
 # A closed elliptical profile gives bevels without expensive boolean meshes.
 def pod(cx,cy,stations,rx,ry):
  ns=12 if lod==0 else 6
  for j in range(len(stations)-1):
   z0,f0=stations[j];z1,f1=stations[j+1]
   for k in range(ns):
    a0=2*np.pi*k/ns;a1=2*np.pi*(k+1)/ns
    pts=[(cx+rx*f0*np.cos(a0),cy+ry*f0*np.sin(a0),z0),(cx+rx*f1*np.cos(a0),cy+ry*f1*np.sin(a0),z1),(cx+rx*f1*np.cos(a1),cy+ry*f1*np.sin(a1),z1),(cx+rx*f0*np.cos(a1),cy+ry*f0*np.sin(a1),z0)]
    uv=[(.5+k/ns*.5,.12+j/(len(stations)-1)*.46),(.5+k/ns*.5,.12+(j+1)/(len(stations)-1)*.46),(.5+(k+1)/ns*.5,.12+(j+1)/(len(stations)-1)*.46),(.5+(k+1)/ns*.5,.12+j/(len(stations)-1)*.46)]
    mid=(a0+a1)/2
    outward=np.array([np.cos(mid),np.sin(mid),0.])
    if f0==0:outward=np.array([0.,0.,-1.])
    elif f1==0:outward=np.array([0.,0.,1.])
    # Avoid zero-area end triangles by using a tiny, closed end ring.
    face(pts,uv,outward,vertices)
 # Distinct swept upper spine, ending before the muzzle.
 pod(0,.83,[(-1.55,.03),(-1.15,.85),(1.2,1),(6.9,.45),(8.3,.03)],.62,.35)
 for side in [-1,1]:
  # Rear magazines and forward tapering feed runners.
  pod(side*1.25,.25,[(-2.2,.03),(-1.85,.8),(-1.35,1),(.9,1),(1.65,.55),(2.15,.03)],.48,.65)
  pod(side*.85,.35,[(.5,.03),(1.0,1),(4.9,.75),(7.65,.03)],.27,.28)
  # Three separate collar ribs make the loading mechanism legible.
  for zc in [-1.25,-.65,-.05]:
   pod(side*1.25,.25,[(zc-.12,.90),(zc-.07,1),(zc+.07,1),(zc+.12,.90)],.53,.70)

 new=np.array(vertices);assert len(new)<65536
 assert np.isfinite(new).all()
 assert np.array_equal(new[:len(keep)*3,:6],v[keep.flatten(),:6])
 data=bytearray(raw[:h[4]])
 for row in new:data.extend(struct.pack('<16f4B',*row[:16],*[int(q) for q in row[16:]]))
 pad=32-len(data)%32;pad+=32 if pad<4 else 0;data.extend(b'\xc5'*(pad-4)+b'TRIS');h[6]=len(new);h[7]=len(data);h[8]=len(new)
 data.extend(np.arange(len(new),dtype='<u2').tobytes());struct.pack_into('<4s11I',data,0,*h)
 (out/f'GGA0101_lod{lod}.scm').write_bytes(data)
 report.append({'lod':lod,'triangles':len(new)//3,'retained_chassis_rocket_triangles':len(keep),'tube_triangles':len(new)//3-len(keep),'bone_data_unchanged':data[h[2]:h[2]+108*h[3]]==raw[h[2]:h[2]+108*h[3]]})
s=(src/'GGA0101_mesh.bp').read_text(encoding='utf-8-sig').replace('GGA0101_tracks_','GGA0101_tube_');(out/'GGA0101_mesh.bp').write_text(s,encoding='utf-8')
Path('work/thuunar-autoloader/report.json').write_text(json.dumps({'metal':metal.tolist(),'specular':finish.tolist(),'meshes':report,'muzzle_local_z':9,'tube_mouth_z':9.05,'bore_radius':.68},indent=2));print(report,metal,finish)
