"""Render the saved Blender sample, or isolate its turret as an image reference."""

import argparse
from pathlib import Path
import sys

import bpy
from mathutils import Vector


def render_still(scene, path, frame, camera):
    scene.frame_set(frame)
    scene.camera = bpy.data.objects[camera]
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)


def reference(scene, path):
    for obj in scene.objects:
        if obj.type == "MESH":
            obj.hide_render = obj.name != "Turret | armor shell"
    scene.render.resolution_x = scene.render.resolution_y = 512
    scene.render.film_transparent = True
    scene.render.image_settings.color_mode = "RGBA"
    camera = bpy.data.objects["Camera 01 | Hero"]
    camera.location = (4.0, 5.0, 3.8)
    camera.rotation_euler = (Vector((0, -0.38, 1.63)) - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.ortho_scale = 3.2
    render_still(scene, path, 1, camera.name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("stills", "video", "reference"))
    parser.add_argument("--output-dir", type=Path, default=Path(__file__).resolve().parent)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
    directory = args.output_dir.resolve()
    directory.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    shot = scene.timeline_markers["FIRST FLASH"].frame
    if args.mode == "reference":
        scene.eevee.taa_render_samples = 32
        reference(scene, directory / "turret_reference.png")
    elif args.mode == "stills":
        scene.eevee.taa_render_samples = 64
        render_still(scene, directory / "Bastion_T3.png", shot - 8, "Camera 01 | Hero")
        interval = scene["frames_per_shot"]
        last = scene.timeline_markers["LAST FLASH"].frame
        render_still(scene, directory / "Bastion_T3_flash.png", min(shot + 4 * interval, last),
                     "Camera 02 | Side and tracks")
    else:
        scene.camera = bpy.data.objects["Camera 01 | Hero"]
        scene.eevee.taa_render_samples = 8
        scene.render.resolution_percentage = 50
        # Subsample only if every firing peak lands on the rendered frame parity.
        if scene["frames_per_shot"] % 2 == 0 and scene.render.fps % 2 == 0:
            scene.frame_start = 1 if shot % 2 else 2
            scene.frame_step = 2
            scene.render.fps //= 2
        scene.render.image_settings.media_type = "VIDEO"
        scene.render.image_settings.file_format = "FFMPEG"
        scene.render.ffmpeg.format = "MPEG4"
        scene.render.ffmpeg.codec = "H264"
        scene.render.ffmpeg.constant_rate_factor = "HIGH"
        scene.render.filepath = str(directory / "Bastion_T3_")
        bpy.ops.render.render(animation=True)
        start, end = scene.frame_start, scene.frame_end
        (directory / f"Bastion_T3_{start:04}-{end:04}.mp4").replace(directory / "Bastion_T3.mp4")


if __name__ == "__main__":
    main()
