from pathlib import Path
import ast,struct,io,json,hashlib,collections,shutil
import numpy as np
from PIL import Image,ImageFilter
P=Path(__file__).resolve().parent;D=P/'stage/units/GGA0407';D.mkdir(parents=True,exist_ok=True)
M=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development/units/GGA0407')
tree=ast.parse((P.parent/'zaslon-user-paint/build.py').read_text());exec(compile(ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in ['read','dds','projection','top_uv']],type_ignores=[]),'<helpers>','exec'))
b,h,v,ii=read(M/'GGA0407_lod0.scm');bc,bs=projection(v[v[:,16]==1,:3]);ring=v[v[:,16]==2,:3];rc=(ring.min(0)+ring.max(0))/2;target=top_uv(rc,bc,bs)*1254
im=np.asarray(Image.open('C:/Users/admin/AppData/Local/Temp/codex-clipboard-f813893f-3d1b-4e0d-87bd-fcbaf0cb94ed.png').convert('RGB'),dtype=float)
mask=np.clip((np.minimum(im[:,:,0]-im[:,:,2],im[:,:,1]-im[:,:,2])-8)/172,0,1)*255;mask[(im[:,:,0]<90)|(im[:,:,1]<70)]=0
# Shift the internal motif only. The border and side petals are outside
# the deformation support and retain their original pixels exactly.
yy,xx=np.mgrid[:1254,:1254];cx=627.;source_y=788.;delta=float(target[1]-source_y)
half=np.interp(yy,[0,450,650,800,880,1000,1100,1253],[0,85,101,115,107,81,60,0])
def smooth(t):
 t=np.clip(t,0,1);return t*t*(3-2*t)
wx=smooth((half-np.abs(xx-cx))/14)
wy=smooth((yy-480)/230)*smooth((1100-yy)/130)
sy=yy-delta*wx*wy;sx=xx+(cx-float(target[0]))*wx*wy
x0=np.floor(sx).astype(int).clip(0,1253);y0=np.floor(sy).astype(int).clip(0,1253);x1=np.minimum(x0+1,1253);y1=np.minimum(y0+1,1253);fx=sx-x0;fy=sy-y0
warped=(mask[y0,x0]*(1-fx)+mask[y0,x1]*fx)*(1-fy)+(mask[y1,x0]*(1-fx)+mask[y1,x1]*fx)*fy
assert np.array_equal(warped[wx*wy==0],mask[wx*wy==0])
Image.fromarray(np.rint(warped).astype('uint8')).save(P/'body_mask_aligned.png')
tile=np.asarray(Image.fromarray(np.rint(warped).astype('uint8')).resize((1024,1024),Image.Resampling.LANCZOS))
a=np.array(Image.open(M/'albedo.dds').convert('RGBA'));nm=np.array(Image.open(M/'normalsTS.dds').convert('RGBA'));a[:1024,2048:3072,3]=tile
height=-np.asarray(Image.fromarray(tile).filter(ImageFilter.GaussianBlur(1.15)),dtype=float)/255*1.6;gy,gx=np.gradient(height);n=np.stack((-gx,-gy,np.ones_like(gx)),axis=-1);n/=np.linalg.norm(n,axis=2,keepdims=True)
nm[:1024,2048:3072]=(0,128,0,128);nm[:1024,2048:3072,3]=np.rint((n[:,:,0]*.5+.5)*255);nm[:1024,2048:3072,1]=np.rint((n[:,:,1]*.5+.5)*255)
def preserve_other_blocks(name,arr):
 dest=D/name;dds(arr,dest);new=bytearray(dest.read_bytes());old=(M/name).read_bytes();off=128;w=4096;ht=2048;level=0
 while True:
  bw=max(1,(w+3)//4);bh=max(1,(ht+3)//4);scale=2**level
  for row in range(bh):
   for col in range(bw):
    # Only blocks overlapping the changed body tile can be replaced.
    hit=(col*4<3072/scale and (col+1)*4>2048/scale and row*4<1024/scale)
    if not hit:
     start=off+(row*bw+col)*16;new[start:start+16]=old[start:start+16]
  off+=bw*bh*16
  if w==1 and ht==1:break
  w=max(1,w//2);ht=max(1,ht//2);level+=1
 assert off==len(new)==len(old);dest.write_bytes(new)
preserve_other_blocks('albedo.dds',a);preserve_other_blocks('normalsTS.dds',nm);shutil.copy2(M/'specteam.dds',D/'specteam.dds')
report={'source_circle_center':[627,788],'turret_ring_center_on_source':target.tolist(),'shift_down_source_pixels':delta,'perimeter_unchanged':True,'meshes':[]}
for lod in [0,1]:
 file=f'GGA0407_lod{lod}.scm';b,h,v,ii=read(M/file);d=bytearray(b);count=0
 for face in ii:
  r=v[face]
  if int(r[0,16])!=1:continue
  if np.all((r[:,12]>=.5)&(r[:,12]<.75)&(r[:,13]<.5)):continue
  for i in face:struct.pack_into('<4f',d,h[4]+68*int(i)+48,1792/4096,1792/2048,1792/4096,1792/2048)
  count+=1
 (D/file).write_bytes(d);report['meshes'].append({'file':file,'before_sha256':hashlib.sha256(b).hexdigest(),'removed_old_body_faces':count})
for name in ['albedo','specteam','normalsTS']:Image.open(D/(name+'.dds')).save(P/(name+'.png'))
dn=np.array(Image.open(D/'normalsTS.dds'));nx=dn[:,:,3]/255*2-1;ny=dn[:,:,1]/255*2-1;nz=np.sqrt(np.clip(1-nx*nx-ny*ny,0,1));rgb=np.stack((nx,-ny,nz),axis=-1);Image.fromarray(np.rint((rgb*.5+.5)*255).clip(0,255).astype('uint8')).save(P/'normal_preview.png')
(P/'verification.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
