from pathlib import Path
import numpy as np
from PIL import Image,ImageFilter,ImageDraw
import ast,struct,io,json,collections,hashlib
P=Path(__file__).resolve().parent;D=P/'stage/units/GGA0101';D.mkdir(parents=True,exist_ok=True)
M=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development/units/GGA0101')
tree=ast.parse(Path('work/zaslon-user-paint/build.py').read_text());exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in ['dds','read','components']],type_ignores=[]),'helpers','exec'))
def mask(name):
 a=np.array(Image.open(Path('C:/Users/admin/AppData/Local/Temp')/name).convert('RGB'),dtype=float)
 f=np.clip((np.minimum(a[:,:,0]-a[:,:,2],a[:,:,1]-a[:,:,2])-10)/180,0,1)
 f[(a[:,:,0]<100)|(a[:,:,1]<85)]=0
 return Image.fromarray(np.uint8(f*255)).resize((1024,1024),Image.Resampling.LANCZOS)
body=mask('codex-clipboard-1193dc13-98f1-45ba-b585-40f1535754ed.png')
gun=mask('codex-clipboard-3304141d-7bdf-4a93-9fbc-6fc42a88137e.png')
body.save(P/'body-mask.png');gun.save(P/'gun-mask.png')
W,H=4096,2048;maps={}
for name in ['albedo','specteam','normalsTS']:
 a=np.zeros((H,W,4),dtype=np.uint8)
 a[:]= {'albedo':[57,60,66,0],'specteam':[165,142,0,0],'normalsTS':[128,128,255,128]}[name]
 old=Image.open(M/f'GGA0101_tube_{name}.dds').convert('RGBA');a[:1024,:2048]=np.array(old)
 # Native scrolling only uses the bottom ten percent. Preserve cycle length.
 for low,high in [(922,973),(973,1024)]:
  band=old.crop((0,low,2048,high));destlo=round(low*2);desthi=round(high*2)
  a[destlo:desthi]=np.array(Image.merge('RGBA',[c.resize((W,desthi-destlo),Image.Resampling.LANCZOS) for c in band.split()]))
 maps[name]=a
 # Remove superseded procedural ornament from fixed old materials only.
 if name=='albedo':
  a[:768,:1024,3]=0;a[384:768,:256,3]=255
  a[:750,1024:2048,3]=0
 if name=='normalsTS':a[:768,:1024]=[128,128,255,128];a[:750,1024:2048]=[128,128,255,128]
atlas=Image.new('L',(W,H));atlas.paste(body,(2048,0));atlas.paste(gun,(3072,0));d=ImageDraw.Draw(atlas)
# Wrapped feed-pod ornament: same three collar positions as the supplied top.
# Full circumference stripes; small circular medallions repeat every quarter.
for x0 in [2048,3072]:
 def vz(z):return 1024+(2.2-z)/4.4*760
 for z in [-.05,-.65,-1.25]:
  cy=vz(z)
  for shift in [-.065,.065]:d.line([(x0,vz(z+shift)),(x0+1023,vz(z+shift))],fill=255,width=4)
  for u in [.0,.25,.5,.75,1.]:
   cx=x0+u*1024;d.ellipse((cx-14,cy-14,cx+14,cy+14),fill=0,outline=255,width=4)
 # A restrained pair of fore bands around the exposed launch tube.
 if x0==3072:
  d.rectangle((x0,1024,x0+1023,1784),fill=0)
  for z in [8.25,8.5]:
   cy=1024+(9.05-z)/10.65*760
   d.line([(x0,cy),(x0+1023,cy)],fill=255,width=5)
  for u in [.125,.375,.625,.875]:
   cx=x0+u*1024
   d.line([(cx,1150),(cx,1685)],fill=255,width=3)
   d.ellipse((cx-20,1390,cx+20,1430),fill=0,outline=255,width=4)
