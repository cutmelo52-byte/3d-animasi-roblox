-- =========================================================================
-- CharacterBuilder_v3 — Slim Rounded-Bevel Anime-Roblox R15 Builder
-- Features:
--   1. ZERO arm-torso gap (BuildRigFromAttachments + 0.05 inward shoulder pull BEFORE welding!)
--   2. Clean slim-waist tapered female silhouette (wider upper chest + slimmer waist; NO round bumps!)
--   3. Flush SmoothHeadAssembly (1.12x1.12x1.06, R=0.20, SmoothFaceHost ZOffset=0.004)
--   4. Sanitized 3D Creator Store hair mounting from ReplicatedStorage.HairAssets_3D
--   5. Modular uniforms/outfits (SMA, Vest, OpenJacket, Cardigan, LabCoat, PE, Casual)
--   6. Clean crimson bite/blood marks + toggleable Awakened aura + AnimeOutline Highlight
-- Place inside: ReplicatedStorage.CharacterBuilder_v3 (ModuleScript)
-- =========================================================================
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local FaceController = require(RS:WaitForChild("FaceController"))
local HairAssets = RS:FindFirstChild("HairAssets_3D")

local M = {}

local function weldTo(parent, part, localCF)
	part.CFrame = parent.CFrame * localCF
	local w = Instance.new("WeldConstraint")
	w.Part0 = parent
	w.Part1 = part
	w.Parent = part
end

local function makeP(folder, name, shape, size, color, mat, castShadow)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.Massless = true
	p.CastShadow = (castShadow ~= false)
	p.Parent = folder
	return p
end

local function addRoundedBox(folder, parentPart, localCF, size, radius, color, mat)
	local W, H, D = size.X, size.Y, size.Z
	local R = math.min(radius, W * 0.44, H * 0.44, D * 0.44)
	if R < 0.025 then
		local p = makeP(folder, "RB", Enum.PartType.Block, size, color, mat)
		weldTo(parentPart, p, localCF)
		return
	end
	local ix, iy, iz = math.max(0.01, W - 2 * R), math.max(0.01, H - 2 * R), math.max(0.01, D - 2 * R)
	local ox, oy, oz = ix / 2, iy / 2, iz / 2
	local dia = 2 * R

	weldTo(parentPart, makeP(folder, "CX", Enum.PartType.Block, Vector3.new(W, iy, iz), color, mat), localCF)
	weldTo(parentPart, makeP(folder, "CY", Enum.PartType.Block, Vector3.new(ix, H, iz), color, mat), localCF)
	weldTo(parentPart, makeP(folder, "CZ", Enum.PartType.Block, Vector3.new(ix, iy, D), color, mat), localCF)

	for _, sx in ipairs({-ox, ox}) do
		for _, sz in ipairs({-oz, oz}) do
			weldTo(parentPart, makeP(folder, "EV", Enum.PartType.Cylinder, Vector3.new(iy, dia, dia), color, mat),
				localCF * CFrame.new(sx, 0, sz) * CFrame.Angles(0, 0, math.rad(90)))
		end
	end
	for _, sy in ipairs({-oy, oy}) do
		for _, sz in ipairs({-oz, oz}) do
			weldTo(parentPart, makeP(folder, "EX", Enum.PartType.Cylinder, Vector3.new(ix, dia, dia), color, mat),
				localCF * CFrame.new(0, sy, sz))
		end
	end
	for _, sx in ipairs({-ox, ox}) do
		for _, sy in ipairs({-oy, oy}) do
			weldTo(parentPart, makeP(folder, "EZ", Enum.PartType.Cylinder, Vector3.new(iz, dia, dia), color, mat),
				localCF * CFrame.new(sx, sy, 0) * CFrame.Angles(0, math.rad(90), 0))
		end
	end
	for _, sx in ipairs({-ox, ox}) do
		for _, sy in ipairs({-oy, oy}) do
			for _, sz in ipairs({-oz, oz}) do
				weldTo(parentPart, makeP(folder, "SP", Enum.PartType.Ball, Vector3.new(dia, dia, dia), color, mat),
					localCF * CFrame.new(sx, sy, sz))
			end
		end
	end
end

