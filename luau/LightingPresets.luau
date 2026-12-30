-- =========================================================================
-- LightingPresets — Cinematic Time-of-Day & Automatic Night Lamp Controller
-- Modes: Pagi | Siang | Sore | Malam
-- Auto-controls any Light with Attribute `ExteriorLamp=true` and `BaseBrightness`,
-- and any BasePart with Attribute `ExteriorBulb=true`.
-- Place inside: ReplicatedStorage.LightingPresets (ModuleScript)
-- =========================================================================
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local M = {}

M.Modes = {
	Pagi = {
		ClockTime = 7.15, GeographicLatitude = 24,
		Brightness = 2.15, Exposure = -0.20, ShadowSoftness = 0.16,
		EnvDiff = 0.36, EnvSpec = 0.28,
		Ambient = Color3.fromRGB(64, 70, 82), Outdoor = Color3.fromRGB(98, 106, 120),
		ColorShiftTop = Color3.fromRGB(255, 240, 212), ColorShiftBot = Color3.fromRGB(64, 76, 98),
		AtmDensity = 0.24, AtmOffset = 0.25, AtmHaze = 1.4, AtmGlare = 0.35,
		AtmCol = Color3.fromRGB(218, 224, 236), AtmDecay = Color3.fromRGB(142, 162, 192),
		CC_Bright = -0.04, CC_Contrast = 0.15, CC_Sat = 0.06, CC_Tint = Color3.fromRGB(255, 247, 236),
		SunRaysInt = 0.12, SunRaysSpread = 0.65,
		BloomInt = 0.18, BloomSize = 16, BloomThresh = 1.35,
		LampScale = 0.0,
	},
	Siang = {
		ClockTime = 14.5, GeographicLatitude = 28,
		Brightness = 2.05, Exposure = -0.28, ShadowSoftness = 0.15,
		EnvDiff = 0.34, EnvSpec = 0.26,
		Ambient = Color3.fromRGB(44, 48, 56), Outdoor = Color3.fromRGB(74, 80, 92),
		ColorShiftTop = Color3.fromRGB(255, 248, 234), ColorShiftBot = Color3.fromRGB(58, 66, 80),
		AtmDensity = 0.22, AtmOffset = 0.25, AtmHaze = 1.2, AtmGlare = 0.20,
		AtmCol = Color3.fromRGB(198, 212, 226), AtmDecay = Color3.fromRGB(118, 134, 158),
		CC_Bright = -0.05, CC_Contrast = 0.16, CC_Sat = -0.04, CC_Tint = Color3.fromRGB(252, 250, 246),
		SunRaysInt = 0.08, SunRaysSpread = 0.55,
		BloomInt = 0.16, BloomSize = 14, BloomThresh = 1.40,
		LampScale = 0.0,
	},
	Sore = {
		ClockTime = 16.85, GeographicLatitude = 24,
		Brightness = 2.10, Exposure = -0.20, ShadowSoftness = 0.18,
		EnvDiff = 0.32, EnvSpec = 0.30,
		Ambient = Color3.fromRGB(48, 40, 48), Outdoor = Color3.fromRGB(84, 64, 60),
		ColorShiftTop = Color3.fromRGB(255, 196, 138), ColorShiftBot = Color3.fromRGB(54, 42, 62),
		AtmDensity = 0.32, AtmOffset = 0.18, AtmHaze = 2.2, AtmGlare = 0.45,
		AtmCol = Color3.fromRGB(214, 162, 128), AtmDecay = Color3.fromRGB(122, 82, 74),
		CC_Bright = -0.04, CC_Contrast = 0.18, CC_Sat = 0.04, CC_Tint = Color3.fromRGB(255, 232, 212),
		SunRaysInt = 0.16, SunRaysSpread = 0.72,
		BloomInt = 0.24, BloomSize = 20, BloomThresh = 1.20,
		LampScale = 0.55,
	},
	Malam = {
		ClockTime = 21.6, GeographicLatitude = 28,
		Brightness = 1.30, Exposure = 0.02, ShadowSoftness = 0.22,
		EnvDiff = 0.34, EnvSpec = 0.36,
		Ambient = Color3.fromRGB(38, 46, 68), Outdoor = Color3.fromRGB(58, 72, 104),
		ColorShiftTop = Color3.fromRGB(128, 156, 210), ColorShiftBot = Color3.fromRGB(26, 34, 52),
		AtmDensity = 0.34, AtmOffset = 0.16, AtmHaze = 2.2, AtmGlare = 0.18,
		AtmCol = Color3.fromRGB(78, 98, 136), AtmDecay = Color3.fromRGB(38, 52, 78),
		CC_Bright = 0.00, CC_Contrast = 0.16, CC_Sat = -0.08, CC_Tint = Color3.fromRGB(228, 238, 255),
		SunRaysInt = 0.05, SunRaysSpread = 0.45,
		BloomInt = 0.32, BloomSize = 22, BloomThresh = 1.05,
		LampScale = 1.0,
	},
}

