"""Build the animated Bastion tank with Blender's bundled Python."""

import argparse
import json
from math import cos, pi, radians, sin, tau
from pathlib import Path
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "faf-unit-pipeline"))
from unit_core import (MeshBuilder, add_armature_action, collection, drive_distance,
                       inspect_geometry, interpolate_action, make_rigid_rig,
                       material, mounted_object, point_at, read_glb_meshes, save_scene)


def track_length(track):
    return 4 * track["straight_half_length"] + tau * track["radius"]


def track_pose(track, distance):
    """Return Y, Z and tangent angle on a continuous racetrack profile."""
    half = track["straight_half_length"]
    radius = track["radius"]
    height = track["height"]
    distance %= track_length(track)
    if distance < 2 * half:
        return half - distance, height - radius, pi
    distance -= 2 * half
    if distance < pi * radius:
        angle = distance / radius
        return -half - radius * sin(angle), height - radius * cos(angle), pi - angle
    distance -= pi * radius
    if distance < 2 * half:
        return -half + distance, height + radius, 0.0
    angle = (distance - 2 * half) / radius
    return half + radius * sin(angle), height + radius * cos(angle), -angle


def hull(mesh, track):
    mesh.armor([
        (0.29, 1.10, -2.00, 2.02, 0.25), (0.64, 1.28, -2.24, 2.36, 0.32),
        (1.02, 1.17, -2.13, 1.91, 0.30),
    ], "lower", "Hull")
    mesh.armor([
        (0.77, 1.16, -2.08, 2.30, 0.35), (0.94, 1.11, -2.10, 2.25, 0.32),
        (1.16, 0.98, -1.93, 1.66, 0.37),
    ], "base", "Hull")
    mesh.armor([
        (1.10, 0.87, -1.99, -1.13, 0.16), (1.21, 0.78, -1.88, -1.09, 0.15),
    ], "plate", "Hull")
    mesh.armor([
        (0.96, 0.62, 1.25, 2.23, 0.14), (1.225, 0.53, 1.21, 1.67, 0.13),
    ], "plate", "Hull")
    for side in (-1, 1):
        x = side * track["lateral_center"]
        mesh.armor([
            (0.96, 0.32, -2.08, 2.07, 0.19), (1.04, 0.35, -2.18, 2.13, 0.24),
            (1.16, 0.28, -1.97, 1.94, 0.18),
        ], "base", "Hull", x=x)
        mesh.armor([
            (0.83, 0.12, -1.79, 1.60, 0.09), (1.02, 0.11, -1.96, 1.93, 0.08),
        ], "plate", "Hull", x=x + side * 0.19)
        for y in (-1.18, 0.0, 1.16):
            mesh.box((x + side * 0.29, y, 0.97), (0.045, 0.075, 0.16), "lower", "Hull")
        mesh.box((x + side * 0.276, 0.82, 1.043), (0.052, 0.65, 0.07), "accent", "Hull")
        mesh.box((x, 0.23, 1.165), (0.099, 1.64, 0.030), "lower", "Hull")
        for y in (1.33, 1.48):
            mesh.box((x, y, 1.167), (0.28, 0.063, 0.037), "accent", "Hull")
        mesh.box((side * 0.78, 2.214, 0.915), (0.40, 0.164, 0.13), "lower", "Hull")
        mesh.box((side * 0.78, 2.301, 0.924), (0.26, 0.030, 0.060), "blue", "Hull")
        mesh.box((side * 0.66, -1.51, 1.216), (0.29, 0.62, 0.037), "lower", "Hull")
        for index in range(4):
            mesh.box((side * 0.66, -1.74 + index * 0.149, 1.242), (0.28, 0.044, 0.025), "steel", "Hull")
        mesh.box((side * 0.82, -2.191, 0.73), (0.205, 0.036, 0.09), "red", "Hull")
        mesh.box((side * 0.36, 2.282, 0.595), (0.17, 0.125, 0.14), "steel", "Hull")
    mesh.box((0, -2.206, 0.70), (0.83, 0.075, 0.16), "steel", "Hull")