local function buildSmoothHead(char, skinColor, headScaleMul)
	local head = char:FindFirstChild("Head")
	if not head then return end
	head.Transparency = 1
	head.CastShadow = false
	local dec = head:FindFirstChild("face")
	if dec and dec:IsA("Decal") then dec.Transparency = 1 end

	local folder = Instance.new("Folder")
	folder.Name = "SmoothHeadAssembly"
	folder.Parent = char

	local s = headScaleMul or 1.0
	local W, H, D, R = 1.12 * s, 1.12 * s, 1.06 * s, 0.20 * s
	local ix, iy, iz = W - 2 * R, H - 2 * R, D - 2 * R
	local ox, oy, oz = ix / 2, iy / 2, iz / 2
	local dia = 2 * R

	weldTo(head, makeP(folder, "HeadCX", Enum.PartType.Block, Vector3.new(W, iy, iz), skinColor), CFrame.new())
	weldTo(head, makeP(folder, "HeadCY", Enum.PartType.Block, Vector3.new(ix, H, iz), skinColor), CFrame.new())
	weldTo(head, makeP(folder, "SmoothFaceHost", Enum.PartType.Block, Vector3.new(ix, iy, D), skinColor), CFrame.new())

	for _, sx in ipairs({-ox, ox}) do
		for _, sz in ipairs({-oz, oz}) do
			weldTo(head, makeP(folder, "HEV", Enum.PartType.Cylinder, Vector3.new(iy, dia, dia), skinColor),
				CFrame.new(sx, 0, sz) * CFrame.Angles(0, 0, math.rad(90)))
		end
	end
	for _, sy in ipairs({-oy, oy}) do
		for _, sz in ipairs({-oz, oz}) do
			weldTo(head, makeP(folder, "HEX", Enum.PartType.Cylinder, Vector3.new(ix, dia, dia), skinColor),
				CFrame.new(0, sy, sz))
		end
	end
	for _, sx in ipairs({-ox, ox}) do
		for _, sy in ipairs({-oy, oy}) do
			weldTo(head, makeP(folder, "HEZ", Enum.PartType.Cylinder, Vector3.new(iz, dia, dia), skinColor),
				CFrame.new(sx, sy, 0) * CFrame.Angles(0, math.rad(90), 0))
		end
	end
	for _, sx in ipairs({-ox, ox}) do
		for _, sy in ipairs({-oy, oy}) do
			for _, sz in ipairs({-oz, oz}) do
				weldTo(head, makeP(folder, "HSP", Enum.PartType.Ball, Vector3.new(dia, dia, dia), skinColor),
					CFrame.new(sx, sy, sz))
			end
		end
	end
end

local function findHairPart(root)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Handle" or d.Name == "Hair" or d.Name == "NurbsPath") then
			return d
		end
	end
	return nil
end

local function mountHair3D(char, cfg)
	if not cfg or not cfg.asset then return end
	local hairLib = HairAssets or RS:FindFirstChild("HairAssets_3D")
	if not hairLib then warn("ReplicatedStorage.HairAssets_3D folder missing") return end
	local head = char:FindFirstChild("Head")
	if not head then return end

	local src = hairLib:FindFirstChild(cfg.asset)
	if not src then warn("Hair asset not found: " .. tostring(cfg.asset)) return end
	local srcPart = findHairPart(src)
	if not srcPart then warn("Handle not found in: " .. tostring(cfg.asset)) return end

	local folder = Instance.new("Folder")
	folder.Name = "Hair_3D_Mounted"
	folder.Parent = char

	local h = srcPart:Clone()
	local origAtt = h:FindFirstChildOfClass("Attachment")
	local attPos = origAtt and origAtt.Position or Vector3.new(0, 0, 0)

	for _, d in ipairs(h:GetChildren()) do
		if d:IsA("Attachment") or d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("BaseScript") then
			d:Destroy()
		end
	end
	h.Name = "Handle"
	h.CanCollide = false
	h.Massless = true
	h.CastShadow = true
	h.Anchored = false

	local sv = cfg.scale or Vector3.new(0.92, 0.92, 0.92)
	local sm = h:FindFirstChildOfClass("SpecialMesh")
	if sm then
		sm.Scale = Vector3.new(sm.Scale.X * sv.X, sm.Scale.Y * sv.Y, sm.Scale.Z * sv.Z)
		if cfg.tintColor then
			if cfg.stripTexture then sm.TextureId = "" end
			sm.VertexColor = Vector3.new(cfg.tintColor.R, cfg.tintColor.G, cfg.tintColor.B)
			h.Color = cfg.tintColor
		end
	else
		h.Size = Vector3.new(h.Size.X * sv.X, h.Size.Y * sv.Y, h.Size.Z * sv.Z)
		if cfg.tintColor then
			if cfg.stripTexture and h:IsA("MeshPart") then h.TextureID = "" end
			h.Color = cfg.tintColor
		end
	end

	local relPos = cfg.relPos or (
		Vector3.new(0, 0.56, 0)
		- Vector3.new(attPos.X * sv.X, attPos.Y * sv.Y, attPos.Z * sv.Z)
		+ (cfg.nudge or Vector3.new(0, 0, 0))
	)
	h.Parent = folder
	weldTo(head, h, CFrame.new(relPos) * (cfg.rot or CFrame.new()))
