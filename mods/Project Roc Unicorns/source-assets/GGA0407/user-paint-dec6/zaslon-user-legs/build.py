from pathlib import Path
import struct,io,json,hashlib,ast
import numpy as np
from PIL import Image,ImageFilter
P=Path(__file__).resolve().parent;D=P/'stage/units/GGA0407';D.mkdir(parents=True,exist_ok=True)
M=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development/units/GGA0407')
# Reuse the native mesh reader, welded-component finder and DDS serializer.
tree=ast.parse((P.parent/'zaslon-user-paint/build.py').read_text())
exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in ['read','components','dds']],type_ignores=[]),'<asset helpers>','exec'))
import collections
src=Path('C:/Users/admin/AppData/Local/Temp/codex-clipboard-679cd014-cf81-42ab-8af8-5820fa4cdb9c.png')
im=Image.open(src).convert('RGB');pixels=np.asarray(im,dtype=float);S=im.width;assert im.size==(1254,1254)
yellow=np.clip((np.minimum(pixels[:,:,0]-pixels[:,:,2],pixels[:,:,1]-pixels[:,:,2])-8)/172,0,1)
yellow[(pixels[:,:,0]<90)|(pixels[:,:,1]<70)]=0
# White ornament is brighter than the grayscale rendering, and confined to
# shin/foot. Exclude yellow and all upper-leg/hip highlights explicitly.
white=np.clip((pixels.min(2)-207)/43,0,1)
white[(pixels.max(2)-pixels.min(2)>24)|(yellow>.05)]=0
white[:600]=0;white[:,420:]=0
yellow=Image.fromarray(np.rint(yellow*255).astype('uint8'));white=Image.fromarray(np.rint(white*255).astype('uint8'))
yellow.save(P/'source_team_mask.png');white.save(P/'source_white_mask.png')
a=np.array(Image.open(M/'albedo.dds').convert('RGBA'));sp=np.array(Image.open(M/'specteam.dds').convert('RGBA'));nm=np.array(Image.open(M/'normalsTS.dds').convert('RGBA'));H,W=a.shape[:2];assert (W,H)==(4096,2048)
# These four legacy tiles belong exclusively to legs. Reuse them without
# moving any body or weapon UVs, or enlarging the texture atlas.
boxes={4:(320,275,895,535),6:(151,600,359,1030),7:(77,315,395,638),8:(161,1018,389,1112)}
for tile,box in boxes.items():
 x=tile%4*512;y=tile//4*512
 tm=np.asarray(yellow.crop(box).resize((512,512),Image.Resampling.LANCZOS)).copy();wm=np.asarray(white.crop(box).resize((512,512),Image.Resampling.LANCZOS)).copy()
 if tile in [6,8]:tm[:]=0
 else:wm[:]=0
 aa=a[y:y+512,x:x+512];ss=sp[y:y+512,x:x+512]
 aa[:]=(24,24,24,0);ss[:]=(255,203,0,0);aa[:,:,3]=tm
 t=wm.astype('float32')/255
 # Match the native fixed-white Seraphim material, keeping team alpha zero.
 for c,val in enumerate([173,174,173]):aa[:,:,c]=np.rint(24*(1-t)+val*t)
 for c,val in enumerate([90,44,82,0]):ss[:,:,c]=np.rint(np.array([255,203,0,0])[c]*(1-t)+val*t)
 aa[wm>0,3]=0
 relief=np.maximum(tm,wm);height=-np.asarray(Image.fromarray(relief).filter(ImageFilter.GaussianBlur(1.1)),dtype='float32')/255*.85
 gy,gx=np.gradient(height);n=np.stack((-gx,-gy,np.ones_like(gx)),axis=-1);n/=np.linalg.norm(n,axis=2,keepdims=True)
 nn=nm[y:y+512,x:x+512];nn[:]=(0,128,0,128);nn[:,:,3]=np.rint((n[:,:,0]*.5+.5)*255);nn[:,:,1]=np.rint((n[:,:,1]*.5+.5)*255)
 Image.fromarray(tm).save(P/f'team_tile_{tile}.png');Image.fromarray(wm).save(P/f'white_tile_{tile}.png')
# A neutral spare swatch for unpainted hip balls and narrow connecting faces.
a[1536:2048,1536:2048]=(24,24,24,0);sp[1536:2048,1536:2048]=(255,203,0,0);nm[1536:2048,1536:2048]=(0,128,0,128)
# Existing emitter tile is shared by the white internal wall of knee rings.
for name,array in [('albedo',a),('specteam',sp),('normalsTS',nm)]:dds(array,D/(name+'.dds'));Image.open(D/(name+'.dds')).save(P/(name+'.png'))
b,h,v,ii=read(M/'GGA0407_lod0.scm')
def names_of(b,h):
 out=[]
 for i in range(h[3]):
  r=struct.unpack_from('<16f3f4f4i',b,h[2]+108*i);o=r[23];out.append(b[o:b.index(0,o)].decode())
 return out
