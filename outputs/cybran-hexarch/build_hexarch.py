"""Procedural Cybran walker profile. Units are Blender units, with +Y forward."""

from dataclasses import dataclass
from math import cos, pi, radians, sin, sqrt

import bpy
from mathutils import Matrix, Quaternion, Vector

from unit_core import (MeshBuilder, add_armature_action, collection, configure_preview,
                       drive_distance, inspect_geometry, interpolate_action, make_rigid_rig,
                       material, mounted_object, save_scene, studio)


FORWARD = Vector((0, 1, 0))
UP = Vector((0, 0, 1))


@dataclass
class Leg:
    name: str
    side: int
    tripod: str
    hip: Vector
    foot: Vector
    upper: float
    lower: float

    @property
    def bones(self):
        return (f"{self.name}_Hip", f"{self.name}_Knee", f"{self.name}_Foot")


def rgb(hex_color):
    raw = hex_color.removeprefix("#")
    if len(raw) != 6:
        raise ValueError(f"Expected RGB hex triplet, got {hex_color!r}")
    return tuple(int(raw[index:index + 2], 16) / 255 for index in (0, 2, 4))


def finishes(appearance):
    black, red = map(rgb, appearance["palette"])
    return {
        "armor": material("Cybran | charcoal ceramic", black, 0.58, 0.43),
        "silhouette": material("Cybran | edge armor", (0.235, 0.25, 0.27), 0.63, 0.34),
        "inner": material("Cybran | carbon housings", (0.077, 0.086, 0.102), 0.38, 0.53),
        "metal": material("Cybran | linkage metal", (0.33, 0.34, 0.36), 0.76, 0.32),
        "red": material("Cybran | vermilion trim", red, 0.55, 0.35),
        "signal": material("Cybran | scarlet conduits", (1.0, 0.16, 0.075), 0.35, 0.30, 1.9),
        "optic": material("Cybran | laser optics", (1.0, 0.24, 0.105), 0.34, 0.26, 4.8),
        "warm": material("FX | rocket ignition", (1, 0.56, 0.19), 0, 0.4, 4.3),
        "white": material("FX | bright plasma core", (1, 0.90, 0.61), 0, 0.41, 10.0),
        "floor": material("Stage | blue charcoal", (0.13, 0.185, 0.23), 0.15, 0.66),
        "grid": material("Stage | recessed lines", (0.19, 0.24, 0.29), 0, 0.65),
    }


def leg_setup(body):
    width, length, height = body["width"], body["length"], body["hip_height"]
    layout = (
        ("Front", 0.274, 0.652, 2.06, 1.19, 2.06, 2.95),
        ("Mid", 0.0, 0.015, 2.48, 1.28, 2.22, 3.20),
        ("Rear", -0.285, -0.687, 2.14, 1.18, 2.10, 2.98),
    )
    return [
        Leg(f"{label}_{position}", side, "A" if (row + column) % 2 == 0 else "B",
            Vector((side * width * hip_x / 3.55, length * hip_y, height)),
            Vector((side * width * reach / 2, length * foot_y, 0)),
            upper * height / 2.27, lower * height / 2.27)
        for column, (label, side) in enumerate((("L", -1), ("R", 1)))
        for row, (position, hip_y, foot_y, reach, hip_x, upper, lower) in enumerate(layout)
    ]


def foot_goal(leg, distance, walk):
    phase = (distance / walk["stride"] + (0 if leg.tripod == "A" else 0.5)) % 1
    stride = walk["stride"]
    if phase <= 0.5:
        y, z = stride * (0.25 - phase), 0
    else:
        t = (phase - 0.5) * 2
        # Ease the swing in world space; subtract root travel to get the local offset.
        y = stride * (-0.25 + t * t * (3 - 2 * t) - 0.5 * t)
        z = walk["lift"] * sin(pi * t) ** 2
    return leg.foot + Vector((0, y, z))


