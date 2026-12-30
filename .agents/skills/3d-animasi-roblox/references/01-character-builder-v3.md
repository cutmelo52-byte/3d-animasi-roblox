# Reference 01 — Anime-Styled Roblox Character Pipeline (`CharacterBuilder_v3` + `FaceController`)

Complete engineering specification for building crisp, expressive, anime-proportioned R15 Roblox characters without Blender, avoiding every common visual flaw.

---

## 1. Solving the Classic Roblox R15 Flaws

| Common Flaw | Root Cause | Exact Production Fix |
|---|---|---|
| **Floating gap between arms and torso** | Welding custom shells before `HumanoidDescription` scales and snaps `Motor6D`/`AnimationConstraint` rig attachments | Parent the model first, call `hum:BuildRigFromAttachments()`, pull `LeftShoulderRigAttachment` (`+0.05` X) and `RightShoulderRigAttachment` (`-0.05` X) inward, call `BuildRigFromAttachments()` again, `task.wait()`, **then** weld `RoundedLimbShells`. |
| **Boxy / stiff silhouette** | Raw square R15 blocks | Hide raw R15 parts (`Transparency = 1`, `CastShadow = false`) and weld rounded-bevel composite boxes (`addRoundedBox`: 3 tangent core blocks + 12 edge cylinders + 8 corner balls) onto every limb & torso part. |
| **Awkward female torso / spherical bumps** | Adding round spheres on the chest looks unnatural on stylized Roblox proportions | Use a **clean tapered slim-waist silhouette**: wider upper chest (`ut.Size.X + 0.06, ut.Size.Z + 0.10`), narrower lower waist (`ut.Size.X - 0.24, ut.Size.Z - 0.08`), tapered `LowerTorso` (`lt.Size.X - 0.22`) flaring into a pleated skirt + delicate outer eyelashes (`IsFemale = true` attribute). |
| **Original Roblox eyes/dents peeking through** | Standard Roblox Head mesh has slight curved face curvature and default `face` decal | Hide original `Head` (`Transparency = 1`) and hide its `face` Decal; weld a seamless `SmoothHeadAssembly` (`1.12 × 1.12 × 1.06`, corner radius `R = 0.20`) whose front block is named `SmoothFaceHost`. |
| **Floating face gap when viewed from the side** | Placing a `SurfaceGui` at `ZOffset = 0.10` or on a detached face plate | Mount `AnimeFaceGui` directly on `SmoothFaceHost` (`Face = Front`, `CanvasSize = 256×256`) with `ZOffset = 0.004`. Completely flush from every angle! |
| **Oversized or script-infected 3D hairs** | Unsanitized Creator Store accessories retain old `Attachment`, `Weld`, or scripts | Extract only the `Handle` mesh part into `ReplicatedStorage.HairAssets_3D`, strip attachments/welds/scripts, scale via `SpecialMesh.Scale` (or `MeshPart.Size`), and weld directly to `Head` with tailored `nudge` offsets. |
| **Characters turning black or losing outlines** | Roblox enforces a hard **31 active `Highlight` limit** per place | Keep `AnimeOutline` `Highlight` (`FillTransparency = 1`, `OutlineTransparency = 0.20`, `DepthMode = Occluded`) enabled ONLY on visible hero actors; set `hl.Enabled = false` on parked, off-camera, or large background crowds. |
| **Stacked duplicate characters in Play mode** | Client script cloning characters on top of server `Workspace.Cast_Characters` | Either animate `Cast_Characters` in-place during showcase mode OR park/hide `Cast_Characters` cleanly whenever a CutsceneDirector spawns client-local clones from `ReplicatedStorage.CharacterTemplates`. |

---

## 2. Recommended Proportions (`HumanoidDescription`)

| Archetype | `width` | `depth` | `height` | `headScale` | Notes |
|---|---|---|---|---|---|
| Teen Male Lead / Friend | `0.74` | `0.78` | `1.02` | `0.96` | Slim modern anime-Roblox proportions |
| Teen Female Lead | `0.73` | `0.76` | `1.01` | `0.96` | Set `isFemale = true`; strong presence next to male MC |
| Teen Female NPC | `0.70` | `0.74` | `0.99` | `0.96` | Varied skin tones + hairstyles (ponytail, hijab, long, bob) |
| Adult / Teacher / Villain | `0.78` | `0.80` | `1.06` | `0.95` | Slightly broader & taller authority silhouette |

---

## 3. Clean Damage, Infection & Power-Up Marks

- Prefer **clean, readable geometric details** over noisy textures:
  - **Bite / blood marks:** Dark crimson (`RGB(122, 24, 34)` / `RGB(142, 20, 26)`) small tilted collar/sleeve patches + torn sleeve exposing forearm bite mark. Avoid garish green skin veins unless specifically requested.
  - **Toggleable Power-Up / Awakened Mode:** Store transformation marks in a child folder (e.g., `AwakenedInfectionMarks`) and `AwakenedAuraLight` (`PointLight`, `Enabled = false` by default) so the exact same character rig works in normal episodes and climax episodes by toggling transparency/light + `FaceController.SetFace(char, "Awakened")`.

---

## 4. Anime Face & Live Lip-Sync (`FaceController`)

Located in `luau/FaceController.luau`:
- **Built-in Expressions:** `Normal`, `Ngomong`, `Kaget` (wide eyes + anime sweatdrop), `Takut` (clenched teeth + sweatdrop), `Smirk`, `HalfZombie` (one glowing red/gold eye + jagged grin), `Awakened` (glowing cyan eyes + calm determined brow), `Zombie` (sunken eyes + dark jagged mouth).
- **Live Client Lip-Sync:** Call `FaceController.SetTalking(actor, true)` when audio starts and `false` when it finishes. `RenderStepped` smoothly morphs `TalkMouth` between 4 organic mouth shapes using layered sine waves.
- **Auto-Blink:** Automatic natural blinking every 3–5.8 seconds on non-Zombie/non-Kaget faces.
- **Female Eyelashes:** Automatically added on `Normal`/`Ngomong`/`Smirk` when `character:GetAttribute("IsFemale") == true`.

---

## 5. Companion Production Blueprints

- Full builder module: [`luau/CharacterBuilder_v3.luau`](../../../../luau/CharacterBuilder_v3.luau)
- Full anime face & lip-sync driver: [`luau/FaceController.luau`](../../../../luau/FaceController.luau)
