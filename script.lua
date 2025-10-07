-- ðŸŽ® Mod Menu v3 - Modern Mobile Edition
-- by Ady & ChatGPT

if game.CoreGui:FindFirstChild("ModMenuUI") then
	game.CoreGui.ModMenuUI:Destroy()
end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- Variabel utama
local boosted = false
local infJumpEnabled = false
local menuVisible = false
local savedSettings = {}
local originalTransparency = {}

-- Simpan setting awal
local function SaveSettings()
	savedSettings = {
		GlobalShadows = Lighting.GlobalShadows,
		Brightness = Lighting.Brightness,
		FogEnd = Lighting.FogEnd,
		Ambient = Lighting.Ambient,
		EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		QualityLevel = settings().Rendering.QualityLevel
	}
	for _, obj in pairs(workspace:GetDescendants()) do
		if (obj:IsA("Decal") or obj:IsA("Texture")) and not originalTransparency[obj] then
			originalTransparency[obj] = obj.Transparency
		end
	end
end

-- FPS Booster
local function BoostFPS()
	for _, obj in pairs(workspace:GetDescendants()) do
		pcall(function()
			if obj:IsA("BasePart") then
				obj.Material = Enum.Material.Plastic
				obj.Reflectance = 0
				obj.CastShadow = false
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 1
			end
		end)
	end

	Lighting.GlobalShadows = false
	Lighting.Brightness = 1
	Lighting.FogEnd = 9e9
	Lighting.Ambient = Color3.fromRGB(128,128,128)
	Lighting.EnvironmentDiffuseScale = 0
	Lighting.EnvironmentSpecularScale = 0
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end

-- Restore visual asli
local function RestoreSettings()
	for k,v in pairs(savedSettings) do
		if k ~= "QualityLevel" then
			pcall(function() Lighting[k] = v end)
		end
	end
	settings().Rendering.QualityLevel = savedSettings.QualityLevel
	for obj, value in pairs(originalTransparency) do
		if obj and obj.Parent then
			pcall(function() obj.Transparency = value end)
		end
	end
	for _, obj in pairs(workspace:GetDescendants()) do
		pcall(function()
			if obj:IsA("BasePart") then
				obj.CastShadow = true
			end
		end)
	end
end

-- Infinite Jump
UIS.JumpRequest:Connect(function()
	if infJumpEnabled then
		local char = player.Character
		if char and char:FindFirstChildOfClass("Humanoid") then
			pcall(function() char:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping) end)
		end
	end
end)

UIS.InputBegan:Connect(function(input)
	if infJumpEnabled and input.KeyCode == Enum.KeyCode.Space then
		task.spawn(function()
			while UIS:IsKeyDown(Enum.KeyCode.Space) and infJumpEnabled do
				local char = player.Character
				if char and char:FindFirstChild("HumanoidRootPart") then
					char.HumanoidRootPart.Velocity = Vector3.new(0, 50, 0)
				end
				task.wait(0.06)
			end
		end)
	end
end)

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "ModMenuUI"

-- Tombol gear ikon bulat
local openBtn = Instance.new("ImageButton", gui)
openBtn.Size = UDim2.new(0, 52, 0, 52)
openBtn.Position = UDim2.new(1, -75, 0, 70)
openBtn.BackgroundTransparency = 1
openBtn.Image = "rbxassetid://6034509993" -- ikon gear
openBtn.ImageColor3 = Color3.fromRGB(230, 230, 230)
openBtn.ScaleType = Enum.ScaleType.Fit
openBtn.Active = true
openBtn.Draggable = true

-- efek glow
local glow = Instance.new("ImageLabel", openBtn)
glow.Size = UDim2.new(1.6, 0, 1.6, 0)
glow.Position = UDim2.new(-0.3, 0, -0.3, 0)
glow.Image = "rbxassetid://5028857084"
glow.ImageColor3 = Color3.fromRGB(60, 255, 120)
glow.ImageTransparency = 0.8
glow.BackgroundTransparency = 1

local function highlight(active)
	if active then
		TweenService:Create(glow, TweenInfo.new(0.3), {ImageTransparency = 0.3}):Play()
		TweenService:Create(openBtn, TweenInfo.new(0.3), {ImageColor3 = Color3.fromRGB(60,255,120)}):Play()
	else
		TweenService:Create(glow, TweenInfo.new(0.3), {ImageTransparency = 0.8}):Play()
		TweenService:Create(openBtn, TweenInfo.new(0.3), {ImageColor3 = Color3.fromRGB(230,230,230)}):Play()
	end
end

-- Frame menu
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 220, 0, 140)
frame.Position = UDim2.new(1, -240, 0, 130)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Visible = false
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
frame.ClipsDescendants = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.new(0, 8, 0, 8)
title.BackgroundTransparency = 1
title.Text = "ðŸŽ® MOD MENU"
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextScaled = true
title.TextXAlignment = Enum.TextXAlignment.Left

local line = Instance.new("Frame", frame)
line.Size = UDim2.new(0.9, 0, 0, 2)
line.Position = UDim2.new(0.05, 0, 0, 40)
line.BackgroundColor3 = Color3.fromRGB(60,180,80)
line.BorderSizePixel = 0

-- Helper tombol
local function makeButton(text, y)
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(0.9, 0, 0, 38)
	btn.Position = UDim2.new(0.05, 0, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(200,60,60)
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.Text = text
	btn.BorderSizePixel = 0
	local corner = Instance.new("UICorner", btn)
	corner.CornerRadius = UDim.new(0, 10)
	return btn
end

-- Tombol FPS Booster
local fpsBtn = makeButton("ðŸŒ¿ FPS Booster [OFF]", 50)
fpsBtn.MouseButton1Click:Connect(function()
	boosted = not boosted
	if boosted then
		BoostFPS()
		fpsBtn.Text = "ðŸŒ¿ FPS Booster [ON]"
		TweenService:Create(fpsBtn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(40,180,80)}):Play()
	else
		RestoreSettings()
		fpsBtn.Text = "ðŸŒ¿ FPS Booster [OFF]"
		TweenService:Create(fpsBtn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(200,60,60)}):Play()
	end
end)

-- Tombol Infinite Jump
local jumpBtn = makeButton("ðŸš€ Infinite Jump [OFF]", 95)
jumpBtn.MouseButton1Click:Connect(function()
	infJumpEnabled = not infJumpEnabled
	if infJumpEnabled then
		jumpBtn.Text = "ðŸš€ Infinite Jump [ON]"
		TweenService:Create(jumpBtn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(40,180,80)}):Play()
	else
		jumpBtn.Text = "ðŸš€ Infinite Jump [OFF]"
		TweenService:Create(jumpBtn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(200,60,60)}):Play()
	end
end)

-- Tombol buka/tutup menu
openBtn.MouseButton1Click:Connect(function()
	menuVisible = not menuVisible
	if menuVisible then
		frame.Visible = true
		frame.Position = UDim2.new(1, -240, 0, 150)
		frame.BackgroundTransparency = 1
		TweenService:Create(frame, TweenInfo.new(0.3), {BackgroundTransparency = 0.15, Position = UDim2.new(1, -240, 0, 110)}):Play()
		highlight(true)
	else
		TweenService:Create(frame, TweenInfo.new(0.3), {BackgroundTransparency = 1, Position = UDim2.new(1, -240, 0, 150)}):Play()
		task.wait(0.3)
		frame.Visible = false
		highlight(false)
	end
end)

SaveSettings()
