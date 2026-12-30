"""
Normalize raw Roblox Studio VFR `video_capture` MP4 batches into strict
CFR 30fps All-Keyframe (-g 1 -bf 0 -crf 12) clips with +0.18s safety tail for Remotion
<OffthreadVideo>, plus generate Start & Mid 5x2 visual QC contact sheets via PIL.

Why CFR All-Keyframe?
  Raw Roblox captures are Variable Frame Rate (VFR), which causes Remotion's
  Rust compositor to throw `No frame found at position X`. Strict CFR 30fps +
  All-Keyframe eliminates frame-seek crashes AND speeds up Remotion rendering 3x-5x!

Usage:
  python normalize_cfr_intra.py <shots.json> <raw_dir> <out_clips_dir> <qc_dir> [ffmpeg_exe]

Example shots.json:
  [
    {"id": "S01_Intro", "src": "Batch1.mp4", "start": 8.70, "dur": 9.40},
    {"id": "S02_Action", "src": "Batch1.mp4", "start": 18.10, "dur": 4.60}
  ]
"""
import sys
import json
import math
import shutil
import subprocess
from pathlib import Path
from PIL import Image, ImageDraw


def find_bin(name: str, explicit: str | None = None) -> str:
    if explicit and Path(explicit).exists():
        return explicit
    found = shutil.which(name)
    if found:
        return found
    for c in Path(".").rglob(f"{name}.exe"):
        return str(c)
    raise FileNotFoundError(f"{name} not found")


def make_grid(items, out_path: Path):
    if not items:
        return
    tw, th = 360, 200
    cols = min(5, len(items))
    rows = math.ceil(len(items) / cols)
    sheet = Image.new("RGB", (cols * tw, rows * th), (12, 14, 18))
    draw = ImageDraw.Draw(sheet)
    for i, (name, dur, img_p) in enumerate(items):
        im = Image.open(img_p).convert("RGB").resize((tw, th), Image.Resampling.LANCZOS)
        x, y = (i % cols) * tw, (i // cols) * th
        sheet.paste(im, (x, y))
        draw.rectangle([x, y, x + 230, y + 22], fill=(0, 0, 0))
        draw.text((x + 6, y + 4), f"{i+1}. {name} ({dur:.1f}s)", fill=(255, 230, 120))
    sheet.save(out_path, quality=90)


def main():
    if len(sys.argv) < 5:
        print("Usage: python normalize_cfr_intra.py <shots.json> <raw_dir> <out_clips_dir> <qc_dir> [ffmpeg_exe]")
        sys.exit(2)

    shots = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    raw_dir = Path(sys.argv[2])
    out_dir = Path(sys.argv[3]); out_dir.mkdir(parents=True, exist_ok=True)
    qc_dir  = Path(sys.argv[4]); qc_dir.mkdir(parents=True, exist_ok=True)
    ff = find_bin("ffmpeg", sys.argv[5] if len(sys.argv) > 5 else None)
    fp = str(Path(ff).with_name("ffprobe.exe")) if ff.endswith("ffmpeg.exe") else find_bin("ffprobe")

    start_imgs, mid_imgs = [], []
    for item in shots:
        name, src_file, ss, dur = item["id"], item["src"], float(item["start"]), float(item["dur"])
        src = str(raw_dir / src_file)
        dst = str(out_dir / f"{name}.mp4")
        cmd = [
            ff, "-y", "-v", "error",
            "-i", src,
            "-ss", f"{ss:.3f}",
            "-t", f"{dur + 0.18:.3f}",
            "-fps_mode", "cfr", "-r", "30",
            "-video_track_timescale", "30000",
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "12",
            "-g", "1", "-bf", "0",
            "-pix_fmt", "yuv420p", "-movflags", "+faststart", "-an",
            dst,
        ]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError(f"FFmpeg failed on {name}: {r.stderr}")

        pr = subprocess.run(
            [fp, "-v", "error", "-select_streams", "v:0",
             "-show_entries", "stream=width,height,r_frame_rate,avg_frame_rate,duration,nb_frames",
             "-of", "csv=p=0", dst],
            capture_output=True, text=True
        )
        print(f"CFR-INTRA OK {name:18s} => {pr.stdout.strip()} | {Path(dst).stat().st_size // 1024} KB")

        f_start = qc_dir / f"{name}_start.jpg"
        f_mid   = qc_dir / f"{name}_mid.jpg"
        subprocess.run([ff, "-y", "-v", "error", "-ss", "0.10", "-i", dst, "-frames:v", "1", "-q:v", "4", str(f_start)], check=True)
        subprocess.run([ff, "-y", "-v", "error", "-ss", f"{dur * 0.52:.2f}", "-i", dst, "-frames:v", "1", "-q:v", "4", str(f_mid)], check=True)
        start_imgs.append((name, dur, f_start))
        mid_imgs.append((name, dur, f_mid))

    make_grid(start_imgs, qc_dir / "QC_Shots_Start.jpg")
    make_grid(mid_imgs,   qc_dir / "QC_Shots_Mid.jpg")
    print(f"Saved visual QC sheets in {qc_dir}")


if __name__ == "__main__":
    main()
