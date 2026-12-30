-- =========================================================================
-- PoseAnimator — 60 FPS Procedural R15 AnimationConstraint / Motor6D Engine
-- Supports 19 expressive cinematic poses without external animation uploads!
-- Place inside: ReplicatedStorage.PoseAnimator (ModuleScript)
-- =========================================================================
local RunService = game:GetService("RunService")

local M = {}
local activeRigs = {}

local function collectJoints(rig)
	local j = {}
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
			j[d.Name] = d
		end
	end
	return j
end

local function ang(rx, ry, rz)
	return CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

function M.Register(rig, initialState)
	if not rig then return end
	local animScript = rig:FindFirstChild("Animate")
	if animScript and animScript:IsA("BaseScript") then animScript.Disabled = true end
	local hum = rig:FindFirstChildOfClass("Humanoid")
	if hum then
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then animator:Destroy() end
		pcall(function() hum.EvaluateStateMachine = false end)
		hum.PlatformStand = true
	end
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("AnimationConstraint") then
			d.Enabled = true
			d.IsKinematic = true
		elseif d:IsA("BasePart") then
			d.Anchored = (d.Name == "HumanoidRootPart")
			if d.Name ~= "HumanoidRootPart" then d.CanCollide = false end
		end
	end
	activeRigs[rig] = {
		joints = collectJoints(rig),
		current = {},
		state = initialState or "Idle",
		t = math.random() * 6,
		speed = 1,
	}
end

function M.SetState(rig, stateName, speed)
	if not rig then return end
	if not activeRigs[rig] then M.Register(rig, stateName) end
	if activeRigs[rig].state ~= stateName then activeRigs[rig].t = 0 end
	activeRigs[rig].state = stateName
	activeRigs[rig].speed = speed or 1
end

function M.ClearAll()
	table.clear(activeRigs)
end