a=maps['albedo'];nm=maps['normalsTS'];pattern=np.array(atlas)
a[:1800,2048:,3]=pattern[:1800,2048:]
height=-np.array(atlas.filter(ImageFilter.GaussianBlur(1.0)),dtype=float)/255
gy,gx=np.gradient(height);nx=-gx*1.25;ny=-gy*1.25;inv=1/np.sqrt(1+nx*nx+ny*ny)
nm[:1800,2048:,3]=np.uint8((nx[:1800,2048:]*inv[:1800,2048:]*.5+.5)*255)
nm[:1800,2048:,1]=np.uint8((ny[:1800,2048:]*inv[:1800,2048:]*.5+.5)*255)
for name,a in maps.items():dds(a,D/f'GGA0101_tube_{name}.dds');Image.fromarray(a).save(P/(name+'.png'))
rotation=np.array([[1,0,0],[0,np.cos(np.pi/6),np.sin(np.pi/6)],[0,-np.sin(np.pi/6),np.cos(np.pi/6)]])
pivot=np.array([0,3.650000095,-2.700000048]);report=[]
for lod in [0,1]:
 name=f'GGA0101_lod{lod}.scm';b,h,v,ii=read(M/name);out=bytearray(b);uv=v[:,12:14].copy()
 static=uv[:,1]<.9;uv[static]*=.5
 loc=(v[:,:3]-pivot)@rotation;ln=v[:,3:6]@rotation
 podids=set()
 for g in components(v,ii):
  if g['bone']!=1:continue
  ids=g['vertices'];q=loc[ids];center=(q.min(0)+q.max(0))/2
  if abs(abs(center[0])-1.25)<.08 and q[:,2].max()<2.3:podids.update(int(i) for i in ids)
 for face in ii:
  rows=v[face];bone=int(rows[0,16]);n=rows[:,3:6].mean(0)
  if bone==0 and n[1]>.12 and rows[:,13].max()<.75:
   q=np.stack((.5+(rows[:,0]+.0158846378)/15.12830162,.5-(rows[:,2]+.0962853432)/15.12830162),axis=1)
   uv[face]=(q*1024+[2048,0])/[W,H]
  elif bone==1:
   pts=loc[face];normal=ln[face].mean(0)
   if normal[1]>.15 and rows[:,13].max()<.75:
    q=np.stack((.5+pts[:,0]/12.82499981,.5-(pts[:,2]-3.42500019)/12.82499981),axis=1)
    uv[face]=(q*1024+[3072,0])/[W,H]
   elif all(int(i) in podids for i in face):
    cx=1.25 if pts[:,0].mean()>0 else -1.25
    angles=np.arctan2((pts[:,1]-.25)/.65,(pts[:,0]-cx)/.48)/(2*np.pi)
    angles=np.mod(angles,1)
    if np.ptp(angles)>.5:angles[angles<.5]+=1
    uv[face]=np.stack(((2048+angles*1023)/W,(1024+(2.2-pts[:,2])/4.4*760)/H),axis=1)
   elif rows[:,13].max()<.75:
    angles=np.mod(np.arctan2(pts[:,1],pts[:,0])/(2*np.pi),1)
    if np.ptp(angles)>.5:angles[angles<.5]+=1
    uv[face]=np.stack(((3072+angles*1023)/W,(1024+(9.05-pts[:,2])/10.65*760)/H),axis=1)
 # Rebuild tangent frames for new UVs, retaining every normal and position.
 for face in ii:
  pts=v[face,:3];q=uv[face];e1,e2=pts[1]-pts[0],pts[2]-pts[0];d1,d2=q[1]-q[0],q[2]-q[0];det=d1[0]*d2[1]-d2[0]*d1[1]
  if abs(det)>1e-10:
   t=(e1*d2[1]-e2*d1[1])/det;bt=(e2*d1[0]-e1*d2[0])/det
   for i in face:
    n=v[i,3:6];t0=t-n*np.dot(t,n);t0/=max(np.linalg.norm(t0),1e-9);bt0=np.cross(n,t0)*(1 if np.dot(np.cross(n,t0),bt)>=0 else -1)
    struct.pack_into('<6f',out,h[4]+68*int(i)+24,*t0,*bt0)
 for i,q in enumerate(uv):struct.pack_into('<4f',out,h[4]+68*i+48,*q,*q)
 restore=bytearray(out)
 for i in range(h[6]):o=h[4]+68*i;restore[o+24:o+64]=b[o+24:o+64]
 assert bytes(restore)==b
 assert np.allclose(uv[~static],v[~static,12:14])
 (D/name).write_bytes(out);report.append({'lod':lod,'pod_vertices':len(podids),'triangles':h[8]//3,'before_sha256':hashlib.sha256(b).hexdigest()})
(P/'report.json').write_text(json.dumps(report,indent=2));print(report)
