# 3D Animasi Roblox — Full Production Studio Skill & Toolkit

Workflow dan *toolkit* produksi **film pendek, trailer, dan serial animasi 3D menggunakan Roblox Studio + Gemini 3.8 Neural TTS + Remotion 4.0** (output ganda **YouTube Full HD 16:9** & **TikTok / IG Reels 9:16**) — tanpa perlu Blender.

Dilengkapi **Antigravity Skill** siap pakai di `.agents/skills/3d-animasi-roblox/SKILL.md` sehingga bisa langsung dipakai ulang untuk membuat animasi 3D di berbagai channel dan tema cerita baru.

---

## Apa Saja yang Tercakup?

1. **Karakter Anime-Roblox v3 (`luau/CharacterBuilder_v3.luau`)**
   - R15 ramping dengan sudut membulat (*rounded-bevel shells*) dan **0 celah bahu-badan** (`BuildRigFromAttachments` + penarikan sendi bahu `0.05` stud sebelum welding).
   - Siluet wanita pinggang ramping (*tapered waist* + rok lipit + bulu mata halus) tanpa benjolan bulat aneh.
   - Kepala mulus `SmoothHeadAssembly` tanpa cekungan mata asli Roblox + wajah menempel rata (`ZOffset = 0.004`, 0 celah dari samping).
   - Pemasangan rambut 3D Creator Store bersih (bebas skrip/weld rusak) + variasi kulit, seragam, tas, kacamata, bekas luka/darah, dan mode *Awakened*.
2. **Ekspresi Anime & Lip-Sync Otomatis (`luau/FaceController.luau`)**
   - 8 ekspresi siap pakai (`Normal`, `Ngomong`, `Kaget`, `Takut`, `Smirk`, `HalfZombie`, `Awakened`, `Zombie`), kedipan mata otomatis, dan gerak mulut bicara *real-time* (`SetTalking`).
3. **Animasi Prosedural 60 FPS (`luau/PoseAnimator.luau`)**
   - 17 pose & gerakan R15 berbasis `AnimationConstraint` (`Idle`, `Walk`, `WalkChat`, `RunPanic`, `ShoulderCheck`, `StumbleSide`, `InspectHands`, `ScreamHorror`, `ZombieWalk`, `ZombieAttack`, `CrouchHide`, `PeekCloset`, `Talk`, `Shocked`, `CoolLean`, `DuelStance`, `DuelBlock`, `DuelCounter`).
4. **Pencahayaan Sinematik & Map Siap Syuting (`luau/LightingPresets.luau` + `luau/CutsceneDirector_Template.luau`)**
   - Preset `Pagi`, `Siang`, `Sore`, `Malam` dengan lampu jalan/kampus otomatis, plus resep pencahayaan horor (api lokal berbayangan + lampu koridor berkedip konslet).
   - Template sutradara kamera multi-shot (auto-sembunyikan UI Roblox, *White Flash* transisi, *framing* aman untuk 16:9 sekaligus 9:16).
5. **Pipeline Suara, Rekam & Editing Remotion (`scripts/` + `remotion-template/`)**
   - `scripts/generate_voices_gemini.py` — Suara Bahasa Indonesia natural logat Jakarta via **Gemini 3.8 Flash TTS** (`id-id-podcaster-1`, `id-id-storyteller-1`, `id-id-assistant-1`, dll.).
   - `scripts/detect_cuts.py` — Deteksi titik potong adegan otomatis berbasis *frame-diff* PIL.
   - `scripts/normalize_cfr_intra.py` — Konversi wajib ke **CFR 30fps All-Keyframe (`CRF 12`)** agar Remotion anti-error *frame seek* + pembuat lembar QC visual 5×2 otomatis.
   - `scripts/mix_cinema_audio.py` — Mixing audio stereo `48 kHz` dengan *sidechain ducking* musik otomatis saat karakter berbicara + SFX sinematik.
   - `remotion-template/` — Starter Remotion 4.0 dual-rasio (`YouTube16x9` `1920×1080` & `TikTok9x16` `1080×1920`), subtitle putih ber-outline tanpa kotak nama, zona aman TikTok, *title card* animasi, dan perintah render kualitas penuh (`CRF 14`, PNG frames, `320 kbps AAC`).

---

## Struktur Repositori

```text
3d-animasi-roblox/
├── .agents/skills/3d-animasi-roblox/
│   ├── SKILL.md
│   └── references/
│       ├── 01-character-builder-v3.md
│       ├── 02-map-lighting-animation.md
│       └── 03-camera-capture-tts-remotion.md
├── luau/
│   ├── CharacterBuilder_v3.luau
│   ├── FaceController.luau
│   ├── PoseAnimator.luau
│   ├── LightingPresets.luau
│   └── CutsceneDirector_Template.luau
├── scripts/
│   ├── generate_voices_gemini.py
│   ├── detect_cuts.py
│   ├── normalize_cfr_intra.py
│   └── mix_cinema_audio.py
└── remotion-template/
    ├── package.json
    ├── tsconfig.json
    ├── remotion.config.ts
    └── src/
```

---

## Cara Pakai di Proyek / Channel Baru

1. **Aktifkan Skill di Antigravity:**
   - Cukup ketik permintaan dengan menyebut **`3d animasi roblox`** (skill ini terpasang otomatis di `~/.gemini/config/skills/3d-animasi-roblox/` dan di dalam repo `.agents/skills/3d-animasi-roblox/`).
2. **Siapkan Remotion di Proyek Baru:**
   ```powershell
   Copy-Item -Recurse remotion-template D:\Projects\channel-baru\remotion
   cd D:\Projects\channel-baru\remotion
   npm install
   npm run dev        # Cek hasil interaktif dulu di http://localhost:3030
   npm run typecheck  # Pastikan 0 error TypeScript
   ```
3. **Render Kualitas Penuh (Setelah Cek Preview):**
   ```powershell
   npm run render:youtube   # 1920x1080, CRF 14, PNG frames, 320k AAC
   npm run render:tiktok    # 1080x1920, CRF 14, PNG frames, 320k AAC
   ```