def solve_leg(leg, foot):
    delta = foot - leg.hip
    distance = delta.length
    if not abs(leg.upper - leg.lower) < distance < leg.upper + leg.lower:
        raise ValueError(f"Foot target outside the reach of {leg.name}: {distance:.3f}")
    axis = delta / distance
    pole = (UP - axis * UP.dot(axis)).normalized()
    projection = (leg.upper ** 2 - leg.lower ** 2 + distance ** 2) / (2 * distance)
    height = sqrt(max(0, leg.upper ** 2 - projection ** 2))
    knee = leg.hip + axis * projection + pole * height
    return (leg.hip, knee, foot)


def span(mesh, start, end, sections, sides, mat, bone, *, closed=False):
    offset = end - start
    mesh.radial(start, [(portion * offset.length, radius) for portion, radius in sections],
                sides, offset.normalized(), mat, bone, closed=closed, smooth=False)


def body_shell(mesh, body):
    dz = body["hip_height"] - 2.27
    width = body["width"] / 3.55
    length = body["length"] / 4.90

    def plate(sections, mat, x=0.0):
        mesh.armor([(z + dz, w * width, rear * length, front * length, cut * min(width, length))
                    for z, w, rear, front, cut in sections], mat, "Root", x=x * width)

    def box(x, y, z, size, mat):
        mesh.box((x * width, y * length, z + dz), size, mat, "Root")

    plate([(1.78, 0.90, -1.88, 1.78, 0.39), (2.14, 1.53, -2.42, 2.36, 0.56),
           (2.72, 1.74, -2.63, 2.64, 0.66), (3.07, 1.50, -2.54, 2.59, 0.66)], "inner")
    plate([(2.72, 1.70, -2.52, 2.67, 0.69), (3.05, 1.77, -2.64, 2.73, 0.68),
           (3.66, 1.43, -2.42, 2.29, 0.52), (3.83, 0.99, -2.05, 1.94, 0.37)], "armor")
    plate([(2.91, 0.93, 1.68, 2.79, 0.38), (3.12, 1.02, 1.56, 2.81, 0.32),
           (3.61, 0.59, 1.52, 2.02, 0.20)], "silhouette")
    plate([(3.56, 0.79, -2.49, -0.93, 0.25), (3.79, 0.85, -2.28, -0.94, 0.28),
           (3.94, 0.60, -2.18, -1.07, 0.18)], "silhouette")
    for side in (-1, 1):
        plate([(2.61, 0.28, -2.40, 2.36, 0.14), (2.90, 0.35, -2.28, 2.37, 0.16),
               (3.34, 0.29, -2.18, 2.28, 0.13)], "armor", x=side * 1.46)
        for y in (-1.57, 0.0, 1.51):
            plate([(2.09, 0.26, y - 0.32, y + 0.32, 0.10), (2.47, 0.40, y - 0.40, y + 0.40, 0.14),
                   (2.72, 0.26, y - 0.29, y + 0.29, 0.10)], "silhouette", x=side * 1.40)
            box(side * 1.75, y, 2.69, (0.09, 0.18, 0.14), "red")
        plate([(3.19, 0.26, 1.50, 2.43, 0.12), (3.46, 0.22, 1.52, 2.39, 0.09)],
              "inner", x=side * 0.68)
        box(side * 0.51, 2.813, 3.114, (0.38, 0.043, 0.083), "signal")
        box(side * 0.76, 2.708, 3.079, (0.15, 0.046, 0.055), "red")
        box(side * 0.86, -1.53, 3.795, (0.43, 1.22, 0.09), "inner")
        for index in range(5):
            box(side * 0.86, -1.99 + 0.217 * index, 3.857, (0.40, 0.067, 0.056), "metal")
        plate([(1.90, 0.21, 1.24, 2.28, 0.13), (2.13, 0.36, 1.21, 2.50, 0.12),
               (2.33, 0.34, 1.21, 2.41, 0.12)], "inner", x=side * 0.62)
        box(side * 0.45, -2.574, 2.77, (0.24, 0.05, 0.075), "signal")


