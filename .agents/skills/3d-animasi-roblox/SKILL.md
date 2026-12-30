---
name: 3d-animasi-roblox
description: >-
  End-to-end production workflow for creating 3D animated short films, trailers, and episodic
  series using Roblox Studio (MCP) + Gemini 3.8 Neural TTS + Remotion (dual-aspect 16:9 YouTube
  Master and 9:16 TikTok/Reels/Shorts). Covers Story Bible & POV narration scripting, multi-zone
  3D map & cinematic lighting construction, slim rounded-bevel anime R15 character creation
  (CharacterBuilder_v3, SmoothHead, 3D hair, FaceController lip-sync, PoseAnimator), LOS-audited
  front/side camera directing, Roblox video_capture batch recording, strict CFR All-Keyframe
  clip normalization, 48kHz stereo audio mixing with sidechain ducking, live Remotion Studio
  preview, and full-quality CRF 14 PNG-frame MP4 rendering. Use whenever the user asks for
  "3d animasi roblox", "3d-animasi-roblox", wants to create a 3D animated video, short film,
  series, or trailer in Roblox Studio for any YouTube/TikTok/Instagram channel, or wants to build
  custom anime-styled Roblox characters, sets, cutscenes, and Remotion edits.
---

# 3D Animasi Roblox — End-to-End Studio Production Skill

Complete, battle-tested pipeline for producing polished **3D animated films, trailers, and episodic series** without Blender — combining **Roblox Studio (via MCP)** for 3D sets, anime-styled characters, procedural animation, and live HD capture with **Gemini 3.8 Neural TTS** and **Remotion 4.0** for dual-format finishing (**YouTube 16:9** + **TikTok/Reels 9:16**).

Reusable Luau modules, Python pipeline scripts, and the Remotion dual-aspect starter live in the companion template repository (`https://github.com/cutmelo52-byte/3d-animasi-roblox`, local mirror `D:\Projects\3d-animasi-roblox`).

## Reference Guides (Read On-Demand)

- **Characters, Faces & 3D Hair:** [01-character-builder-v3.md](./references/01-character-builder-v3.md) — Slim rounded-bevel R15 shells (zero arm-torso gap), slim-waist female silhouette, flush `SmoothHeadAssembly`, sanitized 3D hair mounting, `FaceController` anime expressions + live lip-sync + auto-blink, clean damage marks, and Roblox's 31-Highlight cap.
- **Maps, Lighting & Procedural Animation:** [02-map-lighting-animation.md](./references/02-map-lighting-animation.md) — Multi-zone connected sets (`StreamingEnabled = false`), 4-wall shoot rooms, blocky/voxel trees, working street/campus lamps (`LightingPresets` Pagi/Siang/Sore/Malam), horror firelight + `konslet` flickering lamps, and `PoseAnimator` 60fps procedural R15 engine.
- **Camera Directing, Capture, TTS & Remotion:** [03-camera-capture-tts-remotion.md](./references/03-camera-capture-tts-remotion.md) — Front/3/4/side cinematography, dual-aspect center-safe framing, LOS raycast audit, CoreGui hide, Windows swapchain rule, batch capture + PIL cut detection, **strict CFR All-Keyframe normalization**, Gemini 3.8 TTS Indonesian voices, 48kHz stereo mixing, and full-quality Remotion rendering.

---

## Locked Production Rules (Non-Negotiable Quality Gates)

Follow every rule below unless the user explicitly overrides it:

