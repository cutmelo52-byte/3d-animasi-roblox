"""
48 kHz Stereo Cinema Audio Mixer & Procedural SFX/BGM Engine (Pure Python + NumPy).
Combines Gemini 3.8 TTS WAV clips with smooth sidechain vocal ducking, studio reverb,
procedural cinema impacts (sub-bass BOOM, Hollywood BRAAM, risers, taiko drums, heartbeats,
glass shatter, fire crackle + electrical konslet sparks), and soft mastering limiter.

Requires: pip install numpy
Customize `VOICE_CUES` and BGM/SFX cues per project, then run:
  python mix_cinema_audio.py
"""
import wave
import math
import numpy as np
from pathlib import Path

SR = 48000
rng = np.random.default_rng(42)


def load_wav_48k_mono(path: Path) -> np.ndarray:
    with wave.open(str(path), "rb") as wf:
        ch, sr, nf = wf.getnchannels(), wf.getframerate(), wf.getnframes()
        raw = wf.readframes(nf)
    x = np.frombuffer(raw, dtype=np.int16).astype(np.float64) / 32768.0
    if ch > 1:
        x = x.reshape(-1, ch).mean(axis=1)
    if sr != SR:
        new_len = int(round(len(x) * SR / sr))
        x = np.interp(np.linspace(0.0, 1.0, new_len, endpoint=False), np.linspace(0.0, 1.0, len(x), endpoint=False), x)
    return x


def fft_filter(x: np.ndarray, lo_hz=None, hi_hz=None) -> np.ndarray:
    n = len(x)
    if n == 0:
        return x
    X = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    mask = np.ones_like(freqs)
    if lo_hz and lo_hz > 0:
        mask *= 1.0 / np.sqrt(1.0 + (lo_hz / np.maximum(freqs, 1e-3)) ** 4)
    if hi_hz and hi_hz > 0:
        mask *= 1.0 / np.sqrt(1.0 + (freqs / hi_hz) ** 4)
    return np.fft.irfft(X * mask, n=n)


def env_adsr(n, a=0.01, d=0.1, s=0.7, r=0.15):
    na, nd, nr = max(1, int(a * SR)), max(1, int(d * SR)), max(1, int(r * SR))
    e = np.ones(n, dtype=np.float64) * s
    if na < n:
        e[:na] = np.linspace(0, 1, na)
    if na + nd < n:
        e[na : na + nd] = np.linspace(1, s, nd)
    if nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def add_stereo(buf_l, buf_r, sig, start_sec, gain=1.0, pan=0.0):
    N = len(buf_l)
    i0 = int(round(start_sec * SR))
    if i0 >= N:
        return
    if i0 < 0:
        sig = sig[-i0:]
        i0 = 0
    end = min(N, i0 + len(sig))
    seg = sig[: end - i0] * gain
    gl = math.cos((pan + 1.0) * math.pi / 4.0) * math.sqrt(2.0)
    gr = math.sin((pan + 1.0) * math.pi / 4.0) * math.sqrt(2.0)
    buf_l[i0:end] += seg * gl
    buf_r[i0:end] += seg * gr


def make_boom(dur=2.4, f_start=120.0, f_end=32.0, crunch=0.55):
    n = int(dur * SR)
    t = np.arange(n) / SR
    freq = f_end + (f_start - f_end) * np.exp(-t * 8.5)
    sub = np.sin(2 * np.pi * np.cumsum(freq) / SR) * np.exp(-t * 1.55)
    punch = np.sin(2 * np.pi * (160 * np.exp(-t * 25)) * t) * np.exp(-t * 16.0)
    noise = fft_filter(rng.standard_normal(n), lo_hz=80, hi_hz=2600) * np.exp(-t * 4.2) * crunch
    return np.tanh((sub * 1.4 + punch * 0.9 + noise * 0.65) * 1.35) * env_adsr(n, a=0.004, d=0.05, s=1.0, r=0.4)