def leg_shell(mesh, leg, points):
    hip, knee, foot = points
    upper, lower, pad = leg.bones
    side = leg.side
    axis = (side, 0, 0)
    mesh.radial(hip, [(-0.18, 0.36), (0.16, 0.36), (0.26, 0.29)], 10, axis, "inner", upper)
    mesh.radial(hip, [(0.23, 0.262), (0.31, 0.262), (0.31, 0.197), (0.23, 0.197)],
                6, axis, "red", upper, closed=True, smooth=False)
    span(mesh, hip, knee, [(0.09, 0.23), (0.20, 0.38), (0.65, 0.32), (0.91, 0.20)],
         6, "armor", upper)
    offset = Vector((0, 0, 0.13))
    span(mesh, hip + offset, knee + offset,
         [(0.20, 0.22), (0.35, 0.29), (0.63, 0.235), (0.75, 0.17)], 5, "silhouette", upper)
    span(mesh, hip + Vector((0, 0, 0.28)), knee + Vector((0, 0, 0.28)),
         [(0.34, 0.044), (0.61, 0.044)], 5, "signal", upper)
    for index in (-1, 1):
        link = Vector((0, index * 0.176, -0.14))
        span(mesh, hip + link, knee + link, [(0.18, 0.077), (0.84, 0.050)],
             6, "metal", upper)
    mesh.radial(knee, [(-0.23, 0.29), (0.22, 0.29), (0.28, 0.25)],
                10, axis, "inner", lower)
    mesh.radial(knee, [(0.275, 0.195), (0.309, 0.195), (0.309, 0.147), (0.275, 0.147)],
                6, axis, "red", lower, closed=True, smooth=False)
    mesh.radial(knee, [(0.272, 0.114), (0.313, 0.114)], 6, axis, "metal", lower, smooth=False)
    span(mesh, knee, foot, [(0.05, 0.22), (0.20, 0.38), (0.56, 0.25), (0.91, 0.14)],
         6, "armor", lower)
    outside = Vector((side * 0.133, 0, 0))
    span(mesh, knee + outside, foot + outside,
         [(0.17, 0.25), (0.27, 0.27), (0.64, 0.16), (0.76, 0.093)], 5, "silhouette", lower)
    span(mesh, knee + outside * 2, foot + outside * 2,
         [(0.27, 0.025), (0.50, 0.025), (0.57, 0.015)], 5, "signal", lower)
    back = Vector((0, -0.153, 0.026))
    span(mesh, knee + back, foot + back, [(0.20, 0.066), (0.63, 0.064), (0.82, 0.038)],
         6, "metal", lower)
    x, y, z = foot
    mesh.radial((x, y, z + 0.14), [(0.0, 0.136), (0.155, 0.136)], 8, (0, 0, 1), "metal", pad)
    for toe in (-1, 1):
        mesh.armor([(z + 0.006, 0.11, y - 0.25, y + 0.42, 0.087),
                    (z + 0.10, 0.128, y - 0.26, y + 0.40, 0.088),
                    (z + 0.23, 0.086, y - 0.17, y + 0.25, 0.070)],
                   "armor", pad, x=x + toe * 0.142)
        mesh.box((x + toe * 0.143, y + 0.20, z + 0.20), (0.09, 0.14, 0.04), "red", pad)


def mounts(spec):
    w, l = spec["body"]["width"], spec["body"]["length"]
    z = spec["body"]["hip_height"] + 1.50
    positions = ((-0.33 * w, 0.111 * l), (0.33 * w, 0.111 * l), (0, -0.342 * l))
    racks = []
    for index, (x, y) in enumerate(positions[:spec["weapons"]["launchers"]]):
        name = f"Rack_{index + 1}"
        yaw = Vector((x, y, z))
        tilt = yaw + Vector((0, 0, 0.43))
        lanes = (-0.230, 0.230) if spec["weapons"]["missiles_per_launcher"] == 2 else (0.0,)
        tips = [(f"{name}_Tube_{slot + 1}", tilt + Vector((dx, 0.79, 0)))
                for slot, dx in enumerate(lanes)]
        racks.append((name, yaw, tilt, tips))
    laser = Vector((0, 0.085 * l, z + 0.92))
    return racks, laser


