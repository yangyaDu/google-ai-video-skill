#!/usr/bin/env python3
"""
Deterministic local ffmpeg multi-clip normalizer, concatenator, and loudness master.
Zero cloud credits / zero Colab CU cost.

Usage:
  python3 merge_clips.py -o final.mp4 --aspect 16:9 --fps 24 clip1.mp4 clip2.mp4 clip3.mp4
  python3 merge_clips.py -o final.mp4 --aspect 9:16 --bgm bgm.mp3 --bgm-volume 0.25 ./clips/*.mp4
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile


PRESETS = {
    "16:9": (1920, 1080),
    "9:16": (1080, 1920),
    "1:1": (1080, 1080),
    "4k": (3840, 2160),
}


def run(cmd: list[str]) -> None:
    print("+", " ".join(cmd), flush=True)
    subprocess.run(cmd, check=True)


def has_audio_stream(path: str) -> bool:
    result = subprocess.run(
        [
            "ffprobe",
            "-v",
            "error",
            "-select_streams",
            "a",
            "-show_entries",
            "stream=codec_type",
            "-of",
            "csv=p=0",
            path,
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    return bool(result.stdout.strip())


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Normalize, concatenate, and loudness-master video clips locally with ffmpeg."
    )
    parser.add_argument("inputs", nargs="+", help="Ordered input video files")
    parser.add_argument("-o", "--output", required=True, help="Output MP4 path")
    parser.add_argument(
        "--aspect",
        choices=list(PRESETS.keys()),
        default="16:9",
        help="Target resolution preset (default: 16:9 -> 1920x1080)",
    )
    parser.add_argument("--fps", type=int, default=24, help="Target FPS (default: 24)")
    parser.add_argument("--crf", type=int, default=18, help="H.264 CRF quality (default: 18)")
    parser.add_argument("--bgm", default=None, help="Optional background music audio file")
    parser.add_argument(
        "--bgm-volume",
        type=float,
        default=0.25,
        help="BGM mix volume relative to original audio (default: 0.25)",
    )
    parser.add_argument(
        "--no-loudnorm",
        action="store_true",
        help="Skip EBU R128 -14 LUFS loudness normalization",
    )
    args = parser.parse_args()

    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        print("ERROR: ffmpeg and ffprobe must be installed locally.", file=sys.stderr)
        return 1

    for path in args.inputs:
        if not os.path.isfile(path):
            print(f"ERROR: input file not found: {path}", file=sys.stderr)
            return 1

    width, height = PRESETS[args.aspect]
    vf = (
        f"scale={width}:{height}:force_original_aspect_ratio=decrease,"
        f"pad={width}:{height}:(ow-iw)/2:(oh-ih)/2,fps={args.fps}"
    )

    with tempfile.TemporaryDirectory(prefix="video_merge_") as tmpdir:
        norm_files: list[str] = []
        for idx, src in enumerate(args.inputs):
            dst = os.path.join(tmpdir, f"norm_{idx:03d}.mp4")
            cmd = ["ffmpeg", "-y", "-i", src]
            if not has_audio_stream(src):
                # Inject silent stereo track so concat stays clean across mixed silent/sound clips
                cmd += ["-f", "lavfi", "-i", "anullsrc=channel_layout=stereo:sample_rate=48000"]
                cmd += ["-map", "0:v:0", "-map", "1:a:0", "-shortest"]
            else:
                cmd += ["-map", "0:v:0", "-map", "0:a:0"]
            cmd += [
                "-vf",
                vf,
                "-c:v",
                "libx264",
                "-crf",
                str(args.crf),
                "-preset",
                "medium",
                "-pix_fmt",
                "yuv420p",
                "-c:a",
                "aac",
                "-b:a",
                "192k",
                "-ar",
                "48000",
                "-ac",
                "2",
                dst,
            ]
            run(cmd)
            norm_files.append(dst)

        concat_list = os.path.join(tmpdir, "files.txt")
        with open(concat_list, "w", encoding="utf-8") as f:
            for nf in norm_files:
                escaped = nf.replace("'", "'\\''")
                f.write(f"file '{escaped}'\n")

        merged = os.path.join(tmpdir, "merged.mp4")
        run(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", concat_list, "-c", "copy", merged])

        os.makedirs(os.path.dirname(os.path.abspath(args.output)), exist_ok=True)
        final_src = merged

        if args.bgm:
            if not os.path.isfile(args.bgm):
                print(f"ERROR: BGM file not found: {args.bgm}", file=sys.stderr)
                return 1
            mixed = os.path.join(tmpdir, "mixed.mp4")
            filter_complex = (
                f"[1:a]volume={args.bgm_volume}[bgm];"
                f"[0:a][bgm]amix=inputs=2:duration=first:dropout_transition=2[aout]"
            )
            run(
                [
                    "ffmpeg",
                    "-y",
                    "-i",
                    final_src,
                    "-stream_loop",
                    "-1",
                    "-i",
                    args.bgm,
                    "-filter_complex",
                    filter_complex,
                    "-map",
                    "0:v:0",
                    "-map",
                    "[aout]",
                    "-c:v",
                    "copy",
                    "-c:a",
                    "aac",
                    "-b:a",
                    "192k",
                    "-shortest",
                    mixed,
                ]
            )
            final_src = mixed

        if args.no_loudnorm:
            shutil.copy2(final_src, args.output)
        else:
            run(
                [
                    "ffmpeg",
                    "-y",
                    "-i",
                    final_src,
                    "-c:v",
                    "copy",
                    "-af",
                    "loudnorm=I=-14:TP=-1.5:LRA=11",
                    "-c:a",
                    "aac",
                    "-b:a",
                    "192k",
                    args.output,
                ]
            )

    print(f"Done! Output written to: {args.output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