def turntable(mesh, gun):
    x, y, z = gun["yaw_pivot"]
    mesh.radial((x, y, z), [(-0.12, 0.67), (-0.06, 0.705), (0.035, 0.65)],
                16, (0, 0, 1), "lower", "Turret_Yaw")


def turret_shell(mesh):
    mesh.armor([
        (1.27, 0.64, -1.34, 0.45, 0.22), (1.53, 0.95, -1.40, 0.63, 0.31),
        (1.87, 0.77, -1.26, 0.31, 0.27), (2.02, 0.64, -1.10, 0.19, 0.22),
    ], "base", "Turret_Yaw")
    mesh.armor([
        (1.87, 0.56, -1.20, 0.16, 0.22), (2.055, 0.54, -1.05, 0.10, 0.20),
    ], "plate", "Turret_Yaw")
    mesh.armor([
        (2.024, 0.22, -0.87, -0.31, 0.105), (2.102, 0.20, -0.83, -0.34, 0.10),
    ], "lower", "Turret_Yaw", x=-0.269)
    mesh.box((-0.27, -0.593, 2.103), (0.28, 0.035, 0.037), "steel", "Turret_Yaw")
    for side in (-1, 1):
        mesh.armor([
            (1.48, 0.15, -1.09, 0.34, 0.13), (1.61, 0.17, -1.21, 0.39, 0.13),
            (1.79, 0.105, -1.08, 0.18, 0.09),
        ], "plate", "Turret_Yaw", x=side * 0.766)
        mesh.box((side * 0.913, -0.37, 1.603), (0.04, 0.58, 0.084), "accent", "Turret_Yaw")
        mesh.box((side * 0.561, -1.278, 1.675), (0.19, 0.081, 0.095), "accent", "Turret_Yaw")
    mesh.armor([
        (2.005, 0.14, -0.76, -0.14, 0.09), (2.165, 0.16, -0.70, -0.18, 0.07),
    ], "lower", "Turret_Yaw", x=0.34)
    mesh.box((0.34, -0.158, 2.103), (0.188, 0.056, 0.068), "blue", "Turret_Yaw")


def gatling(mesh, gun):
    x, y, z = gun["pitch_pivot"]
    radius = gun["barrel_ring_radius"]
    muzzle = gun["muzzle_y"]
    axis = (0, 1, 0)
    mesh.radial((x, y, z), [(-0.25, 0.27), (-0.10, 0.42), (0.20, 0.42), (0.32, 0.32)],
                10, axis, "lower", "Gun_Pitch", smooth=False)
    mesh.radial((x, y, z), [(0.28, 0.30), (0.36, 0.333), (0.49, 0.333)],
                12, axis, "plate", "Gun_Pitch", smooth=False)
    mesh.radial((x, y, z), [(0.47, 0.280), (0.62, 0.279), (0.73, 0.157)],
                10, axis, "steel", "Barrel_Rotor")
    # The front support is an open ring, leaving the visible bore ends free.
    mesh.radial((x, muzzle - 0.29, z), [
        (-0.07, 0.285), (0.065, 0.285), (0.065, 0.244), (-0.07, 0.244),
    ], 12, axis, "steel", "Barrel_Rotor", closed=True, smooth=False)
    mesh.radial((x, muzzle - 0.36, z), [(0, 0.093), (0.29, 0.093)],
                8, axis, "lower", "Barrel_Rotor")
    for index in range(gun["barrels"]):
        angle = tau * index / gun["barrels"]
        center = (x + radius * sin(angle), muzzle, z + radius * cos(angle))
        mesh.radial(center, [(-1.49, 0.051), (-0.12, 0.051), (-0.12, 0.026), (-1.49, 0.026)],
                    6, axis, "steel", "Barrel_Rotor", closed=True)
        mesh.radial(center, [(-0.17, 0.064), (0.0, 0.064), (0.0, 0.029), (-0.17, 0.029)],
                    6, axis, "edge", "Barrel_Rotor", closed=True, smooth=False)


