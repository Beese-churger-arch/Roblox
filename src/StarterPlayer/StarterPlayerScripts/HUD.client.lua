local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(RS:WaitForChild("Config"))
local EvolveNotice = RS:WaitForChild("Remotes"):WaitForChild("EvolveNotice")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "PrimalHUD"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local camera = workspace.CurrentCamera
local function resizeHud()
	local width = camera and camera.ViewportSize.X or 1280
	uiScale.Scale = math.clamp(width / 560, 0.62, 1)
end
resizeHud()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeHud) end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function text(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextXAlignment = Enum.TextXAlignment.Left
	for k, v in pairs(props) do l[k] = v end
	l.Parent = parent
	return l
end

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -24)
panel.Size = UDim2.new(0, 460, 0, 96)
panel.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
panel.BackgroundTransparency = 0.2
panel.Parent = gui
corner(panel, 12)

local stageLabel = text(panel, {Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(0.5, 0, 0, 30), TextSize = 24, Text = "SPARK"})
local mutLabel = text(panel, {Position = UDim2.new(0.4, 0, 0, 6), Size = UDim2.new(0.6, -14, 0, 30), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, Text = ""})

local barBg = Instance.new("Frame")
barBg.Position = UDim2.new(0, 14, 0, 42)
barBg.Size = UDim2.new(1, -28, 0, 20)
barBg.BackgroundColor3 = Color3.fromRGB(35, 42, 55)
barBg.Parent = panel
corner(barBg, 10)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(120, 255, 210)
fill.Parent = barBg
corner(fill, 10)

local xpText = text(barBg, {Size = UDim2.new(1, 0, 1, 0), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Text = ""})
local affLabel = text(panel, {Position = UDim2.new(0, 14, 0, 68), Size = UDim2.new(1, -28, 0, 20), TextSize = 13, TextColor3 = Color3.fromRGB(190, 200, 215), Font = Enum.Font.Gotham, Text = ""})

local function bonusText(bonus)
	local parts = {}
	if bonus.Bite then table.insert(parts, string.format("+%d%% bite", bonus.Bite * 100)) end
	if bonus.Defense then table.insert(parts, string.format("+%d%% defense", bonus.Defense * 100)) end
	if bonus.Speed then table.insert(parts, string.format("+%d%% speed", bonus.Speed * 100)) end
	return table.concat(parts, ", ")
end

local function refresh()
	local stage = player:GetAttribute("Stage") or 1
	local xp = player:GetAttribute("XP") or 0
	local base = player:GetAttribute("StageXP") or 0
	local nextXP = player:GetAttribute("NextXP") or base
	local mut = player:GetAttribute("Mutation") or ""
	local aff = player:GetAttribute("Affinity") or ""

	stageLabel.Text = string.upper(player:GetAttribute("StageName") or "SPARK")
	local color = Config.Stages[stage].Color
	fill.BackgroundColor3 = color

	local atMax = nextXP <= base
	local frac = atMax and 1 or math.clamp((xp - base) / (nextXP - base), 0, 1)
	TweenService:Create(fill, TweenInfo.new(0.15), {Size = UDim2.new(frac, 0, 1, 0)}):Play()
	xpText.Text = atMax and "MAX EVOLUTION" or string.format("%d / %d XP", xp, nextXP)

	mutLabel.Text = mut ~= "" and ("MUTATION: " .. string.upper(mut)) or "No mutation yet"
	mutLabel.TextColor3 = mut ~= "" and Color3.fromRGB(255, 220, 120) or Color3.fromRGB(150, 160, 175)

	local biome = aff ~= "" and Config.Biomes[aff]
	if biome then
		affLabel.Text = "Affinity: " .. biome.DisplayName .. "  (" .. bonusText(biome.Bonus) .. ")"
		affLabel.TextColor3 = biome.Color
	else
		affLabel.Text = "Affinity: none yet - gather orbs in a biome zone"
		affLabel.TextColor3 = Color3.fromRGB(190, 200, 215)
	end

	player.CameraMinZoomDistance = 10 + stage * 3
	player.CameraMaxZoomDistance = 40 + stage * 14
end

player.AttributeChanged:Connect(refresh)
refresh()

-- Evolution toast
local toast = text(gui, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.16, 0), Size = UDim2.new(0.9, 0, 0, 60),
	TextSize = 46, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, Text = ""})
toast.TextStrokeTransparency = 1
local toast2 = text(gui, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.16, 62), Size = UDim2.new(0.9, 0, 0, 40),
	TextSize = 28, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(255, 220, 120)})
toast2.TextStrokeTransparency = 1

EvolveNotice.OnClientEvent:Connect(function(stage, name, mutation)
	toast.Text = "EVOLVED: " .. string.upper(name)
	toast.TextColor3 = Config.Stages[stage].Color
	toast.TextTransparency = 0
	toast.TextStrokeTransparency = 0.4
	if mutation ~= "" then
		toast2.Text = "MUTATION: " .. string.upper(mutation) .. "!"
		toast2.TextTransparency = 0
		toast2.TextStrokeTransparency = 0.4
	end
	task.delay(3, function()
		TweenService:Create(toast, TweenInfo.new(0.8), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		TweenService:Create(toast2, TweenInfo.new(0.8), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
	end)
end)