def rocket_mount(mesh, name, turn, tilt, tips):
    yaw, pitch = f"{name}_Yaw", f"{name}_Pitch"
    axis = (0, 0, 1)
    mesh.radial(turn, [(-0.30, 0.58), (-0.13, 0.52), (0.08, 0.47)], 10, axis, "inner", yaw, smooth=False)
    mesh.radial(turn, [(0.045, 0.43), (0.14, 0.375)], 10, axis, "red", yaw, smooth=False)
    x, y, z = tilt
    mesh.armor([(z - 0.32, 0.30, y - 0.25, y + 0.26, 0.09),
                (z - 0.12, 0.47, y - 0.29, y + 0.27, 0.10),
                (z + 0.015, 0.38, y - 0.25, y + 0.25, 0.10)], "silhouette", yaw, x=x)
    mesh.armor([(z - 0.23, 0.31, y - 0.68, y + 0.51, 0.16),
               (z - 0.12, 0.47, y - 0.64, y + 0.57, 0.17),
               (z + 0.20, 0.47, y - 0.65, y + 0.55, 0.17),
               (z + 0.30, 0.33, y - 0.54, y + 0.49, 0.14)], "armor", pitch, x=x)
    # Keep the opening at each tube mouth exposed ahead of the shroud.
    for _, tip in tips:
        mesh.radial(tip, [(-0.42, 0.202), (0.0, 0.199), (0.0, 0.137), (-0.42, 0.143)],
                   8, (0, 1, 0), "metal", pitch, closed=True, smooth=False)
        mesh.radial(tip, [(-0.34, 0.145), (-0.315, 0.145)],
                   8, (0, 1, 0), "inner", pitch, smooth=False)
        mesh.box((tip.x, y - 0.05, z + 0.306), (0.137, 0.69, 0.051), "red", pitch)
    for side in (-1, 1):
        mesh.box((x + side * 0.449, y - 0.04, z + 0.058), (0.062, 0.57, 0.080), "signal", pitch)


def laser_mount(mesh, pivot):
    x, y, z = pivot
    mesh.radial((x, y, z - 0.53), [(-0.38, 0.63), (-0.26, 0.73), (0.13, 0.73), (0.34, 0.54)],
                12, (0, 0, 1), "inner", "Laser_Yaw", smooth=False)
    mesh.armor([(z - 0.52, 0.43, y - 0.68, y + 0.51, 0.15),
                (z - 0.29, 0.58, y - 0.77, y + 0.61, 0.23),
                (z + 0.00, 0.40, y - 0.65, y + 0.43, 0.16)], "armor", "Laser_Yaw")
    mesh.radial(pivot, [(-0.86, 0.345), (-0.63, 0.54), (0.27, 0.53), (0.55, 0.44),
                       (1.48, 0.32), (1.72, 0.38), (2.04, 0.38)],
                10, (0, 1, 0), "armor", "Laser_Pitch", smooth=False)
    tip = pivot + Vector((0, 2.29, 0))
    mesh.radial(tip, [(-0.39, 0.352), (-0.27, 0.46), (-0.05, 0.46), (0, 0.383),
                     (0, 0.255), (-0.31, 0.246)], 12, (0, 1, 0), "silhouette",
                "Laser_Pitch", closed=True, smooth=False)
    mesh.radial(tip, [(-0.28, 0.236), (-0.235, 0.221)], 12, (0, 1, 0), "optic", "Laser_Pitch")
    for side in (-1, 1):
        mesh.armor([(z - 0.27, 0.11, y - 0.70, y + 1.70, 0.08),
                    (z + 0.02, 0.15, y - 0.76, y + 1.78, 0.095),
                    (z + 0.19, 0.10, y - 0.64, y + 1.68, 0.08)],
                   "silhouette", "Laser_Pitch", x=side * 0.365)
        mesh.box((side * 0.398, y + 0.61, z + 0.193), (0.073, 1.44, 0.054), "red", "Laser_Pitch")
        for index in range(4):
            mesh.box((side * 0.51, y - 0.57 + index * 0.195, z + 0.03),
                     (0.045, 0.092, 0.101), "signal", "Laser_Pitch")
    mesh.box((0, y + 0.05, z + 0.449), (0.15, 1.14, 0.052), "red", "Laser_Pitch")
    return tip