def running_gear(track):
    tracks = MeshBuilder()
    rollers = MeshBuilder()
    poses = {}
    wheel_positions = {}
    links = track["links_per_side"]
    pitch = track_length(track) / links
    for label, sign in (("L", -1), ("R", 1)):
        x = sign * track["lateral_center"]
        for index in range(links):
            name = f"Track_{label}_{index + 1:02}"
            distance = index * pitch
            y, z, angle = track_pose(track, distance)
            poses[name] = (Vector((x, y, z)), angle, distance)
            w, d = track["width"] / 2, pitch * 0.455
            c = min(0.067, d * 0.36)
            outline = [
                (-w + c, -d), (w - c, -d), (w, -d + c), (w, d - c),
                (w - c, d), (-w + c, d), (-w, d - c), (-w, -d + c),
            ]
            rings = [
                [(x + a, y + b * cos(angle) - level * sin(angle),
                  z + b * sin(angle) + level * cos(angle)) for a, b in outline]
                for level in (-0.055, 0.071)
            ]
            tracks.loft(rings, "rubber", name, caps=("lower", "tread" if index % 2 else "edge"))
        for index, (along, radius) in enumerate((
            (-1.0, track["radius"] - 0.06), (-0.5, 0.315), (0.0, 0.315),
            (0.5, 0.315), (1.0, track["radius"] - 0.06),
        )):
            name = f"Roller_{label}_{index + 1:02}"
            center = (x, along * track["straight_half_length"], track["height"])
            wheel_positions[name] = (center, radius)
            axis = (sign, 0, 0)
            rollers.radial(center, [(-0.166, radius), (0.218, radius)],
                           10, axis, "rubber", name)
            rollers.radial(center, [(0.217, radius * 0.74), (0.255, radius * 0.74)],
                           8, axis, "steel", name, smooth=False,
                           caps=("steel", "accent" if index in (0, 4) else "edge"))
    return tracks, rollers, poses, wheel_positions


def make_rig(target, gun, poses, wheels):
    x, y, z = gun["pitch_pivot"]
    anchors = [
        ("Hull", None, (0.0, 0.0, 0.0), 0.65),
        ("Turret_Yaw", "Hull", gun["yaw_pivot"], 0.38),
        ("Gun_Pitch", "Turret_Yaw", gun["pitch_pivot"], 0.33),
        ("Barrel_Rotor", "Gun_Pitch", (x, y + 0.51, z), 0.54),
        ("Firing_Station", "Gun_Pitch", (x, gun["muzzle_y"], z + gun["barrel_ring_radius"]), 0.18),
    ]
    anchors.extend((name, "Hull", position, 0.17) for name, (position, _, _) in poses.items())
    anchors.extend((name, "Hull", position, 0.14) for name, (position, _) in wheels.items())

    rig = make_rigid_rig(target, "Bastion", anchors, non_deform={"Firing_Station"})
    controls = rig.data.collections.new("Hull, aiming and firing")
    suspension = rig.data.collections.new("Tracks and rollers")
    for bone in rig.data.bones:
        group = suspension if bone.name in poses or bone.name in wheels else controls
        group.assign(bone)
    return rig


def shot_frames(timing):
    return [timing["first_shot"] + timing["frames_per_shot"] * i for i in range(timing["shots"])]


def validate_spec(spec):
    timing = spec["animation"]
    track = spec["track"]
    gun = spec["gun"]
    if track["links_per_side"] < 8 or min(track["radius"], track["width"], track["straight_half_length"]) <= 0:
        raise ValueError("Track profile requires positive dimensions and at least eight links per side")
    if gun["barrels"] < 3 or gun["barrel_ring_radius"] <= 0 or gun["muzzle_y"] - gun["pitch_pivot"][1] < 1.53:
        raise ValueError("Gun parameters do not fit the barrel and receiver geometry")
    if not 1 <= timing["drive_start"] < timing["drive_stop"] <= timing["end"] or timing["drive_distance"] < 0:
        raise ValueError("Drive interval must fit the timeline and travel forward")
    if min(timing["fps"], timing["shots"], timing["spin_ramp"]) < 1 or timing["frames_per_shot"] < 2:
        raise ValueError("Firing requires a positive time base and at least two frames per event")
    first, last = shot_frames(timing)[0], shot_frames(timing)[-1]
    if first - timing["spin_ramp"] < 1 or last + timing["spin_ramp"] > timing["end"]:
        raise ValueError("Spin-up, burst and spin-down must all fit the timeline")


