from pathlib import Path
import numpy as np
from PIL import Image
import struct,io,ast,json,sys
src=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development/units/GGA0101')
out=Path('work/thuunar-tracks/stage/units/GGA0101');out.mkdir(parents=True,exist_ok=True)
tree=ast.parse(Path('work/zaslon-user-paint/build.py').read_text());exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='dds'],type_ignores=[]),'<dds>','exec'))
W=H=1024
maps={}
for name in ['albedo','specteam','normalsTS']:
 im=Image.open(src/f'GGA0101_{name}.dds').convert('RGBA')
 a=np.zeros((H,W,4),dtype=np.uint8)
 if name=='normalsTS':a[:]=[128,128,255,128]
 a[:768]=np.asarray(Image.merge('RGBA',tuple(c.resize((W,768),Image.Resampling.LANCZOS) for c in im.split())))
 maps[name]=a
# New code-native material bands: fixed silver/dark road-wheel inlays, then
# two horizontally tileable tread strips selected by the native shader's V.
height=np.zeros((H,W));alb=maps['albedo'];spec=maps['specteam']
y,x=np.mgrid[768:900,:W];z=x/W*12-6;wy=2.6-(y-768)/132*2.6
rgb=np.zeros((*x.shape,3))+[30,38,43]
wh=np.zeros(x.shape)
for center in [-4.5,-1.5,1.5,4.5]:
 r=np.sqrt((z-center)**2+(wy-1.3)**2)
 tire=r<.84;rim=r<.68;hub=r<.28
 rgb[tire]=[20,26,30];wh[tire]=.25
 rgb[rim]=[112,126,133];wh[rim]=.55
 groove=(r>.48)&(r<.56);rgb[groove]=[35,45,51];wh[groove]=.25
 rgb[hub]=[153,166,171];wh[hub]=.72
 inner=(r>.12)&(r<.18);rgb[inner]=[53,66,73];wh[inner]=.4
 # Subtle radial metal segments, not bright team-color ornament.
 angle=np.arctan2(wy-1.3,z-center)
 slots=(np.cos(angle*8)>.91)&(r>.3)&(r<.44)
 rgb[slots]=[53,65,72];wh[slots]=.4
alb[768:900,:,:3]=rgb;alb[768:900,:,3]=0
spec[768:900]=[80,100,0,0];height[768:900]=wh
for start,end in [(922,973),(973,1024)]:
 yy,xx=np.mgrid[start:end,:W];v=(yy-start)/(end-start);phase=(xx%32)/32
 rib=(phase>.19)&(phase<.72)
 metal=np.where(rib,96.,30.)
 metal+=np.where((phase>.19)&(phase<.26),35.,0)
 metal-=np.where((phase>.65)&(phase<.72),22.,0)
 edge=(v<.10)|(v>.90);metal[edge]*=.7
 for c,tint in enumerate([.85,.96,1.]):alb[start:end,:,c]=np.clip(metal*tint,0,255)
 alb[start:end,:,3]=0;spec[start:end]=[65,90,0,0]
 height[start:end]=rib.astype(float)*.7
