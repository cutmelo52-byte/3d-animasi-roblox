-- =========================================================================
-- FaceController v2.3 — Flush Anime Faces + Live Lip-Sync + Auto-Blink + Female Eyelashes
-- Expressions: Normal | Ngomong | Kaget | Takut | Smirk | HalfZombie | Awakened | Zombie
-- Place inside: ReplicatedStorage.FaceController (ModuleScript)
-- =========================================================================
local RunService = game:GetService("RunService")
local M = {}

local tracked = {}

local function makeBox(parent, props)
	local f = Instance.new("Frame")
	f.Name = props.Name or "Box"
	f.BorderSizePixel = 0
	f.BackgroundColor3 = props.Color or Color3.fromRGB(22, 20, 20)
	f.Size = props.Size or UDim2.fromOffset(20, 20)
	f.Position = props.Pos or UDim2.fromOffset(0, 0)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Rotation = props.Rot or 0
	f.BackgroundTransparency = props.Trans or 0
	f.ZIndex = props.Z or 2
	f.Visible = (props.Visible ~= false)
	f.Parent = parent
	if props.Corner then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(props.Corner, 0)
		c.Parent = f
	end
	if props.Stroke then
		local s = Instance.new("UIStroke")
		s.Color = props.StrokeColor or Color3.fromRGB(20, 18, 18)
		s.Thickness = props.Stroke
		s.Parent = f
	end
	return f
end

local function makeMouthText(parent, txt, size, pos, rot, col)
	local l = Instance.new("TextLabel")
	l.Name = "SmileCurve"
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Rotation = rot or 0
	l.Text = txt
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = col or Color3.fromRGB(22, 20, 22)
	l.ZIndex = 4
	l.Parent = parent
	return l
end

