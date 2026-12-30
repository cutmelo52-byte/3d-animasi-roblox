# Reference 03 — Camera Directing, Batch Capture, Gemini 3.8 TTS & Remotion Pipeline

Step-by-step technical reference for filming clean HD footage from Roblox Studio, generating native Indonesian voices, mixing cinema audio, and producing dual-format `16:9` + `9:16` masters in Remotion.

---

## 1. Camera Framing, LOS Audit & Clean Chrome

1. **Angles:** Favor **front**, **3/4-front leading dolly**, and **90° side-profile** (great for confrontations/duels). Avoid prolonged back-of-head angles.
2. **Dual-Aspect Center-Safe Framing:** Keep the primary speaking/acting hero within the central **45% horizontal zone** of the `16:9` frame. That guarantees the exact same HD clip converts cleanly to vertical `9:16` (`objectFit: 'cover'`) with only minor per-shot `objectPosition9x16` tweaks.
3. **Automated Line-of-Sight (LOS) Audit:** Before recording, run a quick `Workspace:Raycast(camPos, targetPos - camPos)` check at start, mid, and end of every shot to guarantee zero pillars, walls, trees, or desk lips block characters' faces.
4. **Hide All UI Chrome During Recording:**
   ```lua
   StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
   StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
   StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
   StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
   ```
   Also disable any custom `PlayerGui` `ScreenGui` bars (keeping only intentional transition overlays like `TrailerFlash_UI`).
5. **Cloud Place Draft Cache Rule:** Always `Destroy()` and recreate `LocalScript`/`ModuleScript` instances when updating code via MCP so Play mode executes fresh code.

---

## 2. Recording Clean HD Clips from Roblox Studio (`video_capture`)

1. **Windows Swapchain Rule:** Ask the user to keep the Roblox Studio 3D viewport visible (unminimized, wide `16:9`, e.g., `>= 1280×720`) while capturing. If Studio is minimized or covered, Windows pauses the D3D swapchain and `video_capture` outputs blank `#1a1b1f` frames.
2. **Batch Capture Strategy (Faster & Exact Transitions):**
   - Instead of paying 6–8s MCP round-trip overhead per shot, record **3–4 shots per batch (~15–20s total)** inside ONE `execute_luau` call between `video_capture(is_start=true)` and `video_capture(is_start=false)`.
   - Record connected transitions (like a Roblox `WhiteFlash` bridging Shot A -> Shot B) in the **same batch** so the flash cross-fades natively across the cut!
   - Always verify Clip 1 visually (`ffmpeg` mid-frame + `read_file`) BEFORE recording the remaining batches.
3. **Exact Frame-Accurate Splitting (`scripts/detect_cuts.py`):**
   - Remotion's bundled `ffmpeg.exe` (`node_modules/@remotion/compositor-win32-x64-msvc/ffmpeg.exe`) strips some filters (`rawvideo`, `fps` filter). Always use output options `-r 15 -s 64x36` to extract lightweight thumbnails into a temp dir and compute PIL RGB L1 frame-diffs to detect exact cut timestamps within `±66ms`.
