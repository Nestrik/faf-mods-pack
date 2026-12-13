"""Common Blender geometry, rigid rigging, animation and validation for FAF model samples."""

from collections import defaultdict
import json
from math import cos, sin, tau

import bpy
from mathutils import Vector


def collection(name, parent):
    result = bpy.data.collections.new(name)
    parent.children.link(result)
    return result


def material(name, color, metallic=0.0, roughness=0.45, emission=0.0):
    def linear(value):
        return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4

    rgba = tuple(linear(value) for value in color) + (1.0,)
    result = bpy.data.materials.new(name)
    result.diffuse_color = rgba
    result.use_nodes = True
    shader = result.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = rgba
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Emission Color"].default_value = rgba
    shader.inputs["Emission Strength"].default_value = emission
    return result


class MeshBuilder:
    """Merge authored parts into one mesh per assembly, retaining rigid weights."""

    def __init__(self):
        self.vertices = []
        self.faces = []
        self.face_materials = []
        self.smooth = []
        self.groups = defaultdict(list)

    def loft(self, rings, mat, bone=None, *, closed=False, smooth=False, caps=None):
        count = len(rings[0])
        start = len(self.vertices)
        for ring in rings:
            self.vertices.extend(ring)
        if bone:
            self.groups[bone].extend(range(start, len(self.vertices)))

        def face(vertices, material_key, shade=False):
            self.faces.append(tuple(vertices))
            self.face_materials.append(material_key)
            self.smooth.append(shade)

        for index in range(len(rings) if closed else len(rings) - 1):
            first = start + index * count
            second = start + ((index + 1) % len(rings)) * count
            for i in range(count):
                j = (i + 1) % count
                face((first + i, first + j, second + j, second + i), mat, smooth)
        if not closed:
            last = start + (len(rings) - 1) * count
            bottom, top = caps or (mat, mat)
            face(reversed(range(start, start + count)), bottom)
            face(range(last, last + count), top)

    def armor(self, sections, mat, bone, *, x=0.0):
        """Loft chamfered horizontal armor sections from bottom to top."""
        rings = []
        for z, width, rear, front, cut in sections:
            rings.append([
                (x + px, y, z) for px, y in (
                    (-width + cut, rear), (width - cut, rear), (width, rear + cut),
                    (width, front - cut), (width - cut, front),
                    (-width + cut, front), (-width, front - cut), (-width, rear + cut),
                )
            ])
        self.loft(rings, mat, bone)

    def box(self, center, size, mat, bone=None):
        x, y, z = center
        w, d, h = (length / 2 for length in size)
        self.loft([
            [(x - w, y - d, level), (x + w, y - d, level),
             (x + w, y + d, level), (x - w, y + d, level)]
            for level in (z - h, z + h)
        ], mat, bone)

    def radial(self, center, profile, n, axis, mat, bone=None, *, closed=False, smooth=True, caps=None):
        longitudinal = Vector(axis)
        reference = Vector((1, 0, 0)) if abs(longitudinal.x) < 0.9 else Vector((0, 1, 0))
        across = (reference - longitudinal * reference.dot(longitudinal)).normalized()
        up = longitudinal.cross(across)
        origin = Vector(center)
        directions = [
            across * cos(tau * i / n) + up * sin(tau * i / n)
            for i in range(n)
        ]
        rings = [
            [origin + longitudinal * offset + direction * radius for direction in directions]
            for offset, radius in profile
        ]
        self.loft(rings, mat, bone, closed=closed, smooth=smooth, caps=caps)

    def imported_part(self, coordinates, faces, mat, bone, transform, *, mirrored=False):
        offset = len(self.vertices)
        self.vertices.extend(transform @ coord for coord in coordinates)
        self.groups[bone].extend(range(offset, len(self.vertices)))
        for corners, smooth in faces:
            corners = corners[::-1] if mirrored else corners
            self.faces.append(tuple(offset + index for index in corners))
            self.face_materials.append(mat)
            self.smooth.append(smooth)

    def link(self, name, target, materials, rig=None):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.vertices, [], self.faces)
        if mesh.validate():
            raise ValueError(f"Blender corrected invalid geometry in {name}")
        mesh.update()
        slots = {key: i for i, key in enumerate(dict.fromkeys(self.face_materials))}
        for key in slots:
            mesh.materials.append(materials[key])
        for polygon, key, smooth in zip(mesh.polygons, self.face_materials, self.smooth):
            polygon.material_index = slots[key]
            polygon.use_smooth = smooth
        obj = bpy.data.objects.new(name, mesh)
        target.objects.link(obj)
        if rig:
            for bone, vertices in self.groups.items():
                obj.vertex_groups.new(name=bone).add(vertices, 1.0, "REPLACE")
            modifier = obj.modifiers.new("Rigid part skinning", "ARMATURE")
            modifier.object = rig
            obj.parent = rig
        return obj