function M.SetFace(character, expr)
	if not character then return end
	local host = character:FindFirstChild("SmoothFaceHost", true)
		or character:FindFirstChild("SmoothHead")
		or character:FindFirstChild("Head")
	if not host then return end

	local oldHead = character:FindFirstChild("Head")
	if oldHead then
		local oldDecal = oldHead:FindFirstChild("face")
		if oldDecal and oldDecal:IsA("Decal") then oldDecal.Transparency = 1 end
		if host ~= oldHead then
			local stale = oldHead:FindFirstChild("AnimeFaceGui")
			if stale then stale:Destroy() end
		end
	end

	local sg = host:FindFirstChild("AnimeFaceGui")
	if not sg then
		sg = Instance.new("SurfaceGui")
		sg.Name = "AnimeFaceGui"
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(256, 256)
		sg.LightInfluence = 0.08
		sg.Brightness = 1
		sg.ClipsDescendants = false
		sg.Parent = host
	end
	sg.ZOffset = (host.Name == "SmoothFaceHost") and 0.004 or 0.10
	sg.ClipsDescendants = false
	sg:ClearAllChildren()
	character:SetAttribute("Expression", expr)

	local root = Instance.new("Frame")
	root.Name = "FaceRoot"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = sg

	local eyeGroup = Instance.new("Frame")
	eyeGroup.Name = "EyeGroup"
	eyeGroup.Size = UDim2.fromOffset(256, 114)
	eyeGroup.Position = UDim2.fromOffset(128, 134)
	eyeGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	eyeGroup.BackgroundTransparency = 1
	eyeGroup.Parent = root

	local restMouth = Instance.new("Frame")
	restMouth.Name = "RestMouth"
	restMouth.Size = UDim2.fromScale(1, 1)
	restMouth.BackgroundTransparency = 1
	restMouth.Parent = root

	local talkMouth = makeBox(root, {
		Name = "TalkMouth",
		Size = UDim2.fromOffset(62, 46),
		Pos = UDim2.fromOffset(128, 212),
		Color = Color3.fromRGB(98, 28, 34),
		Corner = 0.46,
		Stroke = 7,
		Z = 5,
		Visible = false,
	})
	makeBox(talkMouth, {
		Name = "Tongue",
		Size = UDim2.fromScale(0.64, 0.38),
		Pos = UDim2.fromScale(0.5, 0.74),
		Color = Color3.fromRGB(232, 112, 122),
		Corner = 0.5,
		Z = 6,
	})

	local L_EYE = UDim2.fromOffset(60, 57)
	local R_EYE = UDim2.fromOffset(196, 57)
	local DARK = Color3.fromRGB(18, 16, 22)
	local WHITE = Color3.fromRGB(252, 252, 255)
	local BLUSH = Color3.fromRGB(235, 132, 136)
	local isFem = (character:GetAttribute("IsFemale") == true)

	local function addLashes()
		if not isFem then return end
		makeBox(eyeGroup, {Size = UDim2.fromOffset(18, 7), Pos = UDim2.fromOffset(30, 34), Color = DARK, Rot = 24, Corner = 0.5, Z = 4})
		makeBox(eyeGroup, {Size = UDim2.fromOffset(18, 7), Pos = UDim2.fromOffset(226, 34), Color = DARK, Rot = -24, Corner = 0.5, Z = 4})
	end

	if expr == "Normal" then
		makeBox(root, {Size = UDim2.fromOffset(34, 15), Pos = UDim2.fromOffset(42, 182), Color = BLUSH, Trans = 0.72, Corner = 0.5, Z = 1})
		makeBox(root, {Size = UDim2.fromOffset(34, 15), Pos = UDim2.fromOffset(214, 182), Color = BLUSH, Trans = 0.72, Corner = 0.5, Z = 1})
		for _, pos in ipairs({L_EYE, R_EYE}) do
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(54, 68), Pos = pos, Color = DARK, Corner = 0.48})
			makeBox(eye, {Size = UDim2.fromOffset(20, 20), Pos = UDim2.fromOffset(35, 20), Color = WHITE, Corner = 0.5, Z = 3})
			makeBox(eye, {Size = UDim2.fromOffset(9, 9), Pos = UDim2.fromOffset(18, 48), Color = WHITE, Trans = 0.2, Corner = 0.5, Z = 3})
		end
		addLashes()
		makeBox(root, {Size = UDim2.fromOffset(50, 11), Pos = UDim2.fromOffset(60, 82), Color = DARK, Rot = -5, Corner = 0.5})
		makeBox(root, {Size = UDim2.fromOffset(50, 11), Pos = UDim2.fromOffset(196, 82), Color = DARK, Rot = 5, Corner = 0.5})
		makeMouthText(restMouth, ")", UDim2.fromOffset(72, 72), UDim2.fromOffset(128, 204), 90, DARK)

	elseif expr == "Ngomong" then
		for _, pos in ipairs({L_EYE, R_EYE}) do
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(54, 68), Pos = pos, Color = DARK, Corner = 0.48})
			makeBox(eye, {Size = UDim2.fromOffset(20, 20), Pos = UDim2.fromOffset(35, 20), Color = WHITE, Corner = 0.5, Z = 3})
		end
		addLashes()
		makeBox(root, {Size = UDim2.fromOffset(52, 11), Pos = UDim2.fromOffset(60, 78), Color = DARK, Rot = -7, Corner = 0.5})
		makeBox(root, {Size = UDim2.fromOffset(52, 11), Pos = UDim2.fromOffset(196, 78), Color = DARK, Rot = 7, Corner = 0.5})
		local m = makeBox(restMouth, {Size = UDim2.fromOffset(56, 56), Pos = UDim2.fromOffset(128, 212), Color = Color3.fromRGB(98, 28, 34), Corner = 0.5, Stroke = 7})
		makeBox(m, {Size = UDim2.fromOffset(34, 20), Pos = UDim2.fromOffset(28, 40), Color = Color3.fromRGB(232, 112, 122), Corner = 0.5, Z = 3})

	elseif expr == "Kaget" then
		for _, pos in ipairs({L_EYE, R_EYE}) do
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(72, 78), Pos = pos, Color = WHITE, Corner = 0.5, Stroke = 8})
			makeBox(eye, {Size = UDim2.fromOffset(24, 24), Pos = UDim2.fromOffset(36, 39), Color = DARK, Corner = 0.5, Z = 3})
		end
		makeBox(root, {Size = UDim2.fromOffset(52, 11), Pos = UDim2.fromOffset(60, 68), Color = DARK, Rot = -14, Corner = 0.5})
		makeBox(root, {Size = UDim2.fromOffset(52, 11), Pos = UDim2.fromOffset(196, 68), Color = DARK, Rot = 14, Corner = 0.5})
		makeBox(restMouth, {Size = UDim2.fromOffset(66, 68), Pos = UDim2.fromOffset(128, 214), Color = Color3.fromRGB(78, 22, 28), Corner = 0.45, Stroke = 7})
		makeBox(root, {Size = UDim2.fromOffset(22, 38), Pos = UDim2.fromOffset(238, 108), Color = Color3.fromRGB(132, 206, 255), Corner = 0.5, Stroke = 4})

	elseif expr == "Takut" then
		for _, pos in ipairs({L_EYE, R_EYE}) do
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(66, 68), Pos = pos, Color = WHITE, Corner = 0.5, Stroke = 7})
			makeBox(eye, {Size = UDim2.fromOffset(20, 20), Pos = UDim2.fromOffset(26, 34), Color = DARK, Corner = 0.5, Z = 3})
		end
		makeBox(root, {Size = UDim2.fromOffset(54, 11), Pos = UDim2.fromOffset(60, 74), Color = DARK, Rot = -20, Corner = 0.5})
		makeBox(root, {Size = UDim2.fromOffset(54, 11), Pos = UDim2.fromOffset(196, 74), Color = DARK, Rot = 20, Corner = 0.5})
		makeBox(restMouth, {Size = UDim2.fromOffset(80, 28), Pos = UDim2.fromOffset(128, 212), Color = WHITE, Corner = 0.35, Stroke = 7})
		makeBox(root, {Size = UDim2.fromOffset(20, 34), Pos = UDim2.fromOffset(236, 112), Color = Color3.fromRGB(132, 206, 255), Corner = 0.5, Stroke = 4})

	elseif expr == "Smirk" then
		for _, pos in ipairs({L_EYE, R_EYE}) do
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(56, 40), Pos = pos, Color = DARK, Corner = 0.4})
			makeBox(eye, {Size = UDim2.fromOffset(14, 14), Pos = UDim2.fromOffset(36, 15), Color = WHITE, Corner = 0.5, Z = 3})
		end
		addLashes()
		makeBox(root, {Size = UDim2.fromOffset(56, 12), Pos = UDim2.fromOffset(60, 86), Color = DARK, Rot = 10, Corner = 0.4})
		makeBox(root, {Size = UDim2.fromOffset(56, 12), Pos = UDim2.fromOffset(196, 86), Color = DARK, Rot = -14, Corner = 0.4})
		makeMouthText(restMouth, ")", UDim2.fromOffset(74, 74), UDim2.fromOffset(136, 202), 76, DARK)

	elseif expr == "HalfZombie" then
		local eyeL = makeBox(eyeGroup, {Size = UDim2.fromOffset(56, 42), Pos = L_EYE, Color = DARK, Corner = 0.4})
		makeBox(eyeL, {Size = UDim2.fromOffset(14, 14), Pos = UDim2.fromOffset(36, 15), Color = WHITE, Corner = 0.5, Z = 3})
		makeBox(eyeGroup, {Size = UDim2.fromOffset(74, 62), Pos = R_EYE, Color = Color3.fromRGB(84, 24, 34), Trans = 0.25, Corner = 0.5, Z = 1})
		local eyeR = makeBox(eyeGroup, {Size = UDim2.fromOffset(58, 44), Pos = R_EYE, Color = Color3.fromRGB(28, 12, 16), Corner = 0.4, Stroke = 5, StrokeColor = Color3.fromRGB(178, 28, 34)})
		makeBox(eyeR, {Size = UDim2.fromOffset(28, 28), Pos = UDim2.fromOffset(29, 22), Color = Color3.fromRGB(255, 76, 48), Corner = 0.5, Z = 3})
		makeBox(eyeR, {Size = UDim2.fromOffset(11, 11), Pos = UDim2.fromOffset(29, 22), Color = Color3.fromRGB(255, 236, 150), Corner = 0.5, Z = 4})
		makeBox(root, {Size = UDim2.fromOffset(58, 12), Pos = UDim2.fromOffset(60, 84), Color = DARK, Rot = 16, Corner = 0.3})
		makeBox(root, {Size = UDim2.fromOffset(58, 12), Pos = UDim2.fromOffset(196, 84), Color = DARK, Rot = -18, Corner = 0.3})
		local grin = makeBox(restMouth, {Size = UDim2.fromOffset(92, 32), Pos = UDim2.fromOffset(130, 210), Color = WHITE, Rot = -8, Corner = 0.4, Stroke = 7})
		makeBox(grin, {Size = UDim2.fromOffset(80, 5), Pos = UDim2.fromOffset(46, 16), Color = DARK, Z = 3})

	elseif expr == "Awakened" then
		for _, pos in ipairs({L_EYE, R_EYE}) do
			makeBox(eyeGroup, {Size = UDim2.fromOffset(78, 62), Pos = pos, Color = Color3.fromRGB(48, 186, 255), Trans = 0.35, Corner = 0.5, Z = 1})
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(58, 42), Pos = pos, Color = Color3.fromRGB(16, 28, 48), Corner = 0.4, Stroke = 5, StrokeColor = Color3.fromRGB(92, 224, 255)})
			makeBox(eye, {Size = UDim2.fromOffset(28, 28), Pos = UDim2.fromOffset(29, 21), Color = Color3.fromRGB(110, 236, 255), Corner = 0.5, Z = 3})
			makeBox(eye, {Size = UDim2.fromOffset(11, 11), Pos = UDim2.fromOffset(29, 21), Color = WHITE, Corner = 0.5, Z = 4})
		end
		makeBox(root, {Size = UDim2.fromOffset(58, 12), Pos = UDim2.fromOffset(60, 84), Color = DARK, Rot = 14, Corner = 0.3})
		makeBox(root, {Size = UDim2.fromOffset(58, 12), Pos = UDim2.fromOffset(196, 84), Color = DARK, Rot = -14, Corner = 0.3})
		makeBox(restMouth, {Size = UDim2.fromOffset(60, 11), Pos = UDim2.fromOffset(128, 210), Color = DARK, Corner = 0.5})

	else -- "Zombie"
		for _, pos in ipairs({L_EYE, R_EYE}) do
			makeBox(eyeGroup, {Size = UDim2.fromOffset(76, 74), Pos = pos, Color = Color3.fromRGB(72, 62, 74), Trans = 0.2, Corner = 0.5, Z = 1})
			local eye = makeBox(eyeGroup, {Size = UDim2.fromOffset(58, 60), Pos = pos, Color = Color3.fromRGB(232, 224, 198), Corner = 0.5, Stroke = 7, StrokeColor = Color3.fromRGB(58, 26, 28)})
			makeBox(eye, {Size = UDim2.fromOffset(16, 16), Pos = UDim2.fromOffset(29, 30), Color = Color3.fromRGB(142, 28, 24), Corner = 0.5, Z = 3})
		end
		makeBox(root, {Size = UDim2.fromOffset(56, 11), Pos = UDim2.fromOffset(60, 76), Color = DARK, Rot = 18, Corner = 0.3})
		makeBox(root, {Size = UDim2.fromOffset(56, 11), Pos = UDim2.fromOffset(196, 76), Color = DARK, Rot = -16, Corner = 0.3})
		local zm = makeBox(restMouth, {Size = UDim2.fromOffset(88, 60), Pos = UDim2.fromOffset(128, 212), Color = Color3.fromRGB(58, 18, 22), Corner = 0.35, Stroke = 7})
		makeBox(zm, {Size = UDim2.fromOffset(70, 13), Pos = UDim2.fromOffset(44, 11), Color = Color3.fromRGB(224, 218, 198), Z = 3})
		makeBox(zm, {Size = UDim2.fromOffset(60, 12), Pos = UDim2.fromOffset(44, 48), Color = Color3.fromRGB(224, 218, 198), Z = 3})
	end

	local prevTalk = tracked[character] and tracked[character].talking or false
	tracked[character] = {
		talking = prevTalk or (expr == "Ngomong"),
		talkT = 0,
		blinkTimer = 2.5 + math.random() * 2.5,
		blinkDur = 0,
		expr = expr,
		eyeGroup = eyeGroup,
		restMouth = restMouth,
		talkMouth = talkMouth,
	}
	if tracked[character].talking then
		restMouth.Visible = false
		talkMouth.Visible = true
	end