def rotor_angle(frame, timing, barrels):
    first = timing["first_shot"]
    last = first + (timing["shots"] - 1) * timing["frames_per_shot"]
    speed = tau / (barrels * timing["frames_per_shot"])
    ramp = timing["spin_ramp"]
    if frame < first:
        t = max(0, (frame - (first - ramp)) / ramp)
        return speed * ramp * (t ** 2 - 1) / 2
    if frame > last:
        t = min(1, (frame - last) / ramp)
        return speed * ((last - first) + ramp * (t - t ** 2 / 2))
    return speed * (frame - first)


def animate_rig(rig, spec, poses, wheels):
    timing = spec["animation"]
    end = timing["end"]
    bones = rig.pose.bones

    def movement():
        for name in poses:
            bones[name].rotation_mode = "QUATERNION"
        for name in wheels:
            bones[name].rotation_mode = "XYZ"
        previous = {}
        for frame in range(1, end + 1):
            distance = drive_distance(frame, timing)
            bones["Hull"].location.y = distance
            bones["Hull"].keyframe_insert("location", index=1, frame=frame, group="Hull")
            for name, (rest, angle, initial) in poses.items():
                bone = bones[name]
                y, z, track_angle = track_pose(spec["track"], initial + distance)
                bone.location = (0, y - rest.y, z - rest.z)
                rotation = Quaternion((1.0, 0.0, 0.0), track_angle - angle)
                if name in previous and rotation.dot(previous[name]) < 0:
                    rotation.negate()
                previous[name] = rotation
                bone.rotation_quaternion = rotation
                bone.keyframe_insert("location", index=1, frame=frame, group=name)
                bone.keyframe_insert("location", index=2, frame=frame, group=name)
                bone.keyframe_insert("rotation_quaternion", frame=frame, group=name)
            for name, (_, radius) in wheels.items():
                bones[name].rotation_euler.x = -distance / radius
                bones[name].keyframe_insert("rotation_euler", index=0, frame=frame, group=name)

    def aim():
        for name, axis, points in (
            ("Turret_Yaw", 2, ((0, 0), (.19, 0), (.34, -23), (.58, -11), (.79, 22), (1, 0))),
            ("Gun_Pitch", 0, ((0, 0), (.21, 0), (.37, 8), (.59, 4), (.80, 11), (1, 3))),
        ):
            bone = bones[name]
            bone.rotation_mode = "XYZ"
            for phase, value in points:
                bone.rotation_euler[axis] = radians(value)
                bone.keyframe_insert("rotation_euler", index=axis, frame=1 + round(phase * (end - 1)), group=name)

    def spin():
        rotor = bones["Barrel_Rotor"]
        rotor.rotation_mode = "XYZ"
        for frame in range(1, end + 1):
            rotor.rotation_euler.y = rotor_angle(frame, timing, spec["gun"]["barrels"])
            rotor.keyframe_insert("rotation_euler", index=1, frame=frame, group=rotor.name)

    add_armature_action(rig, "01 | Drive and track loops", end, movement)
    add_armature_action(rig, "02 | Turret aim", end, aim)
    add_armature_action(rig, "03 | Gatling spin", end, spin)