# Packed Seraphim tangent-space normal: X in A, Y in G; metal maps retain alpha data.
gy,gx=np.gradient(height);nx=-gx*1.1;ny=-gy*1.1
inv=1/np.sqrt(1+nx*nx+ny*ny)
norm=maps['normalsTS'];norm[768:,:,0]=128;norm[768:,:,2]=255
norm[768:,:,3]=np.clip((nx[768:]*inv[768:]*.5+.5)*255,0,255)
norm[768:,:,1]=np.clip((ny[768:]*inv[768:]*.5+.5)*255,0,255)
for name,a in maps.items():dds(a,out/f'GGA0101_tracks_{name}.dds')
report=[]
for lod in [0,1]:
 p=src/f'GGA0101_lod{lod}.scm';raw=p.read_bytes();h=list(struct.unpack_from('<4s11I',raw))
 v=np.array([struct.unpack_from('<16f4B',raw,h[4]+68*i) for i in range(h[6])]);idx=np.frombuffer(raw,dtype='<u2',offset=h[7],count=h[8]).reshape(-1,3)
 vertices=[];counts={'belt':0,'wheels':0}
 for face in idx:
  tri=v[face].copy();c=tri[:,:3].mean(0);uv=tri[:,12:14].mean(0);tile=int(uv[0]*4)+int(uv[1]*2)*4
  normal=np.cross(tri[1,:3]-tri[0,:3],tri[2,:3]-tri[0,:3]);normal/=max(np.linalg.norm(normal),1e-8)
  tri[:,13]*=.75;tri[:,15]*=.75
  low=abs(c[0])>2.8 and c[1]<2.15
  belt=abs(c[0])>2.8 and c[1]<2.7 and tile==7
  wheels=low and not belt and abs(normal[0])>.55 and tile in (1,2,3)
  if belt:
   # Continuous distance around the capsule: top runs towards -Z, bottom +Z.
   yy=tri[:,1]-1.35;zz=tri[:,2];L=9.1;radius=1.;perimeter=2*L+2*np.pi
   u=np.empty(3)
   for k,(a,b) in enumerate(zip(yy,zz)):
    if b>L/2:dist=np.arctan2(b-L/2,a)%(2*np.pi)
    elif b<-L/2:dist=np.pi+L+(np.arctan2(-b-L/2,-a)%(2*np.pi))
    elif a>=0:dist=perimeter-(b+L/2)
    else:dist=np.pi+(L/2-b)
    u[k]=dist/perimeter
   # Unwrap the single seam per triangle to avoid backwards interpolation.
   if np.ptp(u)>.5:u[u<.5]+=1
   cross=np.clip((tri[:,0]-(np.sign(c[0])*3.65-.75))/1.5,0,1)
   tri[:,12]=u;tri[:,13]=(.955 if c[0]>0 else .905)+cross*.04
   counts['belt']+=1
  elif wheels:
   tri[:,12]=np.clip((tri[:,2]+6)/12,0,1)
   tri[:,13]=.75+np.clip((2.6-tri[:,1])/2.6,0,1)*(132/1024)
   counts['wheels']+=1
  if belt or wheels:
   tri[:,14:16]=tri[:,12:14]
   e1,e2=tri[1,:3]-tri[0,:3],tri[2,:3]-tri[0,:3];d1,d2=tri[1,12:14]-tri[0,12:14],tri[2,12:14]-tri[0,12:14];det=d1[0]*d2[1]-d2[0]*d1[1]
   if abs(det)>1e-10:
    t=(e1*d2[1]-e2*d1[1])/det;b=(e2*d1[0]-e1*d2[0])/det
    tri[:,6:9]=t/max(np.linalg.norm(t),1e-8);tri[:,9:12]=b/max(np.linalg.norm(b),1e-8)
  vertices.extend(tri)
 new=np.array(vertices);assert len(new)<65536
 # Positions, normals, bone indices and the entire original skeleton are preserved.
 assert np.array_equal(new[:,:6],v[idx.flatten(),:6])
 assert np.array_equal(new[:,16:],v[idx.flatten(),16:])
 data=bytearray(raw[:h[4]])
 for row in new:data.extend(struct.pack('<16f4B',*row[:16],*[int(q) for q in row[16:]]))
 pad=32-len(data)%32;pad=pad+32 if pad<4 else pad;data.extend(b'\xc5'*(pad-4)+b'TRIS')
 h[6]=len(new);h[7]=len(data);data.extend(np.arange(len(new),dtype='<u2').tobytes());struct.pack_into('<4s11I',data,0,*h)
 (out/p.name).write_bytes(data);report.append({'lod':lod,'triangles':len(idx),'mapped':counts})
s=(src/'GGA0101_mesh.bp').read_text(encoding='utf-8-sig')
for name in maps:s=s.replace(f'GGA0101_{name}.dds',f'GGA0101_tracks_{name}.dds')
s=s.replace("ShaderName = 'Seraphim',","ShaderName = 'Seraphim',\n            Scrolling = true,")
(out/'GGA0101_mesh.bp').write_text(s,encoding='utf-8')
Path('work/thuunar-tracks/report.json').write_text(json.dumps(report,indent=2));print(report)