end

local function addShirtDetails(folder, ut, opts)
	local shirtCol = opts.shirtCol or Color3.fromRGB(240, 244, 250)
	local tieCol = opts.tieCol or Color3.fromRGB(34, 48, 92)
	local tieStripe = opts.tieStripe or Color3.fromRGB(224, 186, 64)
	local isFem = (opts.isFemale == true)
	local bustOut = isFem and 0.05 or 0.0
	local dZ = -ut.Size.Z * 0.5
	local hY = ut.Size.Y * 0.5

	weldTo(ut, makeP(folder, "CollarBack", nil, Vector3.new(ut.Size.X * 0.52, 0.16, 0.14), shirtCol),
		CFrame.new(0, hY - 0.04, ut.Size.Z * 0.30))
	weldTo(ut, makeP(folder, "CollarL", nil, Vector3.new(0.36, 0.15, 0.09), shirtCol),
		CFrame.new(-0.21, hY - 0.10, dZ + 0.02) * CFrame.Angles(0, 0, math.rad(-14)))
	weldTo(ut, makeP(folder, "CollarR", nil, Vector3.new(0.36, 0.15, 0.09), shirtCol),
		CFrame.new(0.21, hY - 0.10, dZ + 0.02) * CFrame.Angles(0, 0, math.rad(14)))

	if opts.hasTie ~= false then
		local rotZ = math.rad(opts.tieTilt or 0)
		local tieShift = opts.tieShiftX or 0
		weldTo(ut, makeP(folder, "TieKnot", nil, Vector3.new(0.17, 0.17, 0.09), tieCol),
			CFrame.new(tieShift, hY - 0.22, dZ - 0.03 - bustOut * 0.45))
		local bladeH = opts.tieShort and 0.62 or 0.88
		local bladeZ = dZ - 0.04 - bustOut
		weldTo(ut, makeP(folder, "TieBlade", nil, Vector3.new(0.17, bladeH, 0.07), tieCol),
			CFrame.new(tieShift, hY - 0.28 - bladeH * 0.5, bladeZ) * CFrame.Angles(0, 0, rotZ))
		if not opts.tieShort then
			weldTo(ut, makeP(folder, "TieStripe", nil, Vector3.new(0.18, 0.09, 0.08), tieStripe),
				CFrame.new(tieShift, hY - 0.28 - bladeH * 0.78, bladeZ - 0.005) * CFrame.Angles(0, 0, rotZ))
		end
	end

	if opts.showPocket ~= false then
		local px = ut.Size.X * 0.22
		local pZ = dZ - 0.025 - bustOut
		local pY = 0.20
		weldTo(ut, makeP(folder, "Pocket", nil, Vector3.new(0.26, 0.30, 0.05), Color3.fromRGB(224, 230, 240)),
			CFrame.new(px, pY, pZ))
		weldTo(ut, makeP(folder, "Badge", nil, Vector3.new(0.13, 0.16, 0.06), Color3.fromRGB(226, 186, 56)),
			CFrame.new(px, pY + 0.02, pZ - 0.015))
		weldTo(ut, makeP(folder, "NameTag", nil, Vector3.new(0.26, 0.09, 0.05), Color3.fromRGB(30, 34, 42)),
			CFrame.new(-px, pY + 0.08, pZ))
	end
