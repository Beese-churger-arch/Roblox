local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local StarterGui = game:GetService("StarterGui")
local Config = require(RS:WaitForChild("Config"))
local Remotes = RS:WaitForChild("Remotes")
local BiteRemote = Remotes:WaitForChild("Bite")
local Feedback = Remotes:WaitForChild("CombatFeedback")
local player = Players.LocalPlayer

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local gui = Instance.new("ScreenGui")
gui.Name = "CombatUI"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local camera = workspace.CurrentCamera
local function resizeCombatUi()
	local width = camera and camera.ViewportSize.X or 1280
	uiScale.Scale = math.clamp(width / 560, 0.62, 1)
end
resizeCombatUi()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeCombatUi) end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

-- Health bar (sits just above the HUD panel)
local hpBg = Instance.new("Frame")
hpBg.AnchorPoint = Vector2.new(0.5, 1)
hpBg.Position = UDim2.new(0.5, 0, 1, -128)
hpBg.Size = UDim2.new(0, 460, 0, 18)
hpBg.BackgroundColor3 = Color3.fromRGB(35, 20, 24)
hpBg.BackgroundTransparency = 0.15
hpBg.Parent = gui
corner(hpBg, 9)

local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.new(1, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(255, 90, 100)
hpFill.Parent = hpBg
corner(hpFill, 9)

local hpText = Instance.new("TextLabel")
hpText.BackgroundTransparency = 1
hpText.Size = UDim2.new(1, 0, 1, 0)
hpText.Font = Enum.Font.GothamBold
hpText.TextSize = 12
hpText.TextColor3 = Color3.new(1, 1, 1)
hpText.Text = ""
hpText.Parent = hpBg

local function updateHealth(hum)
	local frac = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 0
	TweenService:Create(hpFill, TweenInfo.new(0.1), {Size = UDim2.new(frac, 0, 1, 0)}):Play()
	hpText.Text = string.format("%d / %d", math.ceil(hum.Health), math.ceil(hum.MaxHealth))
end

local function hookCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	updateHealth(hum)
	hum.HealthChanged:Connect(function() updateHealth(hum) end)
	hum:GetPropertyChangedSignal("MaxHealth"):Connect(function() updateHealth(hum) end)
end
player.CharacterAdded:Connect(hookCharacter)
if player.Character then task.spawn(hookCharacter, player.Character) end

-- Messages
local msg = Instance.new("TextLabel")
msg.AnchorPoint = Vector2.new(0.5, 1)
msg.Position = UDim2.new(0.5, 0, 1, -156)
msg.Size = UDim2.new(0.9, 0, 0, 34)
msg.BackgroundTransparency = 1
msg.Font = Enum.Font.GothamBold
msg.TextSize = 22
msg.TextColor3 = Color3.new(1, 1, 1)
msg.TextTransparency = 1
msg.TextStrokeTransparency = 1
msg.Text = ""
msg.Parent = gui

local msgToken = 0
local function showMessage(text, color)
	msgToken += 1
	local token = msgToken
	msg.Text = text
	msg.TextColor3 = color
	msg.TextTransparency = 0
	msg.TextStrokeTransparency = 0.5
	task.delay(1.6, function()
		if token == msgToken then
			TweenService:Create(msg, TweenInfo.new(0.5), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		end
	end)
end

-- Damage vignette
local vignette = Instance.new("Frame")
vignette.AnchorPoint = Vector2.new(0.5, 0.5)
vignette.Position = UDim2.new(0.5, 0, 0.5, 0)
vignette.Size = UDim2.new(1 / uiScale.Scale, 0, 1 / uiScale.Scale, 0)
vignette.BackgroundColor3 = Color3.fromRGB(255, 30, 40)
vignette.BackgroundTransparency = 1
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		vignette.Size = UDim2.new(1 / uiScale.Scale, 0, 1 / uiScale.Scale, 0)
	end)
end
vignette.BorderSizePixel = 0
vignette.Parent = gui

-- Floating hit number
local function hitNumber(n)
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.new(0.5, math.random(-30, 30), 0.42, 0)
	l.Size = UDim2.new(0, 120, 0, 40)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextSize = 32
	l.TextColor3 = Color3.fromRGB(255, 240, 150)
	l.TextStrokeTransparency = 0.4
	l.Text = "-" .. n
	l.Parent = gui
	TweenService:Create(l, TweenInfo.new(0.7), {Position = l.Position - UDim2.new(0, 0, 0, 50), TextTransparency = 1, TextStrokeTransparency = 1}):Play()
	task.delay(0.8, function() l:Destroy() end)
end

Feedback.OnClientEvent:Connect(function(kind, a, b, c)
	if kind == "Hit" then
		hitNumber(a)
	elseif kind == "Damaged" then
		vignette.BackgroundTransparency = 0.6
		TweenService:Create(vignette, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
	elseif kind == "Blocked" then
		showMessage("Too far apart to fight!", Color3.fromRGB(255, 170, 80))
	elseif kind == "Shielded" then
		showMessage("Target is protected!", Color3.fromRGB(140, 220, 255))
	elseif kind == "Kill" then
		if c then
			showMessage("DEVOURED " .. a .. "  (repeat kill: no XP)", Color3.fromRGB(190, 190, 190))
		else
			showMessage("DEVOURED " .. a .. "  +" .. b .. " XP", Color3.fromRGB(255, 220, 120))
		end
	end
end)

-- Bite input: F, click, or the on-screen button on mobile
local lastPress = 0
ContextActionService:BindAction("Bite", function(_, state)
	if state == Enum.UserInputState.Begin and os.clock() - lastPress > 0.25 then
		lastPress = os.clock()
		BiteRemote:FireServer()
	end
	return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.F, Enum.UserInputType.MouseButton1)
ContextActionService:SetTitle("Bite", "BITE")
ContextActionService:SetPosition("Bite", UDim2.new(1, -90, 1, -170))

local hint = Instance.new("TextLabel")
hint.AnchorPoint = Vector2.new(0.5, 0)
hint.Position = UDim2.new(0.5, 0, 0, 10)
hint.Size = UDim2.new(0, 400, 0, 24)
hint.BackgroundTransparency = 1
hint.Font = Enum.Font.Gotham
hint.TextSize = 16
hint.TextColor3 = Color3.fromRGB(200, 210, 225)
hint.Text = "Click or press F to bite"
hint.Parent = gui
task.delay(8, function()
	TweenService:Create(hint, TweenInfo.new(1), {TextTransparency = 1}):Play()
end)