1. **Always Confirm Before Rendering Final MP4:** Build the Remotion project, verify `tsc --noEmit` (0 errors) + visual still QC frames (`npx remotion still`), and launch **Remotion Studio (`npx remotion studio --port 3030`)** so the user can review both `16:9` and `9:16` interactively before rendering heavy final MP4s.
2. **Roblox Cloud Place Script Draft Cache:** Whenever updating a `LocalScript` or `ModuleScript` in Roblox Studio via `execute_luau`, **always `Destroy()` and recreate the script instance** instead of only mutating `.Source` in place — otherwise Play mode can execute stale cached code.
3. **Disable Streaming for Instant Cutscene Cuts:** Always set `Workspace.StreamingEnabled = false` on animation sets so rapid camera jumps across distant zones never pop in or lose walls/faces.
4. **Zero Arm-Torso Gap & Clean Female Taper:** In `CharacterBuilder_v3`, always parent the R15 model and run `hum:BuildRigFromAttachments()` + pull `LeftShoulderRigAttachment`/`RightShoulderRigAttachment` `0.05` studs inward **BEFORE** welding `RoundedLimbShells`. For female characters, build a clean tapered slim-waist silhouette (wider upper chest + narrower lower torso flaring into pleated skirt) — never attach awkward spherical bust bumps.
5. **Respect Roblox's 31-Highlight Hardware Limit:** Never exceed 31 active `Highlight` instances in the workspace at once. Set `Highlight.Enabled = false` on parked, off-camera, or background crowd actors.
6. **Camera & Composition Discipline:**
   - Shoot **front, 3/4-front, or 90° side-profile**; avoid back-of-head shots unless narratively essential.
   - Keep heroes **center-safe** so the same `16:9` capture cleanly adapts to vertical `9:16` via per-shot `objectPosition9x16`.
   - Hide all Roblox CoreGui (`PlayerList`, `Chat`, `Backpack`, `Health`) and custom preview HUDs during recording (`hideUIForCapture = true`).
7. **Windows `video_capture` Swapchain Rule:** Roblox Studio's 3D viewport MUST remain visible, unminimized, and maximized to wide `16:9` during `video_capture` (otherwise Windows pauses the D3D swapchain and records blank `#1a1b1f` frames). Immediately inspect a mid-frame of Clip 1 before recording the remaining shots.
8. **Strict CFR All-Keyframe Normalization (Prevents Remotion Seek Crashes):** Never feed raw VFR Roblox captures directly into Remotion `<OffthreadVideo>`. Always re-encode clips with `-fps_mode cfr -r 30 -video_track_timescale 30000 -c:v libx264 -crf 12 -g 1 -bf 0 -pix_fmt yuv420p -an` plus a `+0.18s` safety tail.
9. **Current Gemini TTS Only:** Use **`gemini-3.8-flash-tts`** via Interactions API (`v1beta`) with native Indonesian voices (`id-id-podcaster-1`, `id-id-storyteller-1`, `id-id-assistant-1`, etc.). Put verbatim text ONLY in `text` (using `<short pause>` for pauses; never `[brackets]`) and acting direction in `speech_metadata.style`. Never use deprecated `gemini-2.5-*` models.
10. **Clean Subtitles & Safe Zones:** Bold white outlined subtitles **with NO speaker-name pill/box**. On `9:16` vertical TikTok/Reels, position subtitles at `bottom: 360px` with `90px` horizontal padding to stay safely clear of TikTok/Reels UI overlays.
11. **Stable Full-Quality Remotion Render:** Render final masters with `--codec=h264 --crf=14 --image-format=png --pixel-format=yuv420p --audio-codec=aac --audio-bitrate=320k --concurrency=2 --offthreadvideo-cache-size-in-bytes=536870912` (never high concurrency `6x+` on laptops with `<OffthreadVideo>`), then verify streams with `ffprobe`.

---

## 6-Phase End-to-End Workflow

### Phase 1 — Concept, Story Bible & Script
1. Lock the channel's theme, visual tone (comedy-thriller, horror, slice-of-life, fantasy, etc.), primary platform (`YouTube 16:9` master + `TikTok/Reels 9:16` promo cut), and cast list (3–5 core heroes + diverse NPCs/antagonists).
2. Write a compact Story Bible + shot-by-shot script using **MC POV Narration (~65%) + Key On-Camera Dialogue (~35%)** — easier to pace tightly and minimizes lip-sync workload while maximizing cinematic hook.
3. For a new series/channel, produce a **45–60s Official Trailer first** to lock character designs, lighting mood, voice casting, and audience hook before full multi-minute episodes.

### Phase 2 — Map, Interiors & Cinematic Lighting (Roblox Studio)
> Details & lighting recipes: [02-map-lighting-animation.md](./references/02-map-lighting-animation.md)
1. Set `Workspace.StreamingEnabled = false`.
2. Build connected multi-zone sets (exterior street/approach, main hero landmark, dedicated **full 4-wall interior shooting rooms** with cleared camera sightlines, and climax arena).
3. Use varied **blocky/voxel trees** (match Roblox stylization cleanly) and a controllable `NightStreetLamps_Network` tagged with `ExteriorLamp` / `ExteriorBulb` attributes.
4. Install `ReplicatedStorage.LightingPresets` (`luau/LightingPresets.luau`) supporting `Pagi`, `Siang`, `Sore`, `Malam`, plus localized shadow-casting firelight (`Range = 30, Brightness = 1.55, Shadows = true`) + erratic `konslet` flickering lamps for horror scenes.