def mounted_object(obj, rig, bone):
    obj.parent = rig
    obj.parent_type = "BONE"
    obj.parent_bone = bone
    obj.location.y = -rig.data.bones[bone].length


def read_glb_meshes(path):
    """Copy imported mesh data in Blender coordinates and remove the temporary objects."""
    existing = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    imported = set(bpy.data.objects) - existing
    result = []
    for obj in sorted(imported, key=lambda entry: entry.name):
        if obj.type != "MESH":
            continue
        points = [obj.matrix_world @ vertex.co for vertex in obj.data.vertices]
        mirrored = obj.matrix_world.to_3x3().determinant() < 0
        faces = [(tuple(polygon.vertices[::-1] if mirrored else polygon.vertices), polygon.use_smooth)
                 for polygon in obj.data.polygons]
        result.append((points, faces))
    for obj in imported:
        bpy.data.objects.remove(obj, do_unlink=True)
    if not result or not any(points for points, _ in result):
        raise ValueError(f"No mesh geometry in {path}")
    return result


def drive_distance(frame, timing):
    span = timing["drive_stop"] - timing["drive_start"]
    elapsed = max(0, min(span, frame - timing["drive_start"]))
    ramp = min(22, span / 3)
    max_speed = timing["drive_distance"] / (span - ramp)
    if elapsed <= ramp:
        return max_speed * elapsed ** 2 / (2 * ramp)
    if elapsed >= span - ramp:
        return timing["drive_distance"] - max_speed * (span - elapsed) ** 2 / (2 * ramp)
    return max_speed * (elapsed - ramp / 2)


def fcurves(action, slot):
    return action.layers[0].strips[0].channelbag(slot).fcurves


def interpolate_action(action, slot, interpolation="LINEAR"):
    for curve in fcurves(action, slot):
        for key in curve.keyframe_points:
            key.interpolation = interpolation


def add_armature_action(rig, name, end, insert_keys):
    action = bpy.data.actions.new(name)
    animation = rig.animation_data_create()
    animation.action = action
    slot = action.slots.new("OBJECT", rig.name)
    animation.action_slot = slot
    insert_keys()
    interpolate_action(action, slot)
    animation.action = None
    track = animation.nla_tracks.new()
    track.name = name
    strip = track.strips.new(name, 1, action)
    strip.action_slot = slot
    strip.action_frame_start = 1
    strip.action_frame_end = end
    strip.blend_type = "REPLACE"
    strip.extrapolation = "NOTHING"


def point_at(obj, aim):
    obj.rotation_euler = (Vector(aim) - obj.location).to_track_quat("-Z", "Y").to_euler()


def make_rigid_rig(target, name, anchors, *, non_deform=()):
    """Anchors are ordered (name, parent, absolute rest head, displayed length)."""
    data = bpy.data.armatures.new(f"{name} joints")
    rig = bpy.data.objects.new(f"{name} | Animation rig", data)
    target.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, parent, head, length in anchors:
        bone = data.edit_bones.new(name)
        bone.head = head
        bone.tail = Vector(head) + Vector((0, length, 0))
        if parent:
            bone.parent = data.edit_bones[parent]
        bone.use_deform = name not in non_deform
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.show_in_front = True
    return rig