def make_flash(target, materials, rig, timing):
    flash_mesh = MeshBuilder()
    flash_mesh.radial((0, 0, 0), [(0.0, 0.025), (0.12, 0.147), (0.28, 0.091), (0.76, 0.008)],
                      6, (0, 1, 0), "flash_outer", smooth=False)
    flash_mesh.radial((0, 0, 0), [(0.015, 0.016), (0.105, 0.080), (0.25, 0.062), (0.55, 0.006)],
                      5, (0, 1, 0), "flash_core", smooth=False)
    for index in range(4):
        angle = tau * index / 4 + 0.32
        direction = Vector((cos(angle) * 0.67, 1, sin(angle) * 0.67)).normalized()
        flash_mesh.radial((0, 0.085, 0), [(0.02, 0.018), (0.13, 0.035), (0.38, 0.002)],
                          4, direction, "flash_core", smooth=False)
    flash = flash_mesh.link("Flash | indexed muzzle", target, materials)
    mounted_object(flash, rig, "Firing_Station")
    lamp_data = bpy.data.lights.new("Flash bounce", "POINT")
    lamp_data.color = (1, 0.36, 0.095)
    lamp_data.shadow_soft_size = 0.135
    lamp = bpy.data.objects.new("Flash bounce", lamp_data)
    target.objects.link(lamp)
    mounted_object(lamp, rig, "Firing_Station")
    lamp.location.y += 0.19

    def pulse(frame, strength):
        flash.scale = (strength,) * 3
        flash.keyframe_insert("scale", frame=frame)
        lamp_data.energy = 88 * strength
        lamp_data.keyframe_insert("energy", frame=frame)

    pulse(1, 0)
    for frame in shot_frames(timing):
        pulse(frame - 0.26, 0)
        pulse(frame, 1)
        pulse(frame + 0.76, 0)
    pulse(timing["end"], 0)
    for data, name in ((flash, "04 | Indexed flash"), (lamp_data, "05 | Flash bounce")):
        animation = data.animation_data
        animation.action.name = name
        interpolate_action(animation.action, animation.action_slot)
    return flash


def import_turret(path, target, materials, rig, budget):
    """Mount an accepted shell GLB to the authored turntable and pitch envelope."""
    source = read_glb_meshes(path)
    coords = [point for points, _ in source for point in points]
    lower = Vector(tuple(min(vertex[axis] for vertex in coords) for axis in range(3)))
    upper = Vector(tuple(max(vertex[axis] for vertex in coords) for axis in range(3)))
    extent = upper - lower
    if min(extent) < 1e-5:
        raise ValueError("Turret shell must have a volume")
    minimum = Vector((-0.87, -1.31, 1.30))
    maximum = Vector((0.87, 0.48, 2.02))
    size = maximum - minimum
    scale = Matrix.Diagonal((*(size[axis] / extent[axis] for axis in range(3)), 1))
    transform = Matrix.Translation(minimum) @ scale @ Matrix.Translation(-lower)
    mesh = MeshBuilder()
    for points, faces in source:
        mesh.imported_part(points, faces, "base", "Turret_Yaw", transform)
    triangles = sum(len(face) - 2 for face in mesh.faces)
    if triangles > budget:
        raise ValueError(f"Turret shell has {triangles} triangles, budget for it is {budget}")
    return mesh.link("Turret | imported shell", target, materials, rig)


def preview_stage(scene, target, materials, timing):
    floor = MeshBuilder()
    floor.box((0, 0, -0.068), (180, 180, 0.07), "floor")
    floor.link("Stage floor", target, materials)
    grid = MeshBuilder()
    for line in range(-13, 14):
        x = 2 * line
        grid.box((x, 0, -0.03), (0.015, 52, 0.004), "grid")
        grid.box((0, x, -0.03), (52, 0.015, 0.004), "grid")
    grid.link("Stage scale grid", target, materials)
    world = bpy.data.worlds.new("Studio world")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.20, 0.28, 0.43, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.35
    scene.world = world
    for name, location, color, energy, size in (
        ("Key | soft box", (-4.5, 5.3, 8.0), (1, 0.87, 0.71), 1850, 6.5),
        ("Fill | cool", (6.0, 3.5, 5.4), (0.63, 0.82, 1), 1420, 6.0),
        ("Rim | strip", (-3.3, -4.3, 6.1), (0.68, 0.84, 1), 2250, 5.0),
        ("Roof | bounce", (1.1, 6.5, 8.0), (1, 0.83, 0.59), 1100, 7.0),
    ):
        data = bpy.data.lights.new(name, "AREA")
        data.energy, data.color, data.size = energy, color, size
        obj = bpy.data.objects.new(name, data)
        target.objects.link(obj)
        obj.location = location
        point_at(obj, (0, 2.0, 0.7))

    dolly = bpy.data.objects.new("Camera follow", None)
    target.objects.link(dolly)
    for name, location, aim, width in (
        ("Camera 01 | Hero", (7.9, 10.6, 7.4), (0.05, 0.17, 0.91), 7.55),
        ("Camera 02 | Side and tracks", (10.0, 4.0, 4.8), (0.0, 0.28, 0.94), 7.0),
        ("Camera 03 | Gameplay angle", (0.0, -6.4, 12.5), (0, 0.42, 0.75), 10.6),
    ):
        data = bpy.data.cameras.new(name)
        data.type = "ORTHO"
        data.ortho_scale = width
        obj = bpy.data.objects.new(name, data)
        target.objects.link(obj)
        obj.parent = dolly
        obj.location = location
        point_at(obj, aim)
    scene.camera = bpy.data.objects["Camera 01 | Hero"]
    for frame in range(1, timing["end"] + 1):
        dolly.location.y = drive_distance(frame, timing)
        dolly.keyframe_insert("location", index=1, frame=frame)
    animation = dolly.animation_data
    animation.action.name = "Preview camera | follow"
    interpolate_action(animation.action, animation.action_slot)


