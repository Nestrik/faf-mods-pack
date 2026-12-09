from pathlib import Path
import struct,io,json,hashlib,collections
import numpy as np
from PIL import Image,ImageFilter
P=Path(__file__).resolve().parent;D=P/'stage/units/GGA0407';D.mkdir(parents=True,exist_ok=True)
M=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development/units/GGA0407')
def read(path):
 b=path.read_bytes();h=struct.unpack_from('<4s11I',b);v=np.array([struct.unpack_from('<16f4B',b,h[4]+68*i) for i in range(h[6])]);ii=np.array(struct.unpack_from('<%dH'%h[8],b,h[7])).reshape(-1,3)
 return b,h,v,ii
def extract(name):
 im=Image.open(Path('C:/Users/admin/AppData/Local/Temp')/name).convert('RGB');a=np.asarray(im,dtype=float)
 # Author explicitly designated yellow as a team-color mask. Ignore all
 # neutral pixels, painted metal, lighting and invented surface geometry.
 c=np.minimum(a[:,:,0]-a[:,:,2],a[:,:,1]-a[:,:,2])
 mask=np.clip((c-8)/172,0,1)*255
 mask[(a[:,:,0]<90)|(a[:,:,1]<70)]=0
 return Image.fromarray(mask.astype('uint8')).resize((1024,1024),Image.Resampling.LANCZOS)
body=extract('codex-clipboard-f813893f-3d1b-4e0d-87bd-fcbaf0cb94ed.png');gun=extract('codex-clipboard-d678be9a-5fdf-4832-a912-6a6093826a29.png')
body.save(P/'body_team_mask.png');gun.save(P/'gun_team_mask.png')
W,H=4096,2048
a=np.zeros((H,W,4),dtype=np.uint8);a[:]=(24,24,24,0)
s=np.zeros_like(a);s[:]=(255,203,0,0)
a[:,:2048]=np.array(Image.open(M/'albedo.dds').convert('RGBA'));s[:,:2048]=np.array(Image.open(M/'specteam.dds').convert('RGBA'))
a[:1024,2048:3072,3]=np.array(body);a[1024:,2048:3072,3]=np.array(gun)
b,h,v,ii=read(M/'GGA0407_lod0.scm')
def projection(points):
 lo=points.min(0);hi=points.max(0);c=(lo+hi)/2;scale=max(hi[0]-lo[0],hi[2]-lo[2])*1.15
 return c,scale
bc,bs=projection(v[v[:,16]==1,:3]);gc,gs=projection(v[(v[:,16]>=2)&(v[:,16]<=6),:3])
def top_uv(pos,center,scale):return np.stack((.5-(pos[...,0]-center[0])/scale,.5-(pos[...,2]-center[2])/scale),axis=-1)
def components(v,ii):
 links=collections.defaultdict(list);keys=[(int(r[16]),tuple(np.round(r[:3],5))) for r in v]
 for fi,face in enumerate(ii):
  for vi in face:links[keys[vi]].append(fi)
 left=set(range(len(ii)));groups=[]
 while left:
  todo=[next(iter(left))];ids=[]
  while todo:
   fi=todo.pop()
   if fi not in left:continue
   left.remove(fi);ids.append(fi)
   for vi in ii[fi]:todo.extend(links[keys[vi]])
  vis=np.unique(ii[ids]);vv=v[vis];groups.append({'vertices':vis,'bone':int(vv[0,16]),'lo':vv[:,:3].min(0),'hi':vv[:,:3].max(0)})
 return groups
groups=components(v,ii);gunparts=[g for g in groups if g['bone']==5 and (g['hi']-g['lo'])[2]>.85]
assert len(gunparts)*2<=32
gm=np.array(gun)
for k,g in enumerate(gunparts):
 for side in range(2):
  slot=k*2+side;x=3072+slot%4*256;y=slot//4*256
  lo,hi=g['lo'],g['hi'];extent=hi-lo
  coords=np.zeros((256,3));coords[:,0]=lo[0]+extent[0]*(.12 if side==0 else .88);coords[:,2]=np.linspace(hi[2],lo[2],256)
  q=np.clip((top_uv(coords,gc,gs)*1023).astype(int),0,1023);profile=gm[q[:,1],q[:,0]]/255
  depth=np.linspace(0,1,256)[None,:]
  # Carry the top-edge pattern down the side, and add two restrained
  # longitudinal fillets. Circle positions remain governed by the top mask.
  field=profile[:,None]*(.2+.8*np.exp(-3.5*depth))
  field[:,62:66]=np.maximum(field[:,62:66],.82)
  field[:,184:187]=np.maximum(field[:,184:187],.65)
  field[:8]=0;field[-8:]=0
  a[y:y+256,x:x+256,3]=np.rint(field*255).astype('uint8')

