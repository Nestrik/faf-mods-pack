from pathlib import Path
import struct,io,json,hashlib,shutil
import numpy as np
from PIL import Image,ImageFilter
P=Path(__file__).resolve().parent;D=P/'stage/units/GGA0407';D.mkdir(parents=True,exist_ok=True)
M=Path('C:/Users/admin/Documents/My Games/Gas Powered Games/Supreme Commander Forged Alliance/mods/PRU_Local_Development/units/GGA0407')
a=np.array(Image.open(M/'albedo.dds').convert('RGBA'));H,W=a.shape[:2];assert (W,H)==(4096,2048)
# Sculpt negative height from the user's team mask only. Existing leg materials
# and underside live in the left half, which retains its neutral normal map.
height=np.zeros((H,W),dtype='float32')
for box,depth in [((2048,0,3072,1024),1.6),((2048,1024,3072,2048),1.6)]:
 x0,y0,x1,y1=box;mask=Image.fromarray(a[y0:y1,x0:x1,3]).filter(ImageFilter.GaussianBlur(1.15));height[y0:y1,x0:x1]=-np.array(mask,dtype='float32')/255*depth
for row in range(8):
 for col in range(4):
  x=3072+col*256;y=row*256
  mask=Image.fromarray(a[y:y+256,x:x+256,3]).filter(ImageFilter.GaussianBlur(.9))
  height[y:y+256,x:x+256]=-np.array(mask,dtype='float32')/255*.8
gy,gx=np.gradient(height);norm=np.stack((-gx,-gy,np.ones_like(gx)),axis=-1);norm/=np.linalg.norm(norm,axis=2,keepdims=True)
def encode(n):
 arr=np.zeros(n.shape[:2]+(4,),dtype='uint8');arr[:,:,3]=np.rint((n[:,:,0]*.5+.5)*255).astype('uint8');arr[:,:,1]=np.rint((n[:,:,1]*.5+.5)*255).astype('uint8');return arr
chunks=[];count=0;n=norm.copy()
while True:
 im=Image.fromarray(encode(n));out=io.BytesIO();im.save(out,format='DDS',pixel_format='DXT5');data=out.getvalue();chunks.append(data[128:]);count+=1
 if im.size==(1,1):break
 wh=(max(1,im.width//2),max(1,im.height//2));n=np.stack([np.asarray(Image.fromarray(n[:,:,c]).resize(wh,Image.Resampling.BOX)) for c in range(3)],axis=-1);n/=np.maximum(np.linalg.norm(n,axis=2,keepdims=True),1e-8)
hdr=bytearray(data[:128]);struct.pack_into('<I',hdr,8,0xa1007);struct.pack_into('<4I',hdr,12,H,W,W*H,0);struct.pack_into('<I',hdr,28,count);struct.pack_into('<I',hdr,108,0x401008);(D/'normalsTS.dds').write_bytes(hdr+b''.join(chunks))
decoded=np.array(Image.open(D/'normalsTS.dds').convert('RGBA'))
nx=decoded[:,:,3]/255*2-1;ny=decoded[:,:,1]/255*2-1;nz=np.sqrt(np.clip(1-nx*nx-ny*ny,0,1))
# Blender uses a vertically flipped UV convention; flip green for its preview.
preview=np.stack((nx,-ny,nz),axis=-1);Image.fromarray(np.rint((preview*.5+.5)*255).clip(0,255).astype('uint8')).save(P/'normal_preview.png')
Image.fromarray(np.rint((height+1.6)/1.6*255).clip(0,255).astype('uint8')).save(P/'height_recessed.png')
assert height.max()==0 and height.min()<0
assert np.max(np.abs(norm[:,:2048,:2]))==0
# A negative-height valley has normals pointing inward along both edges.
assert np.sum(norm[:,:,0]*gx+norm[:,:,1]*gy)<0
report={'normal_format':'DXT5nm: X in alpha, Y in green','height':'negative = recessed','old_materials_left_half':'flat, unchanged appearance','mips':count,'meshes':[]}
for lod in [0,1]:
 name=f'GGA0407_lod{lod}.scm';b=(M/name).read_bytes();h=struct.unpack_from('<4s11I',b);d=bytearray(b)
 v=np.array([struct.unpack_from('<16f4B',b,h[4]+68*i) for i in range(h[6])]);ii=np.array(struct.unpack_from('<%dH'%h[8],b,h[7])).reshape(-1,3);changed=set();faces=0
 for face in ii:
  vv=v[face]
  if vv[:,12].min()<.5:continue
  e1=vv[1,:3]-vv[0,:3];e2=vv[2,:3]-vv[0,:3];q1=vv[1,12:14]-vv[0,12:14];q2=vv[2,12:14]-vv[0,12:14];det=q1[0]*q2[1]-q1[1]*q2[0]
  assert abs(det)>1e-12,'Degenerate engraved UV face'
  rawt=(e1*q2[1]-e2*q1[1])/det;rawb=(e2*q1[0]-e1*q2[0])/det
  for i in face:
   nn=v[i,3:6];nn=nn/np.linalg.norm(nn);tt=rawt-nn*np.dot(nn,rawt);tt/=np.linalg.norm(tt);bb=np.cross(nn,tt)
   if np.dot(bb,rawb)<0:bb=-bb
   assert abs(np.dot(tt,nn))<1e-6 and abs(np.dot(bb,nn))<1e-6
   struct.pack_into('<6f',d,h[4]+68*int(i)+24,*tt,*bb);changed.add(int(i))
  faces+=1
 restore=bytearray(d)
 for i in changed:o=h[4]+68*i;restore[o+24:o+48]=b[o+24:o+48]
 assert restore==b,'Only tangent and binormal may change'
 (D/name).write_bytes(d);report['meshes'].append({'file':name,'before_sha256':hashlib.sha256(b).hexdigest(),'after_sha256':hashlib.sha256(d).hexdigest(),'updated_faces':faces,'geometry_UV_rig_unchanged':True})
for suffix in ['albedo','specteam']:
 shutil.copy2(M/(suffix+'.dds'),D/(suffix+'.dds'));Image.open(M/(suffix+'.dds')).save(P/(suffix+'.png'))
(P/'verification.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