end

local function addBackpack(char, ut, colMain, colAccent, colBottle, isFem)
	local bf = Instance.new("Folder")
	bf.Name = "Backpack_3D"
	bf.Parent = char
	local bZ = ut.Size.Z * 0.5
	local bustOut = isFem and 0.05 or 0.0
	addRoundedBox(bf, ut, CFrame.new(0, -0.05, bZ + 0.24), Vector3.new(ut.Size.X * 0.72, 1.24, 0.44), 0.11, colMain, Enum.Material.Fabric)
	addRoundedBox(bf, ut, CFrame.new(0, -0.34, bZ + 0.46), Vector3.new(ut.Size.X * 0.56, 0.54, 0.16), 0.06, colAccent, Enum.Material.Fabric)
	local sx = ut.Size.X * 0.34
	for _, side in ipairs({-1, 1}) do
		weldTo(ut, makeP(bf, "StrapFront", nil, Vector3.new(0.10, ut.Size.Y * 0.94, 0.06), Color3.fromRGB(28, 32, 42)),
			CFrame.new(side * sx, 0, -ut.Size.Z * 0.5 - 0.03 - bustOut))
		weldTo(ut, makeP(bf, "StrapTop", nil, Vector3.new(0.11, 0.07, ut.Size.Z + 0.12), Color3.fromRGB(28, 32, 42)),
			CFrame.new(side * sx, ut.Size.Y * 0.5 + 0.02, 0.02))
	end
	if colBottle then
		weldTo(ut, makeP(bf, "Bottle", Enum.PartType.Cylinder, Vector3.new(0.42, 0.18, 0.18), colBottle),
			CFrame.new(ut.Size.X * 0.40, -0.34, bZ + 0.24) * CFrame.Angles(0, 0, math.rad(90)))
	end
end

local function addPleatedSkirt(folder, lt, skirtCol, isLong, legLen)
	local h = isLong and (legLen or 2.48) or 1.14
	local w = lt.Size.X + 0.16
	local d = lt.Size.Z + 0.16
	local yOff = -lt.Size.Y * 0.35 - h * 0.5 + 0.10
	addRoundedBox(folder, lt, CFrame.new(0, yOff, 0), Vector3.new(w, h, d), 0.10, skirtCol)
	local pleatCol = Color3.new(math.max(0, skirtCol.R - 0.08), math.max(0, skirtCol.G - 0.08), math.max(0, skirtCol.B - 0.08))
	for _, px in ipairs({-w * 0.30, -w * 0.10, w * 0.10, w * 0.30}) do
		weldTo(lt, makeP(folder, "PleatF", nil, Vector3.new(0.05, h - 0.08, 0.04), pleatCol), CFrame.new(px, yOff, -d * 0.5 - 0.01))
		weldTo(lt, makeP(folder, "PleatB", nil, Vector3.new(0.05, h - 0.08, 0.04), pleatCol), CFrame.new(px, yOff, d * 0.5 + 0.01))
	end
end

local function addGlasses(folder, head, frameCol, cracked)
	local fZ = -0.555
	local yG = 0.005
	local base = CFrame.new(0, yG, fZ) * CFrame.Angles(0, 0, cracked and math.rad(-10) or 0)
	for _, sx in ipairs({-0.21, 0.21}) do
		local lens = makeP(folder, "Lens", nil, Vector3.new(0.28, 0.20, 0.02), Color3.fromRGB(228, 244, 255), Enum.Material.Glass, false)
		lens.Transparency = 0.86
		weldTo(head, lens, base * CFrame.new(sx, 0, 0))
		weldTo(head, makeP(folder, "RimT", nil, Vector3.new(0.32, 0.026, 0.035), frameCol), base * CFrame.new(sx, 0.10, -0.005))
		weldTo(head, makeP(folder, "RimB", nil, Vector3.new(0.32, 0.024, 0.035), frameCol), base * CFrame.new(sx, -0.10, -0.005))
		weldTo(head, makeP(folder, "RimL", nil, Vector3.new(0.024, 0.21, 0.035), frameCol), base * CFrame.new(sx - 0.145, 0, -0.005))
		weldTo(head, makeP(folder, "RimR", nil, Vector3.new(0.024, 0.21, 0.035), frameCol), base * CFrame.new(sx + 0.145, 0, -0.005))
	end
	weldTo(head, makeP(folder, "Bridge", nil, Vector3.new(0.14, 0.030, 0.035), frameCol), base * CFrame.new(0, 0.03, -0.005))
	for _, sx in ipairs({-0.55, 0.55}) do
		weldTo(head, makeP(folder, "Temple", nil, Vector3.new(0.032, 0.032, 0.72), frameCol), CFrame.new(sx, yG + 0.04, -0.18))
	end
