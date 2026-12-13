"""Build an arbitrary rigid assembly from a declarative unit brief."""

from collections import defaultdict
from math import radians

import bpy
from mathutils import Euler, Matrix, Vector

from unit_core import (MeshBuilder, add_armature_action, collection, configure_preview,
                       inspect_geometry, make_rigid_rig, material, read_glb_meshes, save_scene, studio)


def add_geometry(mesh, part, asset_root):
    mat, bone = part["material"], part["bone"]
    kind = part["shape"]
    if kind == "box":
        mesh.box(part["center"], part["size"], mat, bone)
    elif kind == "armor":
        mesh.armor(part["sections"], mat, bone, x=part.get("x", 0))
    elif kind == "radial":
        mesh.radial(part["center"], part["profile"], part["sides"], part["axis"],
                    mat, bone, closed=part.get("closed", False))
    elif kind == "glb":
        scale = part.get("scale", [1, 1, 1])
        if len(scale) != 3 or not all(scale):
            raise ValueError("Imported parts need three nonzero scale components")
        rotation = Euler(tuple(radians(angle) for angle in part.get("rotation_deg", (0, 0, 0))))
        transform = (Matrix.Translation(Vector(part.get("offset", (0, 0, 0))))
                     @ rotation.to_matrix().to_4x4() @ Matrix.Diagonal((*scale, 1)))
        for vertices, faces in read_glb_meshes(asset_root / part["path"]):
            mesh.imported_part(vertices, faces, mat, bone, transform,
                               mirrored=transform.to_3x3().determinant() < 0)
    else:
        raise ValueError(f"Unsupported primitive {kind!r}")


def add_clip(rig, action, end):
    def insert():
        for channel in action["channels"]:
            bone = rig.pose.bones[channel["bone"]]
            bone.rotation_mode = "XYZ"
            for frame, value in channel.get("translation", []):
                bone.location = value
                bone.keyframe_insert("location", frame=frame, group=bone.name)
            for frame, value in channel.get("rotation_deg", []):
                bone.rotation_euler = tuple(radians(angle) for angle in value)
                bone.keyframe_insert("rotation_euler", frame=frame, group=bone.name)

    add_armature_action(rig, action["name"], end, insert)


def build(spec, output, asset_root):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = spec["name"]
    model = spec["model"]
    fps, end = model.get("fps", 48), model.get("end", 120)
    target = collection("01 | Model", scene.collection)
    stage = collection("02 | Preview stage", scene.collection)
    materials = {
        "dark": material("Dark shell", (0.19, 0.23, 0.28), 0.4),
        "steel": material("Joint metal", (0.46, 0.50, 0.55), 0.65),
        "accent": material("Accent", (0.72, 0.14, 0.10), 0.5),
        "floor": material("Stage floor", (0.16, 0.19, 0.23)),
        "grid": material("Stage grid", (0.21, 0.25, 0.29)),
    }
    for key, entry in model.get("materials", {}).items():
        materials[key] = material(key, entry["rgb"], entry.get("metallic", 0),
                                  entry.get("roughness", 0.45), entry.get("emission", 0))
    anchors = [(item["name"], item.get("parent"), item["head"], item.get("length", 0.25))
               for item in model["bones"]]
    if not anchors or not model["parts"]:
        raise ValueError("An assembly requires bones and geometry")
    known = set()
    for name, parent, _, length in anchors:
        if name in known or (parent and parent not in known) or length <= 0:
            raise ValueError(f"Invalid or out-of-order bone {name!r}")
        known.add(name)
    rig = make_rigid_rig(target, spec["name"], anchors)
    builders = defaultdict(MeshBuilder)
    for part in model["parts"]:
        if part["bone"] not in known:
            raise ValueError(f"Unknown bone {part['bone']!r}")
        add_geometry(builders[part["group"]], part, asset_root)
    buckets = {group: [mesh.link(group, target, materials, rig)] for group, mesh in builders.items()}
    for action in model["actions"]:
        add_clip(rig, action, end)
    configure_preview(scene, fps, end)
    radius = model.get("preview_radius", 5)
    studio(scene, stage, materials, [
        ("Camera | assembly", (radius, radius * 1.4, radius * 1.25),
         (0, 0, radius * 0.18), radius * 1.9),
    ], radius=radius)
    report = inspect_geometry(scene, buckets, spec, rig)
    report.update({"profile": spec["profile"], "faction": spec["faction"], "tier": spec["tier"]})
    save_scene(scene, rig, output, report, 1)