local function updateExteriorLamps(scale)
	local isOn = (scale > 0.01)
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("Light") and d:GetAttribute("ExteriorLamp") then
			local baseB = d:GetAttribute("BaseBrightness") or 2.5
			d.Enabled = isOn
			if isOn then d.Brightness = baseB * scale end
		elseif d:IsA("BasePart") and d:GetAttribute("ExteriorBulb") then
			d.Material = isOn and Enum.Material.Neon or Enum.Material.SmoothPlastic
			d.Color = isOn and Color3.fromRGB(255, 232, 178) or Color3.fromRGB(222, 228, 236)
		end
	end
end

function M.Apply(modeName)
	local cfg = M.Modes[modeName]
	if not cfg then return end
	Lighting.GlobalShadows = true
	Lighting.ClockTime = cfg.ClockTime
	Lighting.GeographicLatitude = cfg.GeographicLatitude
	Lighting.Brightness = cfg.Brightness
	Lighting.ExposureCompensation = cfg.Exposure
	Lighting.ShadowSoftness = cfg.ShadowSoftness
	Lighting.EnvironmentDiffuseScale = cfg.EnvDiff
	Lighting.EnvironmentSpecularScale = cfg.EnvSpec
	Lighting.Ambient = cfg.Ambient
	Lighting.OutdoorAmbient = cfg.Outdoor
	Lighting.ColorShift_Top = cfg.ColorShiftTop
	Lighting.ColorShift_Bottom = cfg.ColorShiftBot

	local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
	atm.Density = cfg.AtmDensity; atm.Offset = cfg.AtmOffset; atm.Haze = cfg.AtmHaze; atm.Glare = cfg.AtmGlare
	atm.Color = cfg.AtmCol; atm.Decay = cfg.AtmDecay

	local cc = Lighting:FindFirstChild("CinemaColor") or Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)
	cc.Name = "CinemaColor"; cc.Enabled = true
	cc.Brightness = cfg.CC_Bright; cc.Contrast = cfg.CC_Contrast; cc.Saturation = cfg.CC_Sat; cc.TintColor = cfg.CC_Tint

	local sr = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect", Lighting)
	sr.Enabled = true; sr.Intensity = cfg.SunRaysInt; sr.Spread = cfg.SunRaysSpread

	local bl = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect", Lighting)
	bl.Enabled = true; bl.Intensity = cfg.BloomInt; bl.Size = cfg.BloomSize; bl.Threshold = cfg.BloomThresh

	updateExteriorLamps(cfg.LampScale or 0)
end

-- Horror Chaos Preset: Pitch-dark night illuminated ONLY by localized shadow-casting firelights + flickering konslet lamps!
function M.ApplyHorrorFireDarkness()
	M.Apply("Malam")
	updateExteriorLamps(0.0)
	Lighting.ClockTime = 23.0
	Lighting.Brightness = 0.06
	Lighting.ExposureCompensation = -0.68
	Lighting.Ambient = Color3.fromRGB(8, 8, 14)
	Lighting.OutdoorAmbient = Color3.fromRGB(10, 11, 18)
end

return M