def dds(arr,path):
 im=Image.fromarray(arr);width,height=im.size;chunks=[];count=0
 while True:
  out=io.BytesIO();im.save(out,format='DDS',pixel_format='DXT5');data=out.getvalue();chunks.append(data[128:]);count+=1
  if im.size==(1,1):break
  wh=(max(1,im.width//2),max(1,im.height//2));im=Image.merge('RGBA',tuple(c.resize(wh,Image.Resampling.LANCZOS) for c in im.split()))
 hdr=bytearray(data[:128]);struct.pack_into('<I',hdr,8,0xa1007);struct.pack_into('<4I',hdr,12,height,width,width*height,0);struct.pack_into('<I',hdr,28,count);struct.pack_into('<I',hdr,108,0x401008);path.write_bytes(hdr+b''.join(chunks))
for suffix,arr in [('albedo',a),('specteam',s)]:dds(arr,D/(suffix+'.dds'));Image.open(D/(suffix+'.dds')).save(P/(suffix+'.png'))
report={'source':'User yellow markings only; no source RGB/lighting imported','body_projection_center':bc.tolist(),'gun_projection_center':gc.tolist(),'size':[W,H],'meshes':[]}
for lod in [0,1]:
 file=f'GGA0407_lod{lod}.scm';b,h,v,ii=read(M/file);d=bytearray(b)
 # Retain original atlas at exactly its old pixel size, to preserve legs,
 # white markings, underside, mount and all unrelated material regions.
 uv=v[:,12:14].copy();uv[:,0]*=.5
 part_by_vi={}
 for g in components(v,ii):
  if g['bone']!=5:continue
  gc0=(g['lo']+g['hi'])/2
  k=min(range(len(gunparts)),key=lambda k:np.linalg.norm((gunparts[k]['lo']+gunparts[k]['hi'])/2-gc0))
  if np.linalg.norm((gunparts[k]['lo']+gunparts[k]['hi'])/2-gc0)>.4:continue
  for vi in g['vertices']:part_by_vi[vi]=k
 mapped_body=mapped_top=mapped_side=0
 for face in ii:
  r=v[face];bone=int(r[0,16]);n=r[:,3:6].mean(0)
  # Existing fixed light/recess samples are not paintable ornament surfaces.
  tile=(int(r[0,13]*4)*4+int(r[0,12]*4))
  if tile in [12,14]:continue
  if bone==1 and n[1]>.12:
   q=top_uv(r[:,:3],bc,bs);uv[face]=(q*1024+np.array([2048,0]))/np.array([W,H]);mapped_body+=1
  elif bone==5 and n[1]>.12:
   q=top_uv(r[:,:3],gc,gs);uv[face]=(q*1024+np.array([2048,1024]))/np.array([W,H]);mapped_top+=1
  elif bone==5 and abs(n[0])>.3 and face[0] in part_by_vi:
   k=part_by_vi[face[0]];g=gunparts[k];lo,hi=g['lo'],g['hi'];side=0 if n[0]<0 else 1;slot=k*2+side
   q=np.stack(((hi[1]-r[:,1])/max(hi[1]-lo[1],1e-6),(hi[2]-r[:,2])/max(hi[2]-lo[2],1e-6)),axis=-1);q=np.clip(q,0,1)
   uv[face]=(q*239+8+np.array([3072+slot%4*256,slot//4*256]))/np.array([W,H]);mapped_side+=1
 for i,q in enumerate(uv):struct.pack_into('<4f',d,h[4]+68*i+48,*q,*q)
 restore=bytearray(d)
 for i in range(h[6]):o=h[4]+68*i;restore[o+48:o+64]=b[o+48:o+64]
 assert restore==b,'Geometry, normals or rig changed'
 assert np.all((uv>=0)&(uv<=1))
 (D/file).write_bytes(d)
 report['meshes'].append({'file':file,'before_sha256':hashlib.sha256(b).hexdigest(),'after_sha256':hashlib.sha256(d).hexdigest(),'body_top_faces':mapped_body,'gun_top_faces':mapped_top,'gun_side_faces':mapped_side,'triangles':h[8]//3,'only_UV_changed':True})
report['mask_solid_pixels']={'body':int((np.array(body)>200).sum()),'gun':int((np.array(gun)>200).sum())}
(P/'verification.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