local function computeTargets(s, t)
	local out = {}
	if s == "Idle" then
		local b = math.sin(t * 2.4)
		out.Root = CFrame.new(0, b * 0.04, 0)
		out.Waist = ang(b * 2.5, math.sin(t * 1.1) * 4, 0)
		out.Neck = ang(b * 2, math.sin(t * 0.8) * 7, 0)
		out.LeftShoulder = ang(6 + b * 3, 0, -6)
		out.RightShoulder = ang(6 - b * 3, 0, 6)
		out.LeftElbow = ang(14, 0, 0)
		out.RightElbow = ang(14, 0, 0)

	elseif s == "Walk" then
		local w = math.sin(t * 7.8)
		local bob = math.abs(math.cos(t * 7.8)) * 0.22
		out.Root = CFrame.new(0, bob, 0) * ang(-5, w * 6, 0)
		out.Waist = ang(-3, -w * 8, 0)
		out.Neck = ang(4, w * 5, 0)
		out.LeftHip = ang(w * 42, 0, 0)
		out.RightHip = ang(-w * 42, 0, 0)
		out.LeftKnee = ang(math.max(0, -w) * -44 - 6, 0, 0)
		out.RightKnee = ang(math.max(0, w) * -44 - 6, 0, 0)
		out.LeftShoulder = ang(-w * 40, 0, -6)
		out.RightShoulder = ang(w * 40, 0, 6)
		out.LeftElbow = ang(24, 0, 0)
		out.RightElbow = ang(24, 0, 0)

	elseif s == "WalkChat" then
		local w = math.sin(t * 7.5)
		local g = math.sin(t * 5.2)
		out.Root = CFrame.new(0, math.abs(math.cos(t * 7.5)) * 0.20, 0) * ang(-4, w * 5, 0)
		out.Waist = ang(-2, -w * 6 + g * 5, 0)
		out.Neck = ang(3 + g * 4, g * 12, 0)
		out.LeftHip = ang(w * 40, 0, 0)
		out.RightHip = ang(-w * 40, 0, 0)
		out.LeftKnee = ang(math.max(0, -w) * -42 - 5, 0, 0)
		out.RightKnee = ang(math.max(0, w) * -42 - 5, 0, 0)
		out.LeftShoulder = ang(-w * 34, 0, -6)
		out.LeftElbow = ang(22, 0, 0)
		out.RightShoulder = ang(36 + g * 20, -10, 14)
		out.RightElbow = ang(56 + g * 14, 0, 0)

	elseif s == "RunPanic" then
		local w = math.sin(t * 14.0)
		local bob = math.abs(math.cos(t * 14.0)) * 0.34
		out.Root = CFrame.new(0, bob, 0) * ang(-18, w * 10, 0)
		out.Waist = ang(-14, -w * 12, 0)
		out.Neck = ang(18, math.sin(t * 6) * 16, 0)
		out.LeftHip = ang(w * 64, 0, 0)
		out.RightHip = ang(-w * 64, 0, 0)
		out.LeftKnee = ang(math.max(0, -w) * -75 - 12, 0, 0)
		out.RightKnee = ang(math.max(0, w) * -75 - 12, 0, 0)
		out.LeftShoulder = ang(-w * 72 + 26, 0, -16)
		out.RightShoulder = ang(w * 72 + 26, 0, 16)
		out.LeftElbow = ang(74, 0, 0)
		out.RightElbow = ang(74, 0, 0)

	elseif s == "ShoulderCheck" then
		local w = math.sin(t * 9.5)
		out.Root = CFrame.new(0, math.abs(math.cos(t * 9.5)) * 0.18, 0) * ang(-8, -18, 12)
		out.Waist = ang(-6, -14, 8)
		out.Neck = ang(4, 24, -6)
		out.LeftHip = ang(w * 42, 0, 0)
		out.RightHip = ang(-w * 42, 0, 0)
		out.LeftKnee = ang(math.max(0, -w) * -44 - 5, 0, 0)
		out.RightKnee = ang(math.max(0, w) * -44 - 5, 0, 0)
		out.LeftShoulder = ang(18, 0, -14)
		out.LeftElbow = ang(42, 0, 0)
		out.RightShoulder = ang(-18, 0, 16)
		out.RightElbow = ang(26, 0, 0)

	elseif s == "StumbleSide" then
		local w = math.sin(t * 14)
		out.Root = CFrame.new(0, 0.08, 0) * ang(8, -12, -18 + w * 4)
		out.Waist = ang(10, -16, -12)
		out.Neck = ang(-6, 26, 8)
		out.LeftHip = ang(22, 0, -18)
		out.RightHip = ang(-18, 0, 14)
		out.LeftKnee = ang(-26, 0, 0)
		out.RightKnee = ang(-16, 0, 0)
		out.LeftShoulder = ang(54, 0, -56 + w * 8)
		out.LeftElbow = ang(36, 0, 0)
		out.RightShoulder = ang(68, 0, 48 - w * 8)
		out.RightElbow = ang(44, 0, 0)

	elseif s == "InspectHands" then
		local cyc = math.sin(t * 2.4)
		local lFocus = math.clamp(-cyc * 1.4 + 0.3, 0, 1)
		local rFocus = math.clamp( cyc * 1.4 + 0.3, 0, 1)
		local trem = math.sin(t * 26) * 3.2
		out.Root = CFrame.new(0, -0.06, 0) * ang(-6, 0, 0)
		out.Waist = ang(-10, cyc * 14, trem * 0.25)
		out.Neck = ang(-16, -cyc * 28, trem * 0.4)
		out.LeftShoulder = ang(46 + lFocus * 48, 22, -16 + trem)
		out.LeftElbow = ang(66 + lFocus * 28, 0, 0)
		out.RightShoulder = ang(46 + rFocus * 48, -22, 16 - trem)
		out.RightElbow = ang(66 + rFocus * 28, 0, 0)

	elseif s == "ScreamHorror" then
		local sh = math.sin(t * 32) * 4.5
		out.Root = CFrame.new(0, 0.06, 0) * ang(12, 0, sh * 0.3)
		out.Waist = ang(18, sh * 0.6, 0)
		out.Neck = ang(26, sh * 1.2, sh * 0.5)
		out.LeftShoulder = ang(108, -24, -42 + sh)
		out.LeftElbow = ang(68, 0, 0)
		out.RightShoulder = ang(108, 24, 42 - sh)
		out.RightElbow = ang(68, 0, 0)

	elseif s == "ZombieWalk" then
		local w = math.sin(t * 4.6)
		local twitch = math.sin(t * 13) * 6
		out.Root = CFrame.new(0, math.abs(w) * 0.14, 0) * ang(-14, 0, w * 9)
		out.Waist = ang(-18, w * 8, -8)
		out.Neck = ang(14, twitch, 24 + math.sin(t * 3.2) * 8)
		out.LeftHip = ang(w * 34, 0, -5)
		out.RightHip = ang(-w * 24 - 8, 0, 5)
		out.LeftKnee = ang(-20, 0, 0)
		out.RightKnee = ang(-34, 0, 0)
		out.LeftShoulder = ang(88 + w * 12, 0, -12)
		out.RightShoulder = ang(96 - w * 12, 0, 14)
		out.LeftElbow = ang(34, 0, 0)
		out.RightElbow = ang(26, 0, 0)

	elseif s == "ZombieAttack" then
		local lunge = math.sin(t * 10) * 18
		out.Root = CFrame.new(0, 0.1, -0.3) * ang(-26, 0, 0)
		out.Waist = ang(-22, lunge * 0.5, 0)
		out.Neck = ang(20, 0, 14)
		out.LeftShoulder = ang(116 + lunge, -14, -18)
		out.RightShoulder = ang(120 - lunge, 14, 18)
		out.LeftElbow = ang(40, 0, 0)
		out.RightElbow = ang(40, 0, 0)

	elseif s == "CrouchHide" then
		-- Deep tucked crouch (-2.28 Y) with arms hugging knees cleanly (zero fists blocking face!)
		local sh = math.sin(t * 20) * 1.8
		out.Root = CFrame.new(0, -2.28, 0) * ang(-10, 0, 0)
		out.Waist = ang(-16, sh, 0)
		out.Neck = ang(26, math.sin(t * 2.4) * 12, sh)
		out.LeftHip = ang(98, 0, -8)
		out.RightHip = ang(98, 0, 8)
		out.LeftKnee = ang(-115, 0, 0)
		out.RightKnee = ang(-115, 0, 0)
		out.LeftShoulder = ang(26, 28, 18)
		out.RightShoulder = ang(26, -28, -18)
		out.LeftElbow = ang(98, 0, 0)
		out.RightElbow = ang(98, 0, 0)

	elseif s == "PeekCloset" then
		local sw = math.sin(t * 4) * 4
		out.Root = CFrame.new(0, -0.4, 0)
		out.Waist = ang(-14, sw, 0)
		out.Neck = ang(12, sw * 2.5, 0)
		out.LeftShoulder = ang(64, 16, -22)
		out.RightShoulder = ang(64, -16, 22)
		out.LeftElbow = ang(72, 0, 0)
		out.RightElbow = ang(72, 0, 0)

	elseif s == "Talk" then
		local g = math.sin(t * 7.2)
		local g2 = math.cos(t * 4.5)
		out.Root = CFrame.new(0, math.abs(g2) * 0.06, 0)
		out.Waist = ang(g2 * 4, g * 6, 0)
		out.Neck = ang(g * 9, g2 * 10, g * 4)
		out.RightShoulder = ang(48 + g * 24, -10, 18)
		out.RightElbow = ang(64 + g2 * 18, 0, 0)
		out.LeftShoulder = ang(28 - g * 16, 10, -14)
		out.LeftElbow = ang(48 - g2 * 12, 0, 0)

	elseif s == "Shocked" then
		local sh = math.sin(t * 18) * 3
		out.Root = CFrame.new(0, 0.08, 0.3) * ang(12, 0, 0)
		out.Waist = ang(14, sh, 0)
		out.Neck = ang(-10, sh * 1.8, 0)
		out.LeftShoulder = ang(82, 20, -28)
		out.RightShoulder = ang(82, -20, 28)
		out.LeftElbow = ang(86, 0, 0)
		out.RightElbow = ang(86, 0, 0)

	elseif s == "CoolLean" then
		local b = math.sin(t * 2.0)
		out.Waist = ang(6 + b * 2, -20, -6)
		out.Neck = ang(-4, 22 + b * 5, 8)
		out.LeftShoulder = ang(24, 0, -34)
		out.LeftElbow = ang(76, 0, 0)
		out.RightShoulder = ang(10, 0, 12)
		out.RightElbow = ang(18, 0, 0)

	elseif s == "DuelStance" then
		local b = math.sin(t * 3.6)
		out.Root = CFrame.new(0, -0.35 + b * 0.06, 0) * ang(-10, -24, 0)
		out.Waist = ang(-10, 18, 0)
		out.Neck = ang(8, 12, 0)
		out.LeftHip = ang(34, 0, -10)
		out.RightHip = ang(-28, 0, 10)
		out.LeftKnee = ang(-34, 0, 0)
		out.RightKnee = ang(-26, 0, 0)
		out.LeftShoulder = ang(72 + b * 4, 24, -18)
		out.LeftElbow = ang(84, 0, 0)
		out.RightShoulder = ang(56 - b * 4, -22, 22)
		out.RightElbow = ang(96, 0, 0)

	elseif s == "DuelBlock" then
		local j = math.sin(t * 22) * 3
		out.Root = CFrame.new(0, -0.28, 0.25) * ang(8, -28, 0)
		out.Waist = ang(10, 22, j * 0.3)
		out.Neck = ang(-4, 14, 0)
		out.LeftHip = ang(30, 0, -12)
		out.RightHip = ang(-26, 0, 12)
		out.LeftKnee = ang(-36, 0, 0)
		out.RightKnee = ang(-22, 0, 0)
		out.LeftShoulder = ang(92 + j, 42, -12)
		out.LeftElbow = ang(92, 0, 0)
		out.RightShoulder = ang(84 - j, -34, 18)
		out.RightElbow = ang(88, 0, 0)

	elseif s == "DuelCounter" then
		local p = math.sin(t * 14) * 8
		out.Root = CFrame.new(0, -0.22, -0.35) * ang(-16, 26, 0)
		out.Waist = ang(-12, -32, 0)
		out.Neck = ang(12, 14, 0)
		out.LeftHip = ang(-32, 0, -10)
		out.RightHip = ang(44, 0, 10)
		out.LeftKnee = ang(-20, 0, 0)
		out.RightKnee = ang(-44, 0, 0)
		out.RightShoulder = ang(108 + p, -12, 14)
		out.RightElbow = ang(16, 0, 0)
		out.LeftShoulder = ang(40, 20, -28)
		out.LeftElbow = ang(92, 0, 0)
	end
	return out
end

RunService.PreSimulation:Connect(function(dt)
	local blend = math.clamp(dt * 12, 0, 1)
	for rig, entry in pairs(activeRigs) do
		if rig.Parent then
			entry.t += dt * (entry.speed or 1)
			local targets = computeTargets(entry.state, entry.t)
			for name, jt in pairs(entry.joints) do
				local tgt = targets[name] or CFrame.new()
				local cur = entry.current[name] or CFrame.new()
				local nxt = cur:Lerp(tgt, blend)
				entry.current[name] = nxt
				jt.Transform = nxt
			end
		else
			activeRigs[rig] = nil
		end
	end
end)

return M
