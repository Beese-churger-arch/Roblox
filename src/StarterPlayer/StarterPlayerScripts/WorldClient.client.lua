local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local WorldEvent = RS:WaitForChild("Remotes"):WaitForChild("WorldEvent")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "WorldUI"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local camera = workspace.CurrentCamera
local function resizeWorldUi()
	local width = camera and camera.ViewportSize.X or 1280
	uiScale.Scale = math.clamp(width / 700, 0.5, 1)
end
resizeWorldUi()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeWorldUi) end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function label(props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.4
	for k, v in pairs(props) do l[k] = v end
	l.Parent = gui
	return l
end

-- Banner (countdowns, surges, results)
local banner = label({AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 96), Size = UDim2.new(0.92, 0, 0, 44), TextSize = 30, Text = "", TextTransparency = 1, TextStrokeTransparency = 1})
local bannerToken = 0
local function showBanner(text, color, hold)
	bannerToken += 1
	local token = bannerToken
	banner.Text = text
	banner.TextColor3 = color
	banner.TextTransparency = 0
	banner.TextStrokeTransparency = 0.4
	task.delay(hold, function()
		if token == bannerToken then
			TweenService:Create(banner, TweenInfo.new(0.6), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		end
	end)
end

-- Boss bar
local bar = Instance.new("Frame")
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.new(0.5, 0, 0, 10)
bar.Size = UDim2.new(0.86, 0, 0, 70)
bar.BackgroundColor3 = Color3.fromRGB(14, 10, 18)
bar.BackgroundTransparency = 0.2
bar.Visible = false
bar.Parent = gui
corner(bar, 12)

local nameLabel = Instance.new("TextLabel")
nameLabel.BackgroundTransparency = 1
nameLabel.Position = UDim2.new(0, 14, 0, 6)
nameLabel.Size = UDim2.new(0.6, 0, 0, 26)
nameLabel.Font = Enum.Font.GothamBlack
nameLabel.TextSize = 20
nameLabel.TextColor3 = Color3.fromRGB(150, 255, 90)
nameLabel.TextXAlignment = Enum.TextXAlignment.Left
nameLabel.Text = ""
nameLabel.Parent = bar

local timerLabel = Instance.new("TextLabel")
timerLabel.BackgroundTransparency = 1
timerLabel.Position = UDim2.new(0.6, 0, 0, 6)
timerLabel.Size = UDim2.new(0.4, -14, 0, 26)
timerLabel.Font = Enum.Font.GothamBold
timerLabel.TextSize = 16
timerLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
timerLabel.TextXAlignment = Enum.TextXAlignment.Right
timerLabel.Text = ""
timerLabel.Parent = bar

local hpBg = Instance.new("Frame")
hpBg.Position = UDim2.new(0, 14, 0, 38)
hpBg.Size = UDim2.new(1, -28, 0, 22)
hpBg.BackgroundColor3 = Color3.fromRGB(40, 30, 46)
hpBg.Parent = bar
corner(hpBg, 11)

local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.new(1, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(150, 255, 90)
hpFill.Parent = hpBg
corner(hpFill, 11)

local hpText = Instance.new("TextLabel")
hpText.BackgroundTransparency = 1
hpText.Size = UDim2.new(1, 0, 1, 0)
hpText.Font = Enum.Font.GothamBold
hpText.TextSize = 13
hpText.TextColor3 = Color3.new(0, 0, 0)
hpText.Text = ""
hpText.Parent = hpBg

local warnToken, bossToken = 0, 0

local function setHealth(cur, max)
	local frac = max > 0 and math.clamp(cur / max, 0, 1) or 0
	TweenService:Create(hpFill, TweenInfo.new(0.2), {Size = UDim2.new(frac, 0, 1, 0)}):Play()
	hpText.Text = string.format("%d / %d", math.ceil(cur), math.ceil(max))
end

WorldEvent.OnClientEvent:Connect(function(kind, a, b, c)
	if kind == "Banner" then
		showBanner(a, b, c or 6)
	elseif kind == "Warning" then
		warnToken += 1
		local token = warnToken
		task.spawn(function()
			for s = a, 1, -1 do
				if token ~= warnToken then return end
				showBanner(string.upper(b) .. " AWAKENS IN " .. s .. "s", Color3.fromRGB(255, 90, 90), 1.3)
				task.wait(1)
			end
		end)
	elseif kind == "Spawn" then
		warnToken += 1
		bossToken += 1
		local token = bossToken
		nameLabel.Text = string.upper(a)
		setHealth(b, b)
		bar.Visible = true
		showBanner(string.upper(a) .. " HAS AWAKENED!", Color3.fromRGB(150, 255, 90), 3)
		local endsAt = os.clock() + c
		task.spawn(function()
			while token == bossToken and bar.Visible do
				timerLabel.Text = string.format("%d:%02d", math.floor(math.max(endsAt - os.clock(), 0) / 60), math.floor(math.max(endsAt - os.clock(), 0)) % 60)
				task.wait(0.25)
			end
		end)
	elseif kind == "Health" then
		setHealth(a, b)
	elseif kind == "End" then
		bossToken += 1
		bar.Visible = false
		if a == "Defeated" then
			showBanner("THE BOSS FALLS!  +" .. b .. " XP  (" .. c .. "% of the damage)", Color3.fromRGB(255, 220, 120), 5)
		else
			showBanner("THE BOSS ESCAPED...  +" .. b .. " XP", Color3.fromRGB(200, 200, 210), 5)
		end
	end
end)