def make_braam(dur=2.4, base_f=55.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    sig = np.zeros(n)
    for det in (-0.4, 0.0, 0.35, 0.7):
        for k in range(1, 10):
            sig += (1.0 / k) * np.sin(2 * np.pi * ((base_f + det) * k) * t + k * 0.4)
    return np.tanh(fft_filter(sig, lo_hz=42, hi_hz=1150) * 1.15) * env_adsr(n, a=0.06, d=0.18, s=0.82, r=0.55) * 0.55


def make_riser(dur=3.2, f0=140.0, f1=1280.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    prog = (t / dur) ** 2.2
    ph = 2 * np.pi * np.cumsum(f0 * ((f1 / f0) ** prog)) / SR
    tone = 0.55 * np.sin(ph) + 0.30 * np.sin(2 * ph) + 0.15 * np.sin(1.5 * ph)
    whoosh = fft_filter(rng.standard_normal(n), lo_hz=200, hi_hz=4500) * (prog ** 1.5)
    return (tone * 0.55 + whoosh * 0.65) * (prog ** 1.2)


def make_taiko(dur=0.42, f0=120.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    ph = 2 * np.pi * np.cumsum(48.0 + (f0 - 48.0) * np.exp(-t * 26.0)) / SR
    body = np.sin(ph) * np.exp(-t * 8.0)
    slap = fft_filter(rng.standard_normal(n), lo_hz=250, hi_hz=2800) * np.exp(-t * 32.0) * 0.55
    return np.tanh((body + slap) * 1.25)


def make_heartbeat(dur=0.55):
    n = int(dur * SR)
    t = np.arange(n) / SR
    b1 = np.sin(2 * np.pi * 54 * t) * np.exp(-((t - 0.05) / 0.035) ** 2)
    b2 = 0.72 * np.sin(2 * np.pi * 46 * t) * np.exp(-((t - 0.21) / 0.042) ** 2)
    return fft_filter(b1 + b2, lo_hz=25, hi_hz=160)


def add_simple_reverb(l, r, mix=0.16):
    N = len(l)
    out_l, out_r = l.copy(), r.copy()
    for dt, g in [(0.029, 0.34), (0.047, 0.26), (0.071, 0.20), (0.103, 0.14), (0.149, 0.09)]:
        d = int(dt * SR)
        if d < N:
            out_l[d:] += r[:-d] * (g * mix)
            out_r[d:] += l[:-d] * (g * mix)
    return out_l, out_r


def master_and_save(total_sec: float, vox_l, vox_r, bgm_l, bgm_r, sfx_l, sfx_r, duck_env, out_paths: list[Path]):
    N = int(round(total_sec * SR))
    win = int(0.14 * SR)
    duck_env = np.convolve(duck_env, np.ones(win) / win, mode="same")

    bgm_l, bgm_r = add_simple_reverb(bgm_l, bgm_r, mix=0.22)
    sfx_l, sfx_r = add_simple_reverb(sfx_l, sfx_r, mix=0.15)
    vox_l, vox_r = add_simple_reverb(vox_l, vox_r, mix=0.07)

    mix_l = vox_l * 1.10 + bgm_l * duck_env * 0.85 + sfx_l * (0.45 + 0.55 * duck_env) * 0.88
    mix_r = vox_r * 1.10 + bgm_r * duck_env * 0.85 + sfx_r * (0.45 + 0.55 * duck_env) * 0.88

    fi, fo = int(0.08 * SR), int(0.85 * SR)
    mix_l[:fi] *= np.linspace(0, 1, fi); mix_r[:fi] *= np.linspace(0, 1, fi)
    mix_l[-fo:] *= np.linspace(1, 0, fo); mix_r[-fo:] *= np.linspace(1, 0, fo)

    rms = math.sqrt(0.5 * (float(np.mean(mix_l ** 2)) + float(np.mean(mix_r ** 2))) + 1e-12)
    g = min(0.165 / rms, 1.8)
    mix_l = np.tanh(mix_l * g * 1.05) * 0.891
    mix_r = np.tanh(mix_r * g * 1.05) * 0.891

    interleaved = np.empty(N * 2, dtype=np.int16)
    interleaved[0::2] = np.clip(mix_l * 32767.0, -32768, 32767).astype(np.int16)
    interleaved[1::2] = np.clip(mix_r * 32767.0, -32768, 32767).astype(np.int16)

    for p in out_paths:
        p.parent.mkdir(parents=True, exist_ok=True)
        with wave.open(str(p), "wb") as wf:
            wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(SR)
            wf.writeframes(interleaved.tobytes())
        print(f"Saved mastered WAV: {p} ({p.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    print("Import helpers from mix_cinema_audio.py in your episode/trailer mix script.")