def bind_rig(target, name, legs, rest, racks, laser, tip):
    anchors = [("Root", None, (0, 0, 0), 0.48)]
    for leg in legs:
        upper, lower, foot = leg.bones
        hip, knee, toe = rest[leg.name]
        anchors.extend(((upper, "Root", hip, 0.28), (lower, upper, knee, 0.24),
                        (foot, lower, toe, 0.20)))
    emitters = set()
    for name_rack, yaw, pitch, tips in racks:
        anchors.extend(((f"{name_rack}_Yaw", "Root", yaw, 0.24),
                        (f"{name_rack}_Pitch", f"{name_rack}_Yaw", pitch, 0.24)))
        anchors.extend((key, f"{name_rack}_Pitch", pos, 0.14) for key, pos in tips)
        emitters.update(key for key, _ in tips)
    if tip is not None:
        anchors.extend((("Laser_Yaw", "Root", laser - Vector((0, 0, 0.55)), 0.28),
                        ("Laser_Pitch", "Laser_Yaw", laser, 0.31),
                        ("Laser_Emitter", "Laser_Pitch", tip, 0.16)))
        emitters.add("Laser_Emitter")
    rig = make_rigid_rig(target, name, anchors, non_deform=emitters)
    for title, names in (("Tripod A", [bone for leg in legs if leg.tripod == "A" for bone in leg.bones]),
                         ("Tripod B", [bone for leg in legs if leg.tripod == "B" for bone in leg.bones]),
                         ("Weapons", [bone for bone, _, _, _ in anchors
                                      if bone.startswith(("Rack", "Laser"))])):
        group = rig.data.collections.new(title)
        for name in names:
            group.assign(rig.data.bones[name])
    return rig


def travel_timing(walk):
    return {"drive_start": walk["start"], "drive_stop": walk["stop"],
            "drive_distance": walk["stride"] * walk["cycles"]}


def pose_leg(bones, leg, rest, current, root_matrix, frame, previous):
    parent = root_matrix
    world_offset = root_matrix.translation
    for index, name in enumerate(leg.bones):
        bone = bones[name]
        rotation = Quaternion()
        if index < 2:
            original = rest[index + 1] - rest[index]
            posed = current[index + 1] - current[index]
            rotation = original.rotation_difference(posed)
        desired = Matrix.Translation(current[index] + world_offset) @ rotation.to_matrix().to_4x4()
        rest_to_parent = bone.parent.bone.matrix_local.inverted() @ bone.bone.matrix_local
        bone.matrix_basis = (parent @ rest_to_parent).inverted() @ desired
        key_rotation = bone.rotation_quaternion.copy()
        if name in previous and key_rotation.dot(previous[name]) < 0:
            key_rotation.negate()
            bone.rotation_quaternion = key_rotation
        previous[name] = key_rotation
        bone.keyframe_insert("location", frame=frame, group=name)
        bone.keyframe_insert("rotation_quaternion", frame=frame, group=name)
        parent = desired