def inspect_model(scene, buckets, spec, rig, flash):
    report = inspect_geometry(scene, buckets, spec, rig)
    report["track_links_per_side"] = spec["track"]["links_per_side"]
    report["shot_samples"] = []
    gun = spec["gun"]
    timing = spec["animation"]
    rotor_data = rig.data.bones["Barrel_Rotor"]
    rotor_inverse = rotor_data.matrix_local.inverted()
    x, _, z = gun["pitch_pivot"]
    count = gun["barrels"]
    radius = gun["barrel_ring_radius"]
    centers = [
        rotor_inverse @ Vector((x + radius * sin(tau * i / count), gun["muzzle_y"],
                                z + radius * cos(tau * i / count)))
        for i in range(count)
    ]
    shots = {frame: index for index, frame in enumerate(shot_frames(timing))}
    motion_samples = {}
    for frame in range(1, timing["end"] + 1):
        scene.frame_set(frame)
        world = rig.matrix_world
        station = world @ rig.pose.bones["Firing_Station"].head
        flash_position = flash.matrix_world.translation
        if (station - flash_position).length > 1e-4:
            raise ValueError(f"Flash left its mount at frame {frame}")
        active = flash.scale.x > 0.95
        if active != (frame in shots):
            raise ValueError(f"Unexpected flash state at frame {frame}")
        root = rig.pose.bones["Hull"]
        shoe = rig.pose.bones["Track_L_01"]
        distance = drive_distance(frame, timing)
        y, z = track_pose(spec["track"], distance)[:2]
        expected = Vector((-spec["track"]["lateral_center"], distance + y, z))
        if abs(root.head.y - distance) > 1e-4 or (shoe.head - expected).length > 1e-4:
            raise ValueError(f"Track phase does not match root travel at frame {frame}")
        if frame in (1, timing["drive_start"], (timing["drive_start"] + timing["drive_stop"]) // 2,
                     timing["drive_stop"], timing["end"]):
            motion_samples[frame] = round(root.head.y, 6)
        if active:
            rotor = world @ rig.pose.bones["Barrel_Rotor"].matrix
            errors = [(rotor @ tip - station).length for tip in centers]
            index = (-shots[frame]) % count
            if errors[index] > 1e-4 or sum(error <= 1e-4 for error in errors) != 1:
                raise ValueError(f"Barrel {index + 1} is out of phase at frame {frame}: {errors}")
            report["shot_samples"].append({
                "frame": frame, "barrel": index + 1, "station_error": round(errors[index], 8),
            })
    report["drive_samples_y"] = motion_samples
    report["fps"] = timing["fps"]
    report["frames_per_shot"] = timing["frames_per_shot"]
    report["frames"] = [1, timing["end"]]
    return report