4. **CRITICAL — Strict CFR 30fps All-Keyframe Conversion (`scripts/normalize_cfr_intra.py`):**
   Roblox `video_capture` records **Variable Frame Rate (VFR)**. Feeding raw or standard GOP VFR clips into Remotion `<OffthreadVideo>` causes `Compositor error: No frame found at position X`.
   Always normalize every shot from the raw batch master using:
   ```powershell
   ffmpeg -y -v error -i raw_batch.mp4 -ss <start> -t <dur + 0.18> `
     -fps_mode cfr -r 30 -video_track_timescale 30000 `
     -c:v libx264 -preset veryfast -crf 12 -g 1 -bf 0 `
     -pix_fmt yuv420p -movflags +faststart -an remotion/public/clips/S01.mp4
   ```
   - `+0.18s` safety tail prevents end-of-sequence frame-seek underrun.
   - `-g 1 -bf 0` makes every frame an intra-keyframe (`3×–5×` faster seeking, `0` decode stalls).
   - Generate 5×2 start & mid visual QC contact sheets with PIL and inspect EVERY shot via `read_file`.

---

## 3. Native Indonesian Neural Voiceover (Gemini 3.8 Flash TTS)

Script: [`scripts/generate_voices_gemini.py`](../../../../scripts/generate_voices_gemini.py)

- **Model:** **`gemini-3.8-flash-tts`** via Google GenAI SDK (`google-genai >= 2.25.0`, `http_options={"api_version": "v1beta"}`, `client.interactions.create(...)`). **Never use deprecated `gemini-2.5-*` models.**
- **Native Indonesian Voices (Extended Voice Library `id-ID`):**
  - `id-id-podcaster-1` — Young-adult Jakarta male, medium pitch, crisp & confident (ideal MC / narrator)
  - `id-id-storyteller-1` — Young-adult Jakarta female, medium pitch, Jakarta Gaul accent (ideal teen female hero)
  - `id-id-assistant-1` — Adult Jakarta male, low pitch, casual -> sinister villain range
  - `id-id-podcaster-2` — Adult female, warm empathetic tone
  - `id-id-podcaster-3` — Adult male, low calm tone (ideal teacher / narrator)
  - `id-id-tutor-1` — Mature 55yo Jakarta female, warm reassuring tone
- **Strict Prompting Rules:**
  - `text` is a **verbatim transcript** — NEVER include style labels or `[brackets]` in `text` (it will read them aloud!).
  - Use ONLY valid inline vocal tags in English angle brackets: `<short pause>`, `<long pause>`, `<breath>`, `<gasp>`, `<laugh>`, `<sigh>`.
  - Put emotional acting direction in `annotations: [{"type": "speech_metadata", "style": "..."}]`.
- Measure speech-chunk envelopes on generated WAVs to place subtitles and on-camera lip-sync accurately within `±0.1s`.

---

## 4. Cinema Audio Mixing (`scripts/mix_cinema_audio.py`)

- Mix at **`48 kHz` stereo 16-bit WAV** using Python + `numpy`:
  - Resample 24 kHz Gemini WAVs -> 48 kHz, high-pass at `85 Hz`, RMS-normalize voices cleanly (`target_rms ~0.175`), add subtle `7%` stereo room reverb so voices sit naturally inside the cinema mix.
  - Build dynamic **sidechain ducking envelope** (`140ms` smoothed moving average) that automatically ducks BGM to `~0.36x` whenever any character speaks, then swells back cleanly during action beats.
  - Synthesize/layer scene-matched BGM + SFX (e.g., morning epiano groove, glass shatter, horror risers, taiko pursuit drums, police siren, heartbeat, sub-bass BRAAM impacts, roaring fire crackle & electrical `konslet` sparks).
  - Finish with stereo reverb + gentle soft-clip mastering limiter (`peak ~ -1 to -3 dBFS`, `RMS ~ -16 to -14 dBFS`).

---

## 5. Dual-Aspect Remotion Project & Bulletproof Full-Quality Render

Template: [`remotion-template/`](../../../../remotion-template/)

1. Register **two compositions** sharing one component in `src/Root.tsx`:
   - `YouTube16x9` (`1920×1080`, `30fps`, `format: 'youtube16x9'`)
   - `TikTok9x16` (`1080×1920`, `30fps`, `format: 'tiktok9x16'`)
2. **Subtitles:** Crisp bold white text with thick 8-way black stroke/shadow, **ZERO opaque box and ZERO speaker-name pill**. Place at `bottom: 66px` on `16:9` and `bottom: 360px` (`padding: 0 90px`) on `9:16` so TikTok/Reels overlays never cover text.
3. **Preview Gate (Always Before Full Render):**
   ```powershell
   npm run typecheck
   npx remotion still YouTube16x9 ../qc/preview_16x9.png --frame=120
   npx remotion still TikTok9x16  ../qc/preview_9x16.png --frame=120
   npx remotion studio --port 3030 --no-open
   ```
   Visually verify the still PNGs via `read_file` and let the user review both ratios live at `http://localhost:3030`.
4. **Full-Quality Master Render (Only After User Approves):**
   Stop Remotion Studio to free RAM, then run with **`--concurrency=2`** and **512 MB OffthreadVideo cache** (prevents Windows RAM/cache thrashing that causes `No frame found at position` under `6x` concurrency):
   ```powershell
   npx remotion render YouTube16x9 "../output/Final_YouTube_16x9_FullHD.mp4" `
     --codec=h264 --crf=14 --image-format=png --pixel-format=yuv420p `
     --audio-codec=aac --audio-bitrate=320k `
     --concurrency=2 --offthreadvideo-cache-size-in-bytes=536870912 --overwrite

   npx remotion render TikTok9x16 "../output/Final_TikTok_9x16_FullHD.mp4" `
     --codec=h264 --crf=14 --image-format=png --pixel-format=yuv420p `
     --audio-codec=aac --audio-bitrate=320k `
     --concurrency=2 --offthreadvideo-cache-size-in-bytes=536870912 --overwrite
   ```
5. Verify both rendered MP4s with `ffprobe` (confirm exact `1920×1080` / `1080×1920`, `30/1 fps`, `48000 Hz` stereo AAC `~320 kbps`, and exact expected duration).