def animate_rig(rig, legs, rest, racks, spec):
    walk = spec["walk"]
    timing = travel_timing(walk)
    end = spec["animation"]["end"]
    weapons = spec["weapons"]
    bones = rig.pose.bones
    for leg in legs:
        for name in leg.bones:
            bones[name].rotation_mode = "QUATERNION"

    def walk_keys():
        previous = {}
        for frame in range(1, end + 1):
            distance = drive_distance(frame, timing)
            bones["Root"].location.y = distance
            bones["Root"].keyframe_insert("location", index=1, frame=frame, group="Root")
            transfer = Matrix.Translation((0, distance, 0))
            for leg in legs:
                pose_leg(bones, leg, rest[leg.name], solve_leg(leg, foot_goal(leg, distance, walk)),
                         transfer, frame, previous)

    def set_angles(name, axis, samples):
        bone = bones[name]
        bone.rotation_mode = "XYZ"
        for frame, angle in samples:
            bone.rotation_euler[axis] = radians(angle)
            bone.keyframe_insert("rotation_euler", index=axis, frame=frame, group=name)

    def rocket_keys():
        for index, (name, _, _, _) in enumerate(racks):
            frame = weapons["launch_frames"][index]
            heading = (34, -34, 180)[index]
            set_angles(f"{name}_Yaw", 2, [(1, heading), (frame - 22, heading),
                                            (frame, heading + (17, -16, 24)[index]),
                                            (frame + 13, heading + (17, -16, 24)[index]), (end, heading)])
            set_angles(f"{name}_Pitch", 0, [(1, 43), (frame - 18, 43),
                                              (frame, weapons["launch_pitch_deg"]),
                                              (frame + 12, weapons["launch_pitch_deg"]), (end, 48)])

    def laser_keys():
        fire_start, fire_end = weapons["laser_frames"]
        set_angles("Laser_Yaw", 2, [(1, -7), (fire_start - 28, -7), (fire_start, -22),
                                      (fire_end, -10), (end, 6)])
        set_angles("Laser_Pitch", 0, [(1, 4), (fire_start, 0), (fire_end, 1), (end, 5)])

    add_armature_action(rig, "01 | Alternating tripod gait", end, walk_keys)
    if racks:
        add_armature_action(rig, "02 | Three rocket mounts", end, rocket_keys)
    if weapons["laser"]:
        add_armature_action(rig, "03 | Direct laser aim", end, laser_keys)


def linear_animation(obj, name):
    animation = obj.animation_data
    animation.action.name = name
    interpolate_action(animation.action, animation.action_slot)


def rocket_effects(scene, rig, target, mats, racks, weapons):
    shape = MeshBuilder()
    shape.radial((0, 0, 0), [(0.0, 0.072), (0.34, 0.083), (0.55, 0.093), (0.78, 0.014)],
                 8, (0, 1, 0), "metal", smooth=False)
    shape.radial((0, 0, 0), [(0.11, 0.089), (0.24, 0.089)], 8, (0, 1, 0), "red", smooth=False)
    shape.radial((0, 0, 0), [(-1.22, 0.012), (-0.49, 0.081), (-0.08, 0.11), (0.07, 0.059)],
                 7, (0, 1, 0), "warm", smooth=False)
    shape.radial((0, 0, 0), [(-0.61, 0.019), (-0.08, 0.067), (0.06, 0.049)],
                 6, (0, 1, 0), "white", smooth=False)
    events = []
    for index, (_, _, _, tips) in enumerate(racks):
        fire = weapons["launch_frames"][index]
        scene.frame_set(fire)
        for bone, _ in tips:
            mount_matrix = rig.matrix_world @ rig.pose.bones[bone].matrix
            origin = mount_matrix.translation
            orientation = mount_matrix.to_quaternion()
            direction = orientation @ FORWARD
            obj = shape.link(f"Rocket | {bone}", target, mats)
            obj.rotation_mode = "QUATERNION"
            obj.rotation_quaternion = orientation
            for elapsed, distance, size in ((-1, 0, 0), (0, 0, 1), (4, 0.85, 1),
                                            (10, 3.0, 1), (18, 7.7, 1), (20, 9.1, 0)):
                obj.location = origin + direction * distance
                obj.scale = (size,) * 3
                obj.keyframe_insert("location", frame=fire + elapsed)
                obj.keyframe_insert("scale", frame=fire + elapsed)
            linear_animation(obj, f"Salvo {index + 1} | {bone}")
            events.append((fire, bone, obj))
    return events


def laser_effect(rig, target, mats, timing):
    beam = MeshBuilder()
    beam.radial((0, 0, 0), [(0, 0.092), (0.22, 0.141), (3.75, 0.049), (5.7, 0.012)],
                7, (0, 1, 0), "signal", smooth=False)
    beam.radial((0, 0, 0), [(0, 0.036), (0.18, 0.060), (4.45, 0.024), (5.65, 0.009)],
                6, (0, 1, 0), "white", smooth=False)
    obj = beam.link("FX | Direct laser", target, mats)
    mounted_object(obj, rig, "Laser_Emitter")
    first, last = timing
    for frame, scale in ((1, 0), (first - 1, 0), (first, 1), (last, 1), (last + 1, 0)):
        obj.scale = (scale,) * 3
        obj.keyframe_insert("scale", frame=frame)
    linear_animation(obj, "04 | Direct laser burst")
    return obj


