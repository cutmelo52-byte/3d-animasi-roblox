-- =========================================================================
-- CutsceneDirector_Template — Multi-Shot Cinema Camera & Actor Sequencer
-- Place inside: StarterPlayer.StarterPlayerScripts.CutsceneDirector (LocalScript)
-- Requires:
--   - ReplicatedStorage.PoseAnimator, FaceController, LightingPresets
--   - ReplicatedStorage.CharacterTemplates (Folder of clean built characters)
--   - ReplicatedStorage.CutsceneTrigger (BindableEvent)
-- Usage from MCP execute_luau (Client):
--   ReplicatedStorage.CutsceneTrigger:Fire("Shot", shotIdx, true, customDur)
-- =========================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local PoseAnimator = require(ReplicatedStorage:WaitForChild("PoseAnimator"))
local FaceController = require(ReplicatedStorage:WaitForChild("FaceController"))
local LightingPresets = require(ReplicatedStorage:WaitForChild("LightingPresets"))
local CutsceneTrigger = ReplicatedStorage:WaitForChild("CutsceneTrigger")
local tplFolder = ReplicatedStorage:WaitForChild("CharacterTemplates")

local SHOT_DUR = {
	[1] = 8.0,
	[2] = 6.0,
}

local active = false
local stageFolder = nil
local fxFolder = nil
local actors = {}
local activeMovers = {}
local runToken = 0

local camState = {
	fromPos = Vector3.new(0, 6, 16), fromLook = Vector3.new(0, 4, 0),
	toPos = Vector3.new(0, 6, 16),   toLook = Vector3.new(0, 4, 0),
	startTime = 0, duration = 1, shake = 0, fov = 46,
}

-- Full-screen White Flash Transition Overlay
local flashGui = Instance.new("ScreenGui")
flashGui.Name = "CutsceneFlash_UI"
flashGui.IgnoreGuiInset = true
flashGui.DisplayOrder = 100
flashGui.ResetOnSpawn = false
flashGui.Parent = player:WaitForChild("PlayerGui")

local whiteFlash = Instance.new("Frame")
whiteFlash.Size = UDim2.fromScale(1, 1)
whiteFlash.BackgroundColor3 = Color3.new(1, 1, 1)
whiteFlash.BorderSizePixel = 0
whiteFlash.BackgroundTransparency = 1
whiteFlash.Visible = false
whiteFlash.Parent = flashGui

local function triggerWhiteFlash(fadeInDur, holdDur, fadeOutDur)
	whiteFlash.Visible = true
	whiteFlash.BackgroundTransparency = 1
	TweenService:Create(whiteFlash, TweenInfo.new(fadeInDur or 0.40, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 0}):Play()
	task.spawn(function()
		task.wait((fadeInDur or 0.40) + (holdDur or 0.14))
		local twOut = TweenService:Create(whiteFlash, TweenInfo.new(fadeOutDur or 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
		twOut:Play()
		twOut.Completed:Wait()
		whiteFlash.Visible = false
	end)
end

local function setCinemaChrome(hideChrome)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not hideChrome)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not hideChrome)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not hideChrome)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, not hideChrome)
	end)
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, g in ipairs(pg:GetChildren()) do
			if g:IsA("ScreenGui") and g.Name ~= "CutsceneFlash_UI" then
				g.Enabled = not hideChrome
			end
		end
	end
end

local function setCam(fromPos, fromLook, toPos, toLook, dur, fov, shake)
	camState.fromPos = fromPos
	camState.fromLook = fromLook
	camState.toPos = toPos
	camState.toLook = toLook
	camState.startTime = os.clock()
	camState.duration = math.max(0.05, dur or 4)
	camState.fov = fov or 46
	camState.shake = shake or 0
end

local function ensureActors(actorNames)
	if stageFolder then return end
	-- Hide showcase cast locally so zero duplicates appear
	local showcase = Workspace:FindFirstChild("Cast_Characters")
	if showcase then showcase.Parent = nil end

	stageFolder = Instance.new("Folder")
	stageFolder.Name = "Cutscene_LiveActors"
	stageFolder.Parent = Workspace
	fxFolder = Instance.new("Folder")
	fxFolder.Name = "Cutscene_FX"
	fxFolder.Parent = stageFolder

	for key, tplName in pairs(actorNames) do
		local tpl = tplFolder:FindFirstChild(tplName)
		if tpl then
			local m = tpl:Clone()
			m.Name = key
			m.Parent = stageFolder
			PoseAnimator.Register(m, "Idle")
			actors[key] = m
		end
	end
end