### Phase 3 — Characters, Faces, 3D Hair & Animation Rig
> Details & full Luau blueprints: [01-character-builder-v3.md](./references/01-character-builder-v3.md)
1. Search & insert Creator Store 3D hair models (`search_asset` / `insert_asset`), sanitize scripts/welds, and store clean handles under `ReplicatedStorage.HairAssets_3D`.
2. Install `ReplicatedStorage.FaceController` (`luau/FaceController.luau`), `ReplicatedStorage.PoseAnimator` (`luau/PoseAnimator.luau`), and `ReplicatedStorage.CharacterBuilder_v3` (`luau/CharacterBuilder_v3.luau`).
3. Build every cast member via `CharacterBuilder_v3.BuildCharacter(spec, castFolder, spawnCF)`, verify visually with `screen_capture` from front & side angles (confirm zero arm-torso gap, flush head/face, snug 3D hair, distinct silhouettes & skin tones), and clone clean templates into `ReplicatedStorage.CharacterTemplates`.

### Phase 4 — Voice Generation & Timing Lock
> Details & script: [03-camera-capture-tts-remotion.md](./references/03-camera-capture-tts-remotion.md)
1. Generate all narration & dialogue WAVs via `scripts/generate_voices_gemini.py` (`gemini-3.8-flash-tts` + `id-ID` Extended Voice Library, or user-provided ElevenLabs audio).
2. Measure exact WAV durations & speech-chunk timestamps so every Roblox shot duration (`SHOT_DUR`) and on-camera `FaceController.SetTalking(actor, true/false)` window matches spoken audio down to ~0.1s.

### Phase 5 — Cutscene Direction, Batch Capture & CFR Normalization
> Details & scripts: [03-camera-capture-tts-remotion.md](./references/03-camera-capture-tts-remotion.md)
1. Build `StarterPlayerScripts.CutsceneDirector` (`luau/CutsceneDirector_Template.luau`) with `ReplicatedStorage.CutsceneTrigger` (`BindableEvent`), CoreGui auto-hide, smoothstep camera lerps, and per-shot `customDur`.
2. Audit all shot camera lines-of-sight (`Workspace:Raycast`) and visually inspect key shots in Play mode before recording.
3. Confirm Roblox Studio viewport is wide `16:9` (`>= 1280×720`) and visible on screen. Record shots in clean **3–4 shot batches (~15–20s each)** using `video_capture` + single `execute_luau` sequence with `os.clock()` deltas. Verify Clip 1 visually right away.
4. Run `scripts/detect_cuts.py` (PIL frame-diff) to find exact shot boundaries, then `scripts/normalize_cfr_intra.py` to output strict **CFR 30fps All-Keyframe (`CRF 12`, `+0.18s` tail)** clips into `remotion/public/clips/` plus 5×2 visual QC contact sheets (`QC_Shots_Start.jpg`, `QC_Shots_Mid.jpg`). Visually inspect EVERY tile via `read_file` and re-take any flawed shot.

### Phase 6 — Cinema Audio Mix, Dual-Aspect Remotion & Full-Quality Render
> Details & scripts: [03-camera-capture-tts-remotion.md](./references/03-camera-capture-tts-remotion.md)
1. Mix voices + scene-matched BGM + SFX + smooth sidechain vocal ducking into `remotion/public/Full_Mix.wav` (`48 kHz` stereo) via `scripts/mix_cinema_audio.py`.
2. Clone `remotion-template/` into `<project>/remotion/`, populate `src/data/timelineData.ts` (clip frame ranges, per-shot `objectPosition9x16`, synced subtitle cues), run `npm run typecheck`, and render 4 quick still PNG checks (`16:9` + `9:16` subtitles & title card) to verify visually via `read_file`.
3. Launch `npx remotion studio --port 3030 --no-open` as a background daemon so the user can preview both compositions live.
4. Only after user approval, stop Remotion Studio and render both full-quality MP4 masters (`--crf=14 --image-format=png --audio-bitrate=320k --concurrency=2 --offthreadvideo-cache-size-in-bytes=536870912`), then verify resolution, fps, bitrate, duration, and audio streams with `ffprobe`.