def inspect_animation(scene, spec, rig, legs, events, beam):
    walk = spec["walk"]
    timing = travel_timing(walk)
    end = spec["animation"]["end"]
    max_drift = max_error = max_mount_error = 0
    support, groups = {}, {}
    states = {"3_support_3_swing": 0, "exchange_or_stopped": 0}
    launch_reports = []
    for frame in range(1, end + 1):
        scene.frame_set(frame)
        distance = drive_distance(frame, timing)
        planted, moving = [], []
        for leg in legs:
            actual = rig.pose.bones[leg.bones[-1]].head.copy()
            target = foot_goal(leg, distance, walk) + Vector((0, distance, 0))
            max_error = max(max_error, (actual - target).length)
            if target.z < 1e-7:
                planted.append(leg.tripod)
                if leg.name in support:
                    max_drift = max(max_drift, (actual - support[leg.name]).length)
                support[leg.name] = actual
            else:
                support.pop(leg.name, None)
                moving.append(leg.tripod)
        if moving:
            if len(planted) != 3 or len(moving) != 3 or len(set(planted)) != 1 or len(set(moving)) != 1:
                raise ValueError(f"Invalid alternating tripod at frame {frame}")
            groups[planted[0]] = groups.get(planted[0], 0) + 1
            states["3_support_3_swing"] += 1
        else:
            states["exchange_or_stopped"] += 1
        for fire, bone, obj in events:
            if frame == fire:
                anchor = rig.matrix_world @ rig.pose.bones[bone].matrix
                error = (anchor.translation - obj.matrix_world.translation).length
                max_mount_error = max(max_mount_error, error)
                elevation = (obj.matrix_world.to_quaternion() @ FORWARD).z
                if elevation < 0.7 or (anchor.to_quaternion() @ FORWARD).dot(
                    obj.matrix_world.to_quaternion() @ FORWARD) < .9999:
                    raise ValueError(f"Rocket {bone} is out of alignment or pointing too low")
                launch_reports.append({"frame": fire, "tube": bone, "upward_component": round(elevation, 6)})
        if beam is not None and spec["weapons"]["laser_frames"][0] <= frame <= spec["weapons"]["laser_frames"][1]:
            anchor = rig.matrix_world @ rig.pose.bones["Laser_Emitter"].matrix
            max_mount_error = max(max_mount_error, (anchor.translation - beam.matrix_world.translation).length)
            if (beam.matrix_world.to_quaternion() @ FORWARD).dot(anchor.to_quaternion() @ FORWARD) < .9999:
                raise ValueError("Laser beam deviates from its emitter axis")
    if max(max_error, max_drift, max_mount_error) > 0.0002 or len(groups) != 2:
        raise ValueError(f"IK or weapon validation failed: {max_error=}, {max_drift=}, {max_mount_error=}")
    return {
        "frames": [1, end], "fps": spec["animation"]["fps"], "gait_samples": states,
        "support_counts_by_tripod": groups, "max_foot_target_error": round(max_error, 8),
        "max_planted_foot_drift_per_frame": round(max_drift, 8),
        "max_weapon_emitter_error": round(max_mount_error, 8),
        "launch_events": launch_reports, "laser_frames": spec["weapons"].get("laser_frames"),
        "tripods": {key: [leg.name for leg in legs if leg.tripod == key] for key in ("A", "B")},
    }


def validate_spec(spec):
    body, walk, gun = spec["body"], spec["walk"], spec["weapons"]
    end = spec["animation"]["end"]
    if min(body.values()) <= 0 or min(walk["stride"], walk["lift"], walk["cycles"]) <= 0:
        raise ValueError("Positive body and gait dimensions are required")
    if walk["legs"] != 6 or not 1 <= walk["start"] < walk["stop"] <= end:
        raise ValueError("The tripod profile needs six legs and a valid gait interval")
    if not 1 <= gun["launchers"] <= 3 or not 1 <= gun["missiles_per_launcher"] <= 2:
        raise ValueError("This body has up to three mounts, each with up to two launch tubes")
    if not 45 < gun["launch_pitch_deg"] <= 85 or len(gun["launch_frames"]) < gun["launchers"]:
        raise ValueError("Provide a high launch elevation and one launch frame per mount")
    if any(not 24 <= frame <= end - 20 for frame in gun["launch_frames"]):
        raise ValueError("Rocket launch and flight must fit within the timeline")
    if gun["laser"]:
        first, last = gun["laser_frames"]
        if not 30 <= first < last < end:
            raise ValueError("Aiming and laser firing must fit within the timeline")