def inspect_geometry(scene, buckets, spec, rig):
    report = {"name": spec["name"], "blender": bpy.app.version_string, "geometry": {}}
    scene.frame_set(1)
    depsgraph = bpy.context.evaluated_depsgraph_get()
    for name, objects in buckets.items():
        triangles = 0
        vertices = 0
        for obj in objects:
            evaluated = obj.evaluated_get(depsgraph)
            mesh = evaluated.to_mesh()
            mesh.calc_loop_triangles()
            triangles += len(mesh.loop_triangles)
            vertices += len(mesh.vertices)
            if any(triangle.area < 1e-9 for triangle in mesh.loop_triangles):
                raise ValueError(f"Degenerate evaluated triangle in {obj.name}")
            evaluated.to_mesh_clear()
            if any(len(vertex.groups) != 1 or vertex.groups[0].weight != 1.0 for vertex in obj.data.vertices):
                raise ValueError(f"{obj.name} has geometry without a single rigid weight")
        budget = spec["budget"][name]
        if triangles > budget:
            raise ValueError(f"{name}: {triangles} triangles exceed the budget of {budget}")
        report["geometry"][name] = {"budget": budget, "triangles": triangles, "vertices": vertices}
    report["model_triangles"] = sum(group["triangles"] for group in report["geometry"].values())
    report["model_budget"] = sum(group["budget"] for group in report["geometry"].values())
    report["bones"] = len(rig.data.bones)
    animation = rig.animation_data
    report["animation_actions"] = [track.name for track in animation.nla_tracks] if animation else []
    return report


def save_scene(scene, rig, output, report, frame):
    output.parent.mkdir(parents=True, exist_ok=True)
    output.with_suffix(".report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    scene.frame_set(frame)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = rig
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                view = area.spaces.active
                if scene.camera:
                    view.region_3d.view_perspective = "CAMERA"
                    view.region_3d.view_camera_zoom = 2
                view.shading.color_type = "MATERIAL"
                view.overlay.show_overlays = False
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(output))


def studio(scene, target, materials, cameras, *, radius=6.0, focus_y=0.0, follow=()):
    floor = MeshBuilder()
    floor.box((0, 0, -0.068), (180, 180, 0.07), "floor")
    floor.link("Stage floor", target, materials)
    grid = MeshBuilder()
    for line in range(-13, 14):
        coord = 2 * line
        grid.box((coord, 0, -0.03), (0.014, 52, 0.004), "grid")
        grid.box((0, coord, -0.03), (52, 0.014, 0.004), "grid")
    grid.link("Stage scale grid", target, materials)

    world = bpy.data.worlds.new("Studio world")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.22, 0.28, 0.41, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.42
    scene.world = world
    for name, xyz, color, strength in (
        ("Key | warm softbox", (-0.9, 1.15, 1.95), (1.0, 0.84, 0.69), 62),
        ("Fill | neutral", (1.2, 0.6, 1.25), (0.80, 0.88, 1.0), 44),
        ("Rim | cold strip", (-0.6, -1.0, 1.4), (0.54, 0.73, 1.0), 74),
        ("Roof | neutral", (0.35, 0.0, 2.0), (0.95, 0.98, 1.0), 49),
    ):
        data = bpy.data.lights.new(name, "AREA")
        data.energy, data.color, data.size = strength * radius ** 2, color, radius * 1.12
        obj = bpy.data.objects.new(name, data)
        target.objects.link(obj)
        obj.location = Vector(xyz) * radius + Vector((0, focus_y, 0))
        point_at(obj, (0, focus_y, 1.25))

    dolly = bpy.data.objects.new("Camera follow", None)
    target.objects.link(dolly)
    for name, position, aim, width in cameras:
        data = bpy.data.cameras.new(name)
        data.type = "ORTHO"
        data.ortho_scale = width
        obj = bpy.data.objects.new(name, data)
        target.objects.link(obj)
        obj.parent = dolly
        obj.location = position
        point_at(obj, aim)
        if scene.camera is None:
            scene.camera = obj
    for frame, y in follow:
        dolly.location.y = y
        dolly.keyframe_insert("location", index=1, frame=frame)
    if dolly.animation_data:
        animation = dolly.animation_data
        animation.action.name = "Preview camera | follow"
        interpolate_action(animation.action, animation.action_slot)


def configure_preview(scene, fps, end):
    scene.frame_start, scene.frame_end = 1, end
    scene.render.fps = fps
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x, scene.render.resolution_y = 1440, 960
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "AgX"
