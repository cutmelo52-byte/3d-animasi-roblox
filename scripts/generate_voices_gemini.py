"""
Generate Native Indonesian Voiceovers via Gemini 3.8 Flash TTS (Interactions API v1beta).
Requires: pip install google-genai (>= 2.25.0) and GEMINI_API_KEY environment variable.

Native Indonesian Prebuilt Voices (id-ID Extended Voice Library):
  - id-id-podcaster-1   : Young-adult Jakarta male, medium pitch, crisp & natural (MC / Narrator)
  - id-id-storyteller-1 : Young-adult Jakarta female, medium pitch, Jakarta Gaul (Female Lead)
  - id-id-assistant-1   : Adult Jakarta male, low pitch, casual -> sinister villain range
  - id-id-podcaster-2   : Adult female, medium pitch, warm & empathetic
  - id-id-podcaster-3   : Adult male, low pitch, calm & relaxed (Teacher / Elder)
  - id-id-tutor-1       : Mature 55yo Jakarta female, low warm tone

Rules for gemini-3.8-flash-tts:
  - Keep `text` STRICTLY verbatim (no style notes or [brackets] inside text!).
  - Use English angle-bracket vocal tags for pauses: <short pause>, <long pause>, <breath>, <gasp>.
  - Put acting/emotion instructions in `style` (sent via speech_metadata annotation).
"""
import os
import sys
import wave
import math
import base64
import struct
import json
from pathlib import Path
from google import genai

DEFAULT_CLIPS = [
    {
        "file": "01_mc_intro.wav",
        "voice": "id-id-podcaster-1",
        "style": "casual, relaxed Indonesian teenage storytelling, warm conversational pace",
        "text": "Pagi ini kelihatannya selalu biasa aja <short pause> sampai semuanya berubah dalam lima menit.",
    },
    {
        "file": "02_friend_urgent.wav",
        "voice": "id-id-storyteller-1",
        "style": "panicked, urgent, breathless shouting",
        "text": "Cepat lari! Pintunya dikunci, kita terjebak di dalam!",
    },
    {
        "file": "03_villain_taunt.wav",
        "voice": "id-id-assistant-1",
        "style": "calm, mocking, sinister, slow creepy smile, menacing low tone",
        "text": "Mau lari ke mana? <short pause> Permainannya baru mulai.",
    },
]


def wav_stats_and_chunks(path: Path):
    with wave.open(str(path), "rb") as wf:
        ch, sr, nf = wf.getnchannels(), wf.getframerate(), wf.getnframes()
        raw = wf.readframes(nf)
    samples = struct.unpack(f"<{len(raw) // 2}h", raw)
    peak = max((abs(s) for s in samples), default=0)
    rms = math.sqrt(sum(s * s for s in samples) / max(1, len(samples)))
    peak_db = 20 * math.log10(peak / 32768.0) if peak > 0 else -99.0
    rms_db = 20 * math.log10(rms / 32768.0) if rms > 0 else -99.0

    # Speech-chunk detection for precise subtitle & lip-sync placement
    win = int(sr * 0.05)
    segs, in_seg, st = [], False, 0.0
    for i in range(0, len(samples), win):
        chunk = samples[i : i + win]
        c_rms = math.sqrt(sum(x * x for x in chunk) / max(1, len(chunk)))
        t = i / sr
        if c_rms > 450 and not in_seg:
            in_seg, st = True, t
        elif c_rms <= 300 and in_seg:
            in_seg = False
            segs.append((round(st, 2), round(t, 2)))
    if in_seg:
        segs.append((round(st, 2), round(len(samples) / sr, 2)))
    return ch, sr, nf / float(sr), peak_db, rms_db, segs


def main():
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("./voices")
    clips_json = Path(sys.argv[2]) if len(sys.argv) > 2 else None
    clips = json.loads(clips_json.read_text(encoding="utf-8")) if clips_json else DEFAULT_CLIPS
    out_dir.mkdir(parents=True, exist_ok=True)

    api_key = os.environ.get("GEMINI_API_KEY")
    if not api_key:
        print("ERROR: Set GEMINI_API_KEY environment variable first.", file=sys.stderr)
        sys.exit(1)

    client = genai.Client(api_key=api_key, http_options={"api_version": "v1beta"})

    for item in clips:
        out_path = out_dir / item["file"]
        print(f"Generating {item['file']} (voice={item['voice']})...", flush=True)
        interaction = client.interactions.create(
            model="gemini-3.8-flash-tts",
            input=[{
                "type": "user_input",
                "content": [{
                    "type": "text",
                    "text": item["text"],
                    "annotations": [{
                        "type": "speech_metadata",
                        "style": item.get("style", "natural expressive delivery"),
                    }],
                }],
            }],
            response_format={"type": "audio"},
            generation_config={"speech_config": [{"voice": item["voice"]}]},
        )
        audio = getattr(interaction, "output_audio", None)
        if not audio or not getattr(audio, "data", None):
            raise RuntimeError(f"No audio returned for {item['file']}")
        out_path.write_bytes(base64.b64decode(audio.data))
        ch, sr, dur, pk, rms, segs = wav_stats_and_chunks(out_path)
        print(f"  OK: {out_path.name} | {dur:.3f}s | {sr}Hz {ch}ch | peak={pk:.1f}dB rms={rms:.1f}dB | speech={segs[:10]}")


if __name__ == "__main__":
    main()