names=names_of(b,h);canonical=[i for i,n in enumerate(names) if n.startswith('Leg_L_2_')];pv=v[np.isin(v[:,16],canonical),:3];lo=pv.min(0);hi=pv.max(0);center=(lo+hi)/2;scale=max((hi-lo)[0],(hi-lo)[1])*1.15
refgroups=components(v,ii);report={'white_team_independent':True,'knee_holes':'open, only inner wall emissive','meshes':[]}
for lod in [0,1]:
 file=f'GGA0407_lod{lod}.scm';b,h,v,ii=read(M/file);d=bytearray(b);names=names_of(b,h);component={}
 for g in components(v,ii):
  same=[r for r in refgroups if r['bone']==g['bone']]
  ref=min(same,key=lambda r:np.linalg.norm((r['lo']+r['hi']-g['lo']-g['hi'])/2))
  for i in g['vertices']:component[i]=ref
 uv=v[:,12:14].copy();counts={};inner=0;changed=set();normal_faces=[]
 def swatch(tile):return np.array([(tile%4*512+256)/W,(tile//4*512+256)/H])
 for face in ii:
  vv=v[face];name=names[int(vv[0,16])]
  if not name.startswith('Leg_'):continue
  for i in face:changed.add(int(i))
  part=component[face[0]];extent=part['hi']-part['lo'];c=(part['hi']+part['lo'])/2;normal=vv[:,3:6].mean(0)
  if name.endswith('_Hip'):
   if extent[0]<.8:uv[face]=swatch(15);continue
   tile=4
  elif name.endswith('_Shin'):
   if extent[1]<.8:
    radial=vv[:,:3].mean(0)-c;radial[2]=0;radial/=max(np.linalg.norm(radial),1e-8)
    if np.dot(normal,radial)<-.3:
     uv[face]=swatch(14);inner+=1;continue
    tile=7
   else:tile=6
  elif name.endswith('_Foot'):tile=8
  else:continue
  # Side-view pattern on both broad faces; leave edge-on faces metallic.
  if abs(normal[2])<.12:uv[face]=swatch(15);continue
  xyz=vv[:,:3].copy();xyz[:,0]=-np.abs(xyz[:,0])
  px=(.5+(xyz[:,0]-center[0])/scale)*S;py=(.5-(xyz[:,1]-center[1])/scale)*S
  x0,y0,x1,y1=boxes[tile];q=np.stack(((px-x0)/(x1-x0),(py-y0)/(y1-y0)),axis=-1);q=np.clip(q,.003,.997)
  uv[face]=(q*510+1+np.array([tile%4*512,tile//4*512]))/np.array([W,H]);counts[tile]=counts.get(tile,0)+1;normal_faces.append(face)
 for i in changed:struct.pack_into('<4f',d,h[4]+68*i+48,*uv[i],*uv[i])
 for face in normal_faces:
  vv=v[face];q=uv[face];e1=vv[1,:3]-vv[0,:3];e2=vv[2,:3]-vv[0,:3];q1=q[1]-q[0];q2=q[2]-q[0];det=q1[0]*q2[1]-q1[1]*q2[0]
  if abs(det)<1e-12:continue
  rawt=(e1*q2[1]-e2*q1[1])/det;rawb=(e2*q1[0]-e1*q2[0])/det
  for i in face:
   n=v[i,3:6];n=n/np.linalg.norm(n);t=rawt-n*np.dot(n,rawt);t/=np.linalg.norm(t);bn=np.cross(n,t)
   if np.dot(bn,rawb)<0:bn=-bn
   struct.pack_into('<6f',d,h[4]+68*int(i)+24,*t,*bn)
 restore=bytearray(d)
 for i in changed:o=h[4]+68*i;restore[o+24:o+64]=b[o+24:o+64]
 assert restore==b,'Only leg UV/tangents can change'
 assert inner>0
 (D/file).write_bytes(d);report['meshes'].append({'file':file,'before_sha256':hashlib.sha256(b).hexdigest(),'after_sha256':hashlib.sha256(d).hexdigest(),'painted_faces':counts,'white_inner_ring_faces':inner,'geometry_rig_body_weapon_unchanged':True})
for tile in [6,8]:
 x=tile%4*512;y=tile//4*512;assert a[y:y+512,x:x+512,3].max()==0
decoded=np.array(Image.open(D/'normalsTS.dds').convert('RGBA'));nx=decoded[:,:,3]/255*2-1;ny=decoded[:,:,1]/255*2-1;nz=np.sqrt(np.clip(1-nx*nx-ny*ny,0,1));rgb=np.stack((nx,-ny,nz),axis=-1)
Image.fromarray(np.rint((rgb*.5+.5)*255).clip(0,255).astype('uint8')).save(P/'normal_preview.png')
(P/'verification.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