def build(spec, output):
    validate_spec(spec)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = f"{spec['faction']} | {spec['name']}"
    shell = collection("01 | Hexarch and rig", scene.collection)
    effects = collection("02 | Animated weapons", scene.collection)
    stage = collection("03 | Preview stage", scene.collection)
    render = spec["animation"]
    configure_preview(scene, render["fps"], render["end"])
    mats = finishes(spec["appearance"])
    legs = leg_setup(spec["body"])
    rest = {leg.name: solve_leg(leg, foot_goal(leg, 0, spec["walk"])) for leg in legs}
    racks, pivot = mounts(spec)
    laser_mesh = MeshBuilder()
    tip = laser_mount(laser_mesh, pivot) if spec["weapons"]["laser"] else None
    rig = bind_rig(shell, spec["name"], legs, rest, racks, pivot, tip)
    body, limbs, rocket_bank = MeshBuilder(), MeshBuilder(), MeshBuilder()
    body_shell(body, spec["body"])
    for name, yaw, tilt, tubes in racks:
        rocket_mount(rocket_bank, name, yaw, tilt, tubes)
    for leg in legs:
        leg_shell(limbs, leg, rest[leg.name])
    buckets = {
        "body": [body.link("Carapace | six sockets and roof platform", shell, mats, rig)],
        "legs": [limbs.link("Walking gear | six articulated legs", shell, mats, rig)],
        "launchers": [rocket_bank.link("Launchers | three twin racks", shell, mats, rig)],
    }
    if tip is not None:
        buckets["laser"] = [laser_mesh.link("Laser | dorsal direct-fire cannon", shell, mats, rig)]
    animate_rig(rig, legs, rest, racks, spec)
    events = rocket_effects(scene, rig, effects, mats, racks, spec["weapons"])
    beam = laser_effect(rig, effects, mats, spec["weapons"]["laser_frames"]) if tip is not None else None
    walk = spec["walk"]
    timing = travel_timing(walk)
    studio(scene, stage, mats, (
        ("Camera 01 | Hero", (11.8, 15, 12.8), (0.0, 0.25, 2.25), 13.5),
        ("Camera 02 | Gait", (13.6, 7.3, 9.2), (0.0, 0.15, 2.10), 14.0),
        ("Camera 03 | Top", (0, -4, 18), (0, 0.0, 1.7), 15.0),
        ("Camera 04 | Salvo", (15, 12, 14), (0, 0.2, 3.75), 17.0),
    ), radius=6.8, focus_y=timing["drive_distance"] / 2,
        follow=((frame, drive_distance(frame, timing)) for frame in range(1, render["end"] + 1)))
    for title, frame in (("READY", 1), ("TRIPOD WALK", walk["start"]), ("WALK STOPS", walk["stop"]),
                         ("END", render["end"])):
        scene.timeline_markers.new(title, frame=frame)
    for index, frame in enumerate(spec["weapons"]["launch_frames"][:len(racks)]):
        scene.timeline_markers.new(f"RACK {index + 1} | PAIRED LAUNCH", frame=frame)
    if beam is not None:
        scene.timeline_markers.new("DIRECT LASER", frame=spec["weapons"]["laser_frames"][0])
    report = inspect_geometry(scene, buckets, spec, rig)
    report.update({"profile": spec["profile"], "faction": spec["faction"], "tier": spec["tier"]})
    report.update(inspect_animation(scene, spec, rig, legs, events, beam))
    save_scene(scene, rig, output, report, 44)
    print(f"VALIDATED Hexarch: {report['model_triangles']} triangles; "
          f"{report['bones']} bones; {len(events)} air launches")
