"""
Detect exact shot-cut timestamps inside multi-shot Roblox Studio `video_capture` MP4 batches
using lightweight 64x36 thumbnail extraction + PIL RGB L1 frame-diff.
Works even with Remotion's stripped bundled ffmpeg.exe (no rawvideo/fps filter needed).

Usage:
  python detect_cuts.py <raw_clips_dir> [ffmpeg_path]
"""
import sys
import shutil
import subprocess
import tempfile
from pathlib import Path
from PIL import Image


def find_ffmpeg(explicit: str | None = None) -> str:
    if explicit and Path(explicit).exists():
        return explicit
    on_path = shutil.which("ffmpeg")
    if on_path:
        return on_path
    for candidate in Path(".").rglob("ffmpeg.exe"):
        return str(candidate)
    raise FileNotFoundError("ffmpeg not found. Pass path as 2nd argument or install Remotion first.")


def detect_cuts(video_path: Path, ff: str, fps: int = 15, threshold: float = 24.0):
    with tempfile.TemporaryDirectory() as td:
        pat = str(Path(td) / "f_%05d.jpg")
        r = subprocess.run(
            [ff, "-v", "error", "-i", str(video_path), "-r", str(fps), "-s", "64x36", "-q:v", "6", pat],
            capture_output=True, text=True
        )
        if r.returncode != 0:
            raise RuntimeError(f"FFmpeg error on {video_path.name}: {r.stderr}")
        imgs = sorted(Path(td).glob("f_*.jpg"))
        prev = None
        cuts = []
        for idx, p in enumerate(imgs):
            cur = list(Image.open(p).convert("RGB").getdata())
            if prev is not None:
                d = sum(abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2]) for a, b in zip(prev, cur)) / (len(cur) * 3)
                if d > threshold:
                    t = round(idx / fps, 3)
                    if not cuts or t - cuts[-1][0] > 0.4:
                        cuts.append([t, round(d, 1)])
                    elif d > cuts[-1][1]:
                        cuts[-1] = [t, round(d, 1)]
            prev = cur
        return len(imgs) / fps, [(t, d) for t, d in cuts]


def main():
    raw_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("./raw_clips")
    ff = find_ffmpeg(sys.argv[2] if len(sys.argv) > 2 else None)
    for mp4 in sorted(raw_dir.glob("*.mp4")):
        dur, cuts = detect_cuts(mp4, ff)
        print(f"{mp4.name} ({dur:.2f}s) => cuts: {cuts}")


if __name__ == "__main__":
    main()