end

function M.SetTalking(character, isTalking)
	local st = tracked[character]
	if not st then return end
	st.talking = (isTalking == true)
	if st.restMouth and st.restMouth.Parent then st.restMouth.Visible = not st.talking end
	if st.talkMouth and st.talkMouth.Parent then st.talkMouth.Visible = st.talking end
end

if RunService:IsClient() then
	local SHAPES = {
		{60, 16, 0.50},
		{46, 46, 0.50},
		{74, 34, 0.42},
		{62, 60, 0.46},
	}
	RunService.RenderStepped:Connect(function(dt)
		for char, st in pairs(tracked) do
			if not (char.Parent and st.eyeGroup and st.eyeGroup.Parent) then
				tracked[char] = nil
			else
				if st.talking and st.talkMouth and st.talkMouth.Parent then
					st.talkT += dt
					local wave = math.sin(st.talkT * 21.0) + 0.55 * math.sin(st.talkT * 33.7) + 0.35 * math.cos(st.talkT * 11.3)
					local idx = math.clamp(math.floor((wave + 1.9) / 3.8 * 4) + 1, 1, 4)
					local sh = SHAPES[idx]
					local curSz = st.talkMouth.Size
					local a = math.clamp(dt * 26, 0, 1)
					st.talkMouth.Size = UDim2.fromOffset(
						curSz.X.Offset + (sh[1] - curSz.X.Offset) * a,
						curSz.Y.Offset + (sh[2] - curSz.Y.Offset) * a
					)
				end
				if st.expr ~= "Zombie" and st.expr ~= "Kaget" then
					if st.blinkDur > 0 then
						st.blinkDur -= dt
						if st.blinkDur <= 0 then st.eyeGroup.Size = UDim2.fromOffset(256, 114) end
					else
						st.blinkTimer -= dt
						if st.blinkTimer <= 0 then
							st.blinkTimer = 3.0 + math.random() * 2.8
							st.blinkDur = 0.11
							st.eyeGroup.Size = UDim2.fromOffset(256, 14)
						end
					end
				end
			end
		end
	end)
end

return M
