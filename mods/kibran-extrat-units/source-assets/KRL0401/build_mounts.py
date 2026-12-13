"""Build Bastion's original weapon geometry in the stock Brick's model space."""
import argparse
from io import BytesIO
from pathlib import Path
import struct
from zipfile import ZipFile

import numpy as np
from PIL import Image


UNIT = Path(__file__).resolve().parents[2] / 'units' / 'KRL0401'
# Albedo RGB, specular strength, team mask. UVs sample the centres of swatches.
PALETTE = [
    ((40, 42, 43), 100, 0), ((67, 70, 71), 145, 0),
    ((23, 24, 26), 60, 0), ((99, 92, 90), 115, 205),
    ((138, 47, 30), 150, 0), ((107, 110, 109), 178, 0),
]


class Mounts:
    def __init__(self, units_archive):
        self.bones = []
        self.vertices = []
        self.indices = []
        # Use the native joint names, order and bind pose for the mounted walk clip.
        # The exported geometry contains only the original Bastion weapon assemblies.
        self.stock_transforms = []
        with ZipFile(units_archive) as archive:
            member = next(n for n in archive.namelist() if n.lower() == 'units/xrl0305/xrl0305_lod0.scm')
            mesh = archive.read(member)
        signature, version, offset, count = struct.unpack_from('<4s3I', mesh)
        if signature != b'MODL' or version != 5:
            raise ValueError('Expected a Supreme Commander SCM v5 mesh')
        for i in range(count):
            record = struct.unpack_from('<23f4i', mesh, offset + i * 108)
            name_at, parent = record[23:25]
            name = mesh[name_at:mesh.index(0, name_at)].decode('ascii')
            inverse_bind = np.array(record[:16]).reshape(4, 4)
            position = np.linalg.inv(inverse_bind)[3, :3]
            self.bone(name, parent, position)
            self.stock_transforms.append(record[:23])
        self.hull = next(i for i, (name, _, _) in enumerate(self.bones) if name == 'Turret')
        # The custom yaw joints use the Brick upper hull's neutral model-space axes.
        hull_inverse = np.array(self.stock_transforms[self.hull][:16]).reshape(4, 4)
        if not np.allclose(hull_inverse[:3, :3], np.eye(3), atol=1e-5):
            raise ValueError('Unexpected bind orientation of the Brick upper hull')

    def bone(self, name, parent, position):
        self.bones.append((name, parent, np.array(position, dtype=float)))
        return len(self.bones) - 1

    def solid(self, rings, bone, material):
        """Join parallel rings with flat facets and outward-facing end caps."""
        bottom, top = (np.array(r) for r in rings)
        center = (bottom.mean(axis=0) + top.mean(axis=0)) / 2
        faces = [bottom, top]
        for i in range(len(bottom)):
            j = (i + 1) % len(bottom)
            faces.append(np.array([bottom[i], bottom[j], top[j], top[i]]))
        for face in faces:
            normal = np.cross(face[1] - face[0], face[2] - face[0])
            if normal @ (face.mean(axis=0) - center) < 0:
                face = face[::-1]
                normal = -normal
            normal /= np.linalg.norm(normal)
            tangent = face[1] - face[0]
            tangent /= np.linalg.norm(tangent)
            bitangent = np.cross(normal, tangent)
            uv = ((material + 0.5) / 8, 0.5)
            start = len(self.vertices)
            for p in face:
                self.vertices.append((*p, *normal, *tangent, *bitangent, *uv, *uv, bone, 0, 0, 0))
            for i in range(1, len(face) - 1):
                self.indices.extend((start, start + i, start + i + 1))

    def plate(self, bone, center, size, material, taper=0.83):
        x, y, z = center
        w, h, d = np.array(size) / 2
        outline = [(-.70,-1),(.70,-1),(1,-.70),(1,.70),(.70,1),(-.70,1),(-1,.70),(-1,-.70)]
        self.solid([[(x+a*w*k, y+dy, z+b*d*k) for a,b in outline]
                    for dy,k in [(-h,1),(h,taper)]], bone, material)

    def tube(self, bone, x, y, back, front, radius, material, taper=1):
        angles = np.arange(8) * np.pi / 4 + np.pi / 8
        self.solid([[(x+r*np.cos(a), y+r*np.sin(a), z) for a in angles]
                    for z,r in [(back,radius),(front,radius*taper)]], bone, material)

    def turret(self, name, x, y, z, kind):
        heavy = kind == 'proton'
        width = 5.7 if heavy else 3.9
        self.plate(self.hull, (x,y-.55,z), (width,1.35,width), 2)
        yaw = self.bone(name, self.hull, (x,y,z))
        self.plate(yaw, (x,y+.28,z), (width,.9,width*.82), 1)
        pitch_y = y + (1.65 if heavy else 1.05)
        pitch = self.bone(name+'Pitch', yaw, (x,pitch_y,z))
        self.plate(pitch, (x,pitch_y,z), (width*.95,1.7 if heavy else 1.2,width*.86), 0)
        self.plate(pitch, (x,pitch_y+.62,z-.48), (width*.44,.4,width*.56), 2)
        self.plate(pitch, (x,pitch_y+.83,z-.48), (width*.19,.09,width*.40), 3)

        if kind == 'sam':
            offsets = [(-.87,-.34),(-.87,.47),(.87,-.34),(.87,.47)]
        elif kind == 'zapper':
            offsets = [(0,.15)]
        else:
            offsets = [(-width*.22,0),(width*.22,0)]
        for i,(dx,dy) in enumerate(offsets, 1):
            bx, by = x+dx, pitch_y+dy
            if heavy:
                for a,b,r,mat,k in [(-2,3.8,1.15,0,.92),(3.8,8.2,.78,1,.85),
                                    (8.2,12.8,.60,5,.9),(11.9,13.8,.86,0,.87),
                                    (13.8,13.86,.51,2,1),(13.86,13.9,.31,4,.88)]:
                    self.tube(pitch,bx,by,z+a,z+b,r,mat,k)
                length = 13.9
            elif kind == 'sam':
                self.tube(pitch,bx,by,z-1.85,z+1.98,.53,1)
                self.tube(pitch,bx,by,z+1.98,z+2.05,.40,2)
                self.tube(pitch,bx,by,z+2.05,z+2.18,.23,4,.45)
                length = 2.19
            elif kind == 'flak':
                self.tube(pitch,bx,by,z-.4,z+1.7,.50,0)
                self.tube(pitch,bx,by,z+1.7,z+3.20,.32,5)
                self.tube(pitch,bx,by,z+3.20,z+3.63,.42,2,.93)
                length = 3.65
            else:
                self.tube(pitch,bx,by,z-.2,z+1.55,.64,1,.54)
                length = 1.6
            self.bone(name+'M'+str(i), pitch, (bx,by,z+length))

    def build(self):
        for side, sign in [('Left',1),('Right',-1)]:
            x = sign * 9.1
            for z in (-6,6):
                self.plate(self.hull,(sign*6.6,24.7,z),(6.1,3.5,3.9),2)
                self.plate(self.hull,(sign*7.6,26.7,z),(5.5,2.4,3.3),0)
                self.plate(self.hull,(sign*9.95,26.8,z),(.6,1.5,2.4),1)
            self.plate(self.hull,(x,28.1,0),(5.3,1.2,21.9),2,.94)
            self.plate(self.hull,(x,28.8,0),(5.5,.9,22.2),0,.94)
            for z in (-8.1,-2.7,2.7,8.1):
                self.plate(self.hull,(x+sign*2.55,28.85,z),(.48,.47,3.9),1)
                self.plate(self.hull,(x+sign*2.78,28.89,z),(.10,.20,1.9),3)
            self.plate(self.hull,(sign*10.5,19.0,.8),(8.1,3.3,7.5),0)
            for z in (-1.2,.2,1.6,3.0):
                self.plate(self.hull,(sign*14.35,19.03,z),(.75,1.55,.60),1)
            self.turret('Proton'+side,sign*13.1,20.8,.9,'proton')
            for row,z in enumerate((-8.1,-2.7,2.7,8.1)):
                idx = row//2 + (1 if sign == 1 else 3)
                kind = 'sam' if row in (0,3) else 'flak'
                self.turret(kind.title()+str(idx), x,29.8,z,kind)
        self.plate(self.hull,(0,33.5,-2.6),(6.1,2.9,6.3),2)
        self.plate(self.hull,(0,35.0,-2.6),(5.7,.7,5.8),1)
        self.turret('Zapper',0,36,-2.6,'zapper')

    def write(self):
        f = BytesIO(bytes(48))
        f.seek(48)

        def section(tag):
            f.write(b'\xc5' * ((-f.tell()-4) % 32) + tag)
            return f.tell()

        section(b'NAME')
        offsets = []
        for name,_,_ in self.bones:
            offsets.append(f.tell())
            f.write(name.encode('ascii') + b'\0')
        bones = section(b'SKEL')
        for i, ((name,parent,pos),offset) in enumerate(zip(self.bones,offsets)):
            if i < len(self.stock_transforms):
                f.write(struct.pack('<23f4i', *self.stock_transforms[i],offset,parent,0,0))
                continue
            local = pos if parent == -1 else pos-self.bones[parent][2]
            inverse = np.eye(4)
            inverse[3,:3] = -pos
            f.write(struct.pack('<23f4i', *inverse.flat,*local,1,0,0,0,offset,parent,0,0))
        vertices = section(b'VTXL')
        for vertex in self.vertices:
            f.write(struct.pack('<16f4B', *vertex))
        indices = section(b'TRIS')
        f.write(struct.pack(f'<{len(self.indices)}H', *self.indices))
        f.seek(0)
        f.write(struct.pack('<4s11I', b'MODL',5,bones,len(self.bones),vertices,0,len(self.vertices),
                            indices,len(self.indices),0,0,len(self.bones)))
        (UNIT / 'KRL0401_lod0.scm').write_bytes(f.getvalue())


def material(name, swatches):
    image = Image.new('RGBA', (64,8))
    for i in range(8):
        image.paste(swatches[min(i,len(swatches)-1)], (i*8,0,i*8+8,8))
    levels = []
    while True:
        levels.append(image.tobytes('raw','BGRA'))
        if image.size == (1,1):
            break
        size = tuple(max(1,n//2) for n in image.size)
        image = Image.merge('RGBA', [ch.resize(size,Image.Resampling.BOX) for ch in image.split()])
    header = [124,0x2100f,8,64,256,0,len(levels)] + [0]*11
    header += [32,0x41,0,32,0xff0000,0xff00,0xff,0xff000000,0x401008,0,0,0,0]
    (UNIT / ('KRL0401_'+name+'.dds')).write_bytes(b'DDS '+struct.pack('<31I',*header)+b''.join(levels))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('units_archive', type=Path, help='Forged Alliance gamedata/units.scd')
    model = Mounts(parser.parse_args().units_archive)
    model.build()
    model.write()
    material('Albedo', [(*rgb,255) for rgb,_,_ in PALETTE])
    material('SpecTeam', [(s,75,0,t) for _,s,t in PALETTE])
    material('NormalsTS', [(128,128,255,128)] * len(PALETTE))
