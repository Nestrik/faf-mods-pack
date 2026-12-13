"""Render stills or a camera-cut preview from a saved Blender unit."""

import argparse
from pathlib import Path
import sys

import bpy


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--camera", help="Exact Blender camera object name")
    parser.add_argument("--frame", type=int)
    parser.add_argument("--cut", action="append", default=[], metavar="FRAME:CAMERA")
    parser.add_argument("--half-rate", action="store_true", help="Preview every other frame at half the source FPS")
    parser.add_argument("--size-percent", type=int)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
    scene = bpy.context.scene
    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    if args.camera:
        scene.camera = bpy.data.objects[args.camera]
    if args.frame is not None:
        scene.eevee.taa_render_samples = 64
        scene.render.resolution_percentage = args.size_percent or 100
        scene.frame_set(args.frame)
        scene.render.filepath = str(output)
        bpy.ops.render.render(write_still=True)
        return
    if output.suffix.lower() != ".mp4":
        parser.error("video output must be .mp4")
    for cut in args.cut:
        frame, name = cut.split(":", 1)
        scene.timeline_markers.new(f"Preview camera | {name}", frame=int(frame)).camera = bpy.data.objects[name]
    if args.half_rate:
        if scene.render.fps % 2:
            parser.error("half-rate preview requires an even FPS")
        scene.frame_step = 2
        scene.render.fps //= 2
    scene.eevee.taa_render_samples = 12
    percent = args.size_percent or 54
    scene.render.resolution_x = scene.render.resolution_x * percent // 200 * 2
    scene.render.resolution_y = scene.render.resolution_y * percent // 200 * 2
    scene.render.resolution_percentage = 100
    scene.render.image_settings.media_type = "VIDEO"
    scene.render.image_settings.file_format = "FFMPEG"
    scene.render.ffmpeg.format = "MPEG4"
    scene.render.ffmpeg.codec = "H264"
    scene.render.ffmpeg.constant_rate_factor = "HIGH"
    prefix = output.with_suffix("")
    scene.render.filepath = str(prefix) + "_"
    bpy.ops.render.render(animation=True)
    prefix.with_name(f"{prefix.name}_{scene.frame_start:04}-{scene.frame_end:04}.mp4").replace(output)


if __name__ == "__main__":
    main()
