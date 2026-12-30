# Reference 02 — Map Architecture, Lighting Presets & Procedural Animation

Best practices for constructing Roblox Studio 3D sets that film cleanly at 60fps across instant cuts, plus procedural R15 animation (`PoseAnimator`).

---

## 1. Map Design for 3D Filmmaking (Not Gameplay)

1. **Always disable Streaming:**
   ```lua
   game:GetService("Workspace").StreamingEnabled = false
   ```
   Instant camera teleports across zones (`Street -> Lab Floor 3 -> Courtyard -> Rooftop`) require all geometry loaded in memory so walls and textures never pop in mid-shot.
2. **Connected Multi-Zone Layout + Full 4-Wall Interior Shooting Rooms:**
   - Never leave missing back walls ("leaking sky") behind characters in interior shots — build **all 4 walls, floor, ceiling, windows, and doors** for every shootable room (classroom, lab, infirmary, corridor).
   - Keep camera corridors and under-desk shooting zones **unobstructed** (e.g., remove underside desk shelves on the specific hero desk used for low under-desk hiding shots so faces are 100% clear!).
   - Organize zones into cleanly named Folders (`Zone01_Exterior_Street`, `Zone02_Connected_Interiors`, `Zone03_Backyard_Alley`, `Zone04_Rooftop_Arena`) so cutscenes can toggle props or dim lights per zone.
3. **Consistent Stylized Props (Blocky/Voxel Trees):**
   - Avoid smooth green spheres on sticks — build varied **multi-tier blocky/voxel canopies** in 3–4 tropical green shades so foliage matches Roblox's architectural & anime-blocky aesthetic cleanly.
4. **Controllable Exterior & Night Lighting (`NightStreetLamps_Network`):**
   - Tag every streetlamp, courtyard flood, and rooftop light with attributes:
     - Light instance: `ExteriorLamp = true`, `BaseBrightness = <number>`
     - Bulb BasePart: `ExteriorBulb = true`
   - `LightingPresets.Apply("Pagi" | "Siang" | "Sore" | "Malam")` automatically switches exterior lamps OFF during day (`LampScale = 0`), half-warm at dusk (`0.55`), and full glow at night (`1.0`).

---

## 2. Cinematic Lighting Recipes

Full module: [`luau/LightingPresets.luau`](../../../../luau/LightingPresets.luau)

### Standard Time-of-Day Modes
- **Pagi (Morning):** `ClockTime = 7.15`, warm golden `ColorShift_Top`, subtle `SunRays`, clean crisp contrast (`Exposure = -0.20`), exterior lamps OFF.
- **Siang (Day Action):** `ClockTime = 14.5`, sharp shadows, neutral slight desaturated thriller tension (`Exposure = -0.28`), exterior lamps OFF.
- **Sore (Dusk Climax):** `ClockTime = 16.85`, amber-orange sunset haze (`AtmDensity = 0.32`), exterior lamps at `55%`.
- **Malam (Readable Moonlight Night):** `ClockTime = 21.6`, cool blue moonlight + warm golden streetlamps (`LampScale = 1.0`) so night exterior scenes stay 100% readable without pitch-black mud.

### Horror Corridor (Dark Moody Close-Up)
- Apply `"Malam"`, then scale all non-exterior indoor lights down to `0.12x` (`setIndoorLightsScale(0.12)`).
- Set `Lighting.Brightness = 0.25`, `ExposureCompensation = -0.82`.
- Add 1 dim flickering cool overhead `PointLight` (`Brightness = 0.55` <-> `0.14`) + 1 tight subtle colored rim light (`Range = 8`, `Brightness = 0.62`) near the villain's face/eye.

### Horror Chaos Finale (Pure Firelight + `Konslet` Short-Circuit Lamps — NO Orange Flood!)
**Critical Pitfall:** Placing multiple shadowless fire `PointLight`s with large `Range` (`60+`) and `Brightness` (`4+`) floods the entire building in flat bright orange soup!
**Proven Horror Recipe:**
1. Shut off **ALL** indoor AND exterior lamps (`Brightness = 0`, including `NightStreetLamps_Network`).
2. Set `ClockTime = 23.0`, `Brightness = 0.06`, `ExposureCompensation = -0.68`, `Ambient = RGB(8,8,14)`, `OutdoorAmbient = RGB(10,11,18)`.
3. Spawn localized roaring fires (`Fire` + wispy translucent dark `Smoke` with `Opacity = 0.28..0.34`, never `0.6+` opaque black blobs!) with **shadow-casting localized `PointLight`s**:
   - `Color = RGB(255, 96, 22)`, **`Range = 28..30`**, **`Brightness = 1.55 ± 0.55` flicker**, **`Shadows = true`**.
4. Add 4–5 **cold blue-white short-circuiting (`konslet`) corridor lamps** (`Color = RGB(190, 222, 255)`, `Range = 26`, stuttering erratically between `0`, `1.0`, and `2.6` brightness on overlapping irrational sine waves).

---

## 3. Procedural R15 Animation (`PoseAnimator`)

Full module: [`luau/PoseAnimator.luau`](../../../../luau/PoseAnimator.luau)

- Drives client-owned cutscene actors smoothly at 60fps via `RunService.PreSimulation` mutating `AnimationConstraint.Transform` (or `Motor6D.Transform`) with smooth CFrame lerping (`blend = clamp(dt * 12, 0, 1)`).
- Always destroy the rig's default `Animator`, disable `Animate` script, set `hum.PlatformStand = true`, anchor ONLY `HumanoidRootPart`, and set `CanCollide = false` on limbs so procedural poses never fight Roblox physics.
- Reset `entry.t = 0` on state change so choreographed beats (like `InspectHands` looking left -> right, or `DuelBlock` -> `DuelCounter`) always begin on beat 0.
- **Included 17 Reusable States:** `Idle`, `Walk`, `WalkChat`, `RunPanic`, `ShoulderCheck`, `StumbleSide`, `InspectHands`, `ScreamHorror`, `ZombieWalk`, `ZombieAttack`, `CrouchHide` (deep tucked `-2.28` Y with arms hugging knees so fists never block camera), `PeekCloset`, `Talk`, `PointUp`, `Shocked`, `CoolLean`, `DuelStance`, `DuelBlock`, `DuelCounter`.