end

function M.BuildCharacter(spec, targetParent, spawnCF)
	local desc = Instance.new("HumanoidDescription")
	desc.Head = 0; desc.Torso = 0; desc.LeftArm = 0; desc.RightArm = 0; desc.LeftLeg = 0; desc.RightLeg = 0
	desc.WidthScale = spec.width or 0.74
	desc.DepthScale = spec.depth or 0.78
	desc.HeightScale = spec.height or 1.02
	desc.HeadScale = spec.headScale or 0.96
	desc.ProportionScale = 0
	desc.BodyTypeScale = 0

	local skin = spec.skin or Color3.fromRGB(236, 198, 166)
	desc.HeadColor = skin; desc.TorsoColor = skin
	desc.LeftArmColor = skin; desc.RightArmColor = skin
	desc.LeftLegColor = skin; desc.RightLegColor = skin

	local char = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	char.Name = spec.name or "Character"
	if spec.isFemale then char:SetAttribute("IsFemale", true) end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end

	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Transparency = 1
			p.CastShadow = false
			p.CanCollide = (p.Name == "HumanoidRootPart")
			p.Anchored = (p.Name == "HumanoidRootPart")
		elseif p:IsA("Accessory") or p:IsA("Shirt") or p:IsA("Pants") or p:IsA("ShirtGraphic") then
			p:Destroy()
		end
	end

	-- CRITICAL: Parent & snap scaled R15 attachments + inward shoulder pull BEFORE welding shells!
	if spawnCF then char:PivotTo(spawnCF) end
	if targetParent then char.Parent = targetParent end
	if hum then hum:BuildRigFromAttachments() end
	local ut = char:FindFirstChild("UpperTorso")
	if ut then
		local lsa = ut:FindFirstChild("LeftShoulderRigAttachment")
		local rsa = ut:FindFirstChild("RightShoulderRigAttachment")
		if lsa then lsa.Position = lsa.Position + Vector3.new(0.05, 0, 0) end
		if rsa then rsa.Position = rsa.Position + Vector3.new(-0.05, 0, 0) end
		if hum then hum:BuildRigFromAttachments() end
	end
	task.wait()

	local shells = Instance.new("Folder"); shells.Name = "RoundedLimbShells"; shells.Parent = char
	local details = Instance.new("Folder"); details.Name = "Uniform_Details_3D"; details.Parent = char

	local isFem = (spec.isFemale == true)
	local shirtCol = spec.shirtCol or Color3.fromRGB(240, 244, 250)
	local sleeveCol = spec.sleeveCol or shirtCol
	local pantsCol = spec.pantsCol or Color3.fromRGB(118, 128, 144)
	local shoeCol = spec.shoeCol or Color3.fromRGB(26, 28, 34)
	local soleCol = spec.soleCol or Color3.fromRGB(238, 240, 246)
	local beltCol = spec.beltCol or Color3.fromRGB(26, 28, 34)
	local sockCol = spec.sockCol or Color3.fromRGB(244, 246, 250)

	local lt = char:FindFirstChild("LowerTorso")
	local head = char:FindFirstChild("Head")

	-- 1) TORSO (Male rounded slim OR Female clean tapered slim-waist without spherical bumps!)
	if ut then
		local torsoCol = spec.torsoBaseCol or shirtCol
		if isFem then
			local topH = ut.Size.Y * 0.56
			addRoundedBox(shells, ut, CFrame.new(0, ut.Size.Y * 0.5 - topH * 0.5 + 0.02, 0),
				Vector3.new(ut.Size.X + 0.06, topH, ut.Size.Z + 0.10), 0.13, torsoCol)
			local botH = ut.Size.Y * 0.54
			addRoundedBox(shells, ut, CFrame.new(0, -ut.Size.Y * 0.5 + botH * 0.5 - 0.01, 0),
				Vector3.new(ut.Size.X - 0.24, botH, ut.Size.Z - 0.08), 0.12, torsoCol)
		else
			addRoundedBox(shells, ut, CFrame.new(), ut.Size + Vector3.new(0.08, 0.04, 0.04), 0.13, torsoCol)
		end
		weldTo(ut, makeP(shells, "NeckCyl", Enum.PartType.Cylinder, Vector3.new(0.28, 0.40, 0.40), skin),
			CFrame.new(0, ut.Size.Y * 0.5 + 0.06, 0) * CFrame.Angles(0, 0, math.rad(90)))
	end
	if lt then
		local lowerCol = spec.skirt and shirtCol or pantsCol
		local ltW = isFem and (lt.Size.X - 0.22) or (lt.Size.X + 0.04)
		addRoundedBox(shells, lt, CFrame.new(), Vector3.new(ltW, lt.Size.Y + 0.06, lt.Size.Z + 0.04), 0.10, lowerCol)
		if spec.hasBelt ~= false then
			addRoundedBox(details, lt, CFrame.new(0, lt.Size.Y * 0.30, 0),
				Vector3.new(ltW + 0.08, 0.15, lt.Size.Z + 0.10), 0.04, beltCol)
			weldTo(lt, makeP(details, "Buckle", nil, Vector3.new(0.19, 0.15, 0.06), Color3.fromRGB(186, 194, 206), Enum.Material.Metal),
				CFrame.new(0, lt.Size.Y * 0.30, -lt.Size.Z * 0.5 - 0.055))
		end
	end

	-- 2) ARMS (0.000 gap against torso!)
	for _, side in ipairs({"Left", "Right"}) do
		local ua = char:FindFirstChild(side .. "UpperArm")
		local la = char:FindFirstChild(side .. "LowerArm")
		local ha = char:FindFirstChild(side .. "Hand")
		local armPadX = isFem and -0.04 or 0.02
		if ua then
			if spec.longSleeve then
				addRoundedBox(shells, ua, CFrame.new(), ua.Size + Vector3.new(armPadX, 0.02, armPadX), 0.13, sleeveCol)
			else
				local sh = ua.Size.Y * 0.82
				addRoundedBox(shells, ua, CFrame.new(0, ua.Size.Y * 0.5 - sh * 0.5 + 0.01, 0),
					Vector3.new(ua.Size.X + armPadX + 0.03, sh, ua.Size.Z + armPadX + 0.03), 0.13, sleeveCol)
				addRoundedBox(shells, ua, CFrame.new(0, -ua.Size.Y * 0.5 + ua.Size.Y * 0.14, 0),
					Vector3.new(ua.Size.X + armPadX - 0.05, ua.Size.Y * 0.32, ua.Size.Z + armPadX - 0.05), 0.11, skin)
			end
		end
		if la then
			local laCol = spec.longSleeve and sleeveCol or skin
			local pad = spec.longSleeve and armPadX or (armPadX - 0.05)
			addRoundedBox(shells, la, CFrame.new(), la.Size + Vector3.new(pad, 0.02, pad), 0.12, laCol)
		end
		if ha then
			local hPad = armPadX - 0.05
			addRoundedBox(shells, ha, CFrame.new(), ha.Size + Vector3.new(hPad, 0.02, hPad), 0.10, skin)
		end
	end

	-- 3) LEGS & SHOES
	for _, side in ipairs({"Left", "Right"}) do
		local ul = char:FindFirstChild(side .. "UpperLeg")
		local ll = char:FindFirstChild(side .. "LowerLeg")
		local ft = char:FindFirstChild(side .. "Foot")
		if ul then
			local col = (spec.skirt and not spec.longSkirt) and skin or pantsCol
			local pad = (spec.skirt and not spec.longSkirt) and -0.06 or 0.02
			addRoundedBox(shells, ul, CFrame.new(), ul.Size + Vector3.new(pad, 0.04, pad), 0.12, col)
		end
		if ll then
			if spec.skirt and not spec.longSkirt then
				local topH = ll.Size.Y * 0.38
				local botH = ll.Size.Y * 0.66
				addRoundedBox(shells, ll, CFrame.new(0, ll.Size.Y * 0.5 - topH * 0.5, 0),
					Vector3.new(ll.Size.X - 0.07, topH, ll.Size.Z - 0.07), 0.11, skin)
				addRoundedBox(shells, ll, CFrame.new(0, -ll.Size.Y * 0.5 + botH * 0.5, 0),
					Vector3.new(ll.Size.X - 0.04, botH, ll.Size.Z - 0.04), 0.11, sockCol)
			else
				addRoundedBox(shells, ll, CFrame.new(), ll.Size + Vector3.new(0.02, 0.04, 0.02), 0.12, pantsCol)
			end
		end
		if ft then
			addRoundedBox(shells, ft, CFrame.new(0, 0.02, -0.04),
				Vector3.new(ft.Size.X + 0.04, ft.Size.Y + 0.06, ft.Size.Z + 0.14), 0.08, shoeCol)
			addRoundedBox(shells, ft, CFrame.new(0, -ft.Size.Y * 0.44, -0.04),
				Vector3.new(ft.Size.X + 0.06, 0.10, ft.Size.Z + 0.16), 0.03, soleCol)
		end
	end

	-- 4) OUTERWEAR & ACCESSORIES
	if ut then
		if spec.outfit == "SMA" then
			addShirtDetails(details, ut, spec)
		elseif spec.outfit == "Vest" then
			local vestCol = spec.vestCol or Color3.fromRGB(108, 118, 134)
			if isFem then
				local topH = ut.Size.Y * 0.54
				local botH = ut.Size.Y * 0.52
				addRoundedBox(details, ut, CFrame.new(0, ut.Size.Y * 0.5 - topH * 0.5, 0),
					Vector3.new(ut.Size.X + 0.09, topH, ut.Size.Z + 0.13), 0.13, vestCol, Enum.Material.Fabric)
				addRoundedBox(details, ut, CFrame.new(0, -ut.Size.Y * 0.5 + botH * 0.5 - 0.01, 0),
					Vector3.new(ut.Size.X - 0.20, botH, ut.Size.Z - 0.04), 0.12, vestCol, Enum.Material.Fabric)
			else
				addRoundedBox(details, ut, CFrame.new(0, -0.04, 0), ut.Size + Vector3.new(0.11, -0.06, 0.09), 0.13, vestCol, Enum.Material.Fabric)
			end
			local vZ = -ut.Size.Z * 0.5 - 0.05 - (isFem and 0.04 or 0)
			weldTo(ut, makeP(details, "VNeckPanel", nil, Vector3.new(0.40, 0.40, 0.05), shirtCol),
				CFrame.new(0, ut.Size.Y * 0.5 - 0.21, vZ))
			addShirtDetails(details, ut, {shirtCol = shirtCol, tieCol = spec.tieCol, tieShort = true, showPocket = false, isFemale = isFem})
		elseif spec.outfit == "OpenJacket" then
			local jCol = spec.jacketCol or Color3.fromRGB(44, 58, 92)
			local sideW = ut.Size.X * 0.36
			for _, sx in ipairs({-1, 1}) do
				addRoundedBox(details, ut, CFrame.new(sx * (ut.Size.X * 0.5 - sideW * 0.40), -0.03, 0.02),
					Vector3.new(sideW, ut.Size.Y + 0.06, ut.Size.Z + 0.14), 0.10, jCol, Enum.Material.Fabric)
			end
			addRoundedBox(details, ut, CFrame.new(0, -0.02, ut.Size.Z * 0.5 + 0.03),
				Vector3.new(ut.Size.X + 0.10, ut.Size.Y + 0.04, 0.14), 0.07, jCol, Enum.Material.Fabric)
			addShirtDetails(details, ut, {shirtCol = shirtCol, tieCol = spec.tieCol, tieTilt = spec.tieTilt, showPocket = false})
		elseif spec.outfit == "LabCoat" then
			local coatCol = spec.coatCol or Color3.fromRGB(246, 248, 252)
			local sideW = ut.Size.X * 0.37
			for _, sx in ipairs({-1, 1}) do
				addRoundedBox(details, ut, CFrame.new(sx * (ut.Size.X * 0.5 - sideW * 0.38), -0.02, 0.02),
					Vector3.new(sideW, ut.Size.Y + 0.08, ut.Size.Z + 0.15), 0.10, coatCol)
			end
			addRoundedBox(details, ut, CFrame.new(0, -0.02, ut.Size.Z * 0.5 + 0.04),
				Vector3.new(ut.Size.X + 0.12, ut.Size.Y + 0.06, 0.14), 0.07, coatCol)
			if lt then
				for _, sx in ipairs({-1, 1}) do
					addRoundedBox(details, lt, CFrame.new(sx * (lt.Size.X * 0.34), -0.58, 0.02),
						Vector3.new(lt.Size.X * 0.40, 1.38, lt.Size.Z + 0.16), 0.08, coatCol)
				end
				addRoundedBox(details, lt, CFrame.new(0, -0.58, lt.Size.Z * 0.5 + 0.04),
					Vector3.new(lt.Size.X + 0.12, 1.38, 0.14), 0.07, coatCol)
			end
			addShirtDetails(details, ut, {shirtCol = spec.innerShirtCol or Color3.fromRGB(186, 212, 238), showPocket = false})
		end
	end

	if spec.skirt and lt then
		addPleatedSkirt(details, lt, spec.skirtCol or pantsCol, spec.longSkirt, 2.42)
	end
	if spec.backpack and ut then
		addBackpack(char, ut, spec.backpack[1], spec.backpack[2], spec.backpack[3], isFem)
	end

	-- Clean crimson bite & blood marks (no green veins)
	if spec.biteBloodMarks and ut then
		local bloodCol = Color3.fromRGB(128, 22, 28)
		local rla = char:FindFirstChild("RightLowerArm")
		if rla then
			weldTo(rla, makeP(details, "ForearmBite", nil, Vector3.new(0.24, 0.16, 0.05), bloodCol),
				CFrame.new(0, 0.06, -rla.Size.Z * 0.5 - 0.015) * CFrame.Angles(0, 0, math.rad(-14)))
		end
		weldTo(ut, makeP(details, "CollarBlood", nil, Vector3.new(0.20, 0.16, 0.05), bloodCol),
			CFrame.new(0.16, ut.Size.Y * 0.36, -ut.Size.Z * 0.5 - 0.04) * CFrame.Angles(0, 0, math.rad(16)))
	end

	-- Optional toggleable Awakened aura light
	if spec.awakenedLight and ut then
		local al = Instance.new("PointLight")
		al.Name = "AwakenedAuraLight"; al.Color = Color3.fromRGB(72, 218, 255)
		al.Brightness = 1.6; al.Range = 9; al.Enabled = false; al.Parent = ut
	end

	-- 5) SEAMLESS SMOOTH HEAD + 3D HAIR + PROPS + ANIME FACE + HIGHLIGHT
	buildSmoothHead(char, skin, spec.headMul or 1.0)
	if spec.hair then mountHair3D(char, spec.hair) end
	if head then
		if spec.cheekBandage then
			weldTo(head, makeP(details, "CheekPlaster", nil, Vector3.new(0.22, 0.09, 0.025), Color3.fromRGB(242, 224, 198)),
				CFrame.new(0.27, -0.15, -0.535) * CFrame.Angles(0, 0, math.rad(-12)))
		end
		if spec.glasses then
			addGlasses(details, head, spec.glasses.color or Color3.fromRGB(26, 28, 36), spec.glasses.cracked)
		end
	end

	FaceController.SetFace(char, spec.expr or "Normal")

	local hl = Instance.new("Highlight")
	hl.Name = "AnimeOutline"
	hl.FillTransparency = 1
	hl.OutlineTransparency = 0.20
	hl.OutlineColor = spec.outlineCol or Color3.fromRGB(16, 18, 24)
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Enabled = (spec.enableOutline ~= false)
	hl.Parent = char

	return char
end

return M