local function parkActors()
	table.clear(activeMovers)
	if fxFolder then fxFolder:ClearAllChildren() end
	local i = 0
	for _, m in pairs(actors) do
		if m then
			m:PivotTo(CFrame.new(-260 + i * 6, 4, -260))
			PoseAnimator.SetState(m, "Idle")
			FaceController.SetTalking(m, false)
			local hl = m:FindFirstChild("AnimeOutline")
			if hl then hl.Enabled = false end -- stay under Roblox 31-Highlight limit!
			i += 1
		end
	end
end

local function placeActor(m, pos, lookAt, pose, expr, talking, speed)
	if not m then return end
	local hl = m:FindFirstChild("AnimeOutline")
	if hl then hl.Enabled = true end
	m:PivotTo(CFrame.lookAt(pos, Vector3.new(lookAt.X, pos.Y, lookAt.Z)))
	PoseAnimator.SetState(m, pose or "Idle", speed or 1.0)
	FaceController.SetFace(m, expr or "Normal")
	FaceController.SetTalking(m, talking == true)
end

local function moveActor(m, fromP, toP, dur, pose, expr, talking, speed, faceTarget)
	if not m then return end
	local hl = m:FindFirstChild("AnimeOutline")
	if hl then hl.Enabled = true end
	PoseAnimator.SetState(m, pose or "Walk", speed or 1.0)
	FaceController.SetFace(m, expr or "Normal")
	FaceController.SetTalking(m, talking == true)
	table.insert(activeMovers, {
		m = m, fromP = fromP, toP = toP,
		startTime = os.clock(), dur = math.max(0.05, dur or 4),
		faceTarget = faceTarget,
	})
end

-- Customize actor map & shot definitions per series/episode:
local CAST_MAP = {
	Hero = "01_Hero_MC",
	Friend = "02_Friend",
}

local function playShot(shotIdx, token, customDur)
	if token ~= runToken then return end
	local dur = customDur or SHOT_DUR[shotIdx] or 4.0
	parkActors()

	if shotIdx == 1 then
		LightingPresets.Apply("Pagi")
		moveActor(actors.Hero, Vector3.new(-10, 0.5, 0), Vector3.new(10, 0.5, 0), dur, "WalkChat", "Normal", true, 1.0)
		setCam(Vector3.new(0, 4.3, 6), Vector3.new(-10, 4.0, 0), Vector3.new(16, 4.3, 6), Vector3.new(10, 4.0, 0), dur, 46, 0)
	elseif shotIdx == 2 then
		LightingPresets.Apply("Malam")
		placeActor(actors.Hero, Vector3.new(0, 0.5, 0), Vector3.new(0, 0.5, 10), "Shocked", "Kaget", false, 1.0)
		setCam(Vector3.new(0, 4.2, 8), Vector3.new(0, 4.2, 0), Vector3.new(0, 4.3, 5), Vector3.new(0, 4.2, 0), dur, 42, 0.04)
		task.spawn(function()
			task.wait(math.max(0.1, dur - 0.52))
			if token == runToken and active then triggerWhiteFlash(0.42, 0.14, 0.45) end
		end)
	end
end

CutsceneTrigger.Event:Connect(function(cmd, arg1, arg2, arg3)
	if cmd == "Shot" then
		runToken += 1
		active = true
		ensureActors(CAST_MAP)
		setCinemaChrome(arg2 == true)
		playShot(tonumber(arg1) or 1, runToken, tonumber(arg3))
	elseif cmd == "Stop" then
		runToken += 1
		active = false
		table.clear(activeMovers)
		setCinemaChrome(false)
		camera.CameraType = Enum.CameraType.Custom
	end
end)

RunService.RenderStepped:Connect(function()
	if not active then return end
	local now = os.clock()
	local a = math.clamp((now - camState.startTime) / camState.duration, 0, 1)
	local ease = a * a * (3 - 2 * a)
	local pos = camState.fromPos:Lerp(camState.toPos, ease)
	local look = camState.fromLook:Lerp(camState.toLook, ease)
	if camState.shake > 0 then
		pos += Vector3.new(
			(math.sin(now * 47.3) + math.cos(now * 31.1)) * camState.shake,
			(math.cos(now * 53.7) - math.sin(now * 29.4)) * camState.shake * 0.7,
			0
		)
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = camState.fov
	camera.CFrame = CFrame.lookAt(pos, look)

	for _, mv in ipairs(activeMovers) do
		if mv.m and mv.m.Parent then
			local t = math.clamp((now - mv.startTime) / mv.dur, 0, 1)
			local curP = mv.fromP:Lerp(mv.toP, t)
			local lookP = mv.faceTarget and Vector3.new(mv.faceTarget.X, curP.Y, mv.faceTarget.Z) or Vector3.new(mv.toP.X, curP.Y, mv.toP.Z)
			if (lookP - curP).Magnitude > 0.01 then
				mv.m:PivotTo(CFrame.lookAt(curP, lookP))
			else
				mv.m:PivotTo(CFrame.new(curP))
			end
		end
	end
end)