def build(spec, output, turret_glb):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = spec["name"]
    root = scene.collection
    target = collection("01 | Tank and rig", root)
    effects = collection("02 | Muzzle effect", root)
    stage = collection("03 | Preview stage", root)
    gun = spec["gun"]
    timing = spec["animation"]
    materials = {
        "base": material("01 | Deep blue armour", (0.235, 0.32, 0.35), 0.58, 0.36),
        "plate": material("02 | Light slate plates", (0.40, 0.50, 0.52), 0.48, 0.39),
        "lower": material("03 | Graphite mechanisms", (0.106, 0.142, 0.166), 0.5, 0.42),
        "steel": material("04 | Gunmetal", (0.29, 0.34, 0.365), 0.77, 0.32),
        "edge": material("05 | Machined steel", (0.43, 0.46, 0.47), 0.72, 0.27),
        "rubber": material("06 | Track body", (0.12, 0.153, 0.17), 0.26, 0.55),
        "tread": material("07 | Track contact pad", (0.30, 0.325, 0.34), 0.56, 0.49),
        "accent": material("08 | Burnt orange trim", (0.90, 0.37, 0.13), 0.38, 0.38),
        "blue": material("09 | Optics", (0.40, 0.83, 0.99), 0.30, 0.29, 2.6),
        "red": material("10 | Rear lights", (0.91, 0.20, 0.12), 0.17, 0.42, 1.7),
        "flash_outer": material("11 | Amber flash", (1, 0.43, 0.10), 0, 0.39, 4.0),
        "flash_core": material("12 | White flash core", (1, 0.91, 0.54), 0, 0.39, 8.0),
        "floor": material("13 | Studio floor", (0.15, 0.208, 0.26), 0.17, 0.63),
        "grid": material("14 | Studio grid", (0.19, 0.25, 0.30), 0, 0.62),
    }
    tracks, wheels, poses, wheel_positions = running_gear(spec["track"])
    rig = make_rig(target, gun, poses, wheel_positions)
    chassis, ring, cannon = MeshBuilder(), MeshBuilder(), MeshBuilder()
    hull(chassis, spec["track"])
    turntable(ring, gun)
    gatling(cannon, gun)
    buckets = {
        name: [builder.link(label, target, materials, rig)] for name, label, builder in (
            ("chassis", "Hull | sloped armor", chassis), ("turret", "Turret | turntable", ring),
            ("gatling", "Gatling | mount and barrel cluster", cannon),
            ("tracks", "Tracks | rigid links", tracks), ("rollers", "Suspension | rollers", wheels),
        )
    }
    if turret_glb:
        used = sum(len(face) - 2 for face in ring.faces)
        buckets["turret"].append(import_turret(turret_glb, target, materials, rig, spec["budget"]["turret"] - used))
    else:
        shell = MeshBuilder()
        turret_shell(shell)
        buckets["turret"].append(shell.link("Turret | armor shell", target, materials, rig))
    animate_rig(rig, spec, poses, wheel_positions)
    flash = make_flash(effects, materials, rig, timing)
    preview_stage(scene, stage, materials, timing)

    scene.frame_start, scene.frame_end = 1, timing["end"]
    scene["frames_per_shot"] = timing["frames_per_shot"]
    scene.render.fps = timing["fps"]
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1440
    scene.render.resolution_y = 960
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "AgX"
    for label, frame in (
        ("READY", 1), ("DRIVE", timing["drive_start"]),
        ("SPIN UP", timing["first_shot"] - timing["spin_ramp"]),
        ("FIRST FLASH", timing["first_shot"]), ("LAST FLASH", shot_frames(timing)[-1]),
        ("STOPPED", timing["drive_stop"]), ("HOLD", timing["end"]),
    ):
        scene.timeline_markers.new(label, frame=frame)
    report = inspect_model(scene, buckets, spec, rig, flash)
    report["turret_source"] = turret_glb.name if turret_glb else "procedural"
    save_scene(scene, rig, output, report, timing["first_shot"] - 8)
    print("VALIDATED", report["model_triangles"], "triangles;", report["bones"], "bones;",
          len(report["shot_samples"]), "indexed flashes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--spec", type=Path, default=HERE / "tank.json")
    parser.add_argument("--output", type=Path, default=HERE / "Bastion_T3.blend")
    parser.add_argument("--turret-glb", type=Path, help="Accepted upright GLB shell, +Y forward after import")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    spec = json.loads(args.spec.read_text(encoding="utf-8"))
    validate_spec(spec)
    build(spec, args.output.resolve(), args.turret_glb.resolve() if args.turret_glb else None)


if __name__ == "__main__":
    main()
