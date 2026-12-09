-- BossBar.Create(regions) -> {Show(name, maxHealth, durationSeconds), SetHealth(current, max), SetTime(secondsLeft), Hide()}
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}
function View.Create(regions)
	local panel = Components.Panel(regions.Top, {
		Name = "BossBar", Size = UDim2.new(1, 0, 0, 78), LayoutOrder = 1,
		BackgroundColor3 = Theme.Colors.BossPanel, BackgroundTransparency = 0.04, Visible = false,
	})
	local edge = Instance.new("UIStroke")
	edge.Color = Theme.Colors.RiftDeep
	edge.Transparency = 0.22
	edge.Thickness = 1.2
	edge.Parent = panel
	local panelTone = Instance.new("UIGradient")
	panelTone.Color = ColorSequence.new(Color3.fromRGB(35, 34, 52), Theme.Colors.BossPanel)
	panelTone.Rotation = 90
	panelTone.Parent = panel
	local sigil = Instance.new("ImageLabel")
	sigil.Name = "BossSigil"
	sigil.Position = UDim2.new(0, 12, 0, 7)
	sigil.Size = UDim2.new(0, 26, 0, 24)
	sigil.BackgroundTransparency = 1
	sigil.BorderSizePixel = 0
	sigil.Image = "rbxassetid://75914878694376"
	sigil.ScaleType = Enum.ScaleType.Fit
	sigil.ImageColor3 = Color3.new(1, 1, 1)
	sigil.Parent = panel
	local name = Components.Label(panel, {
		Name = "BossName", Position = UDim2.new(0, 42, 0, 7), Size = UDim2.new(0.62, -42, 0, 24),
		Font = Theme.Fonts.Display, TextSize = 17, TextColor3 = Theme.Colors.Text, TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local timer = Components.Label(panel, {
		Name = "BossTimer", Position = UDim2.new(0.66, 0, 0, 7), Size = UDim2.new(0.34, -12, 0, 24),
		Font = Theme.Fonts.Heading, TextSize = 14, TextColor3 = Theme.Colors.Rift,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local bar = Components.Bar(panel, {
		Name = "BossHealth", Position = UDim2.new(0, 12, 0, 42), Size = UDim2.new(1, -24, 0, 22),
		BackColor = Theme.Colors.BossBack, FillColor = Theme.Colors.BossFill, TextSize = 12,
	})
	bar.Text.TextColor3 = Theme.Colors.Text
	local view = {}
	function view.Show(bossName, maxHealth, duration)
		name.Text = string.upper(bossName)
		bar.Set(1, string.format("%d / %d  ·  VITALITY", maxHealth, maxHealth))
		view.SetTime(duration)
		panel.Visible = true
		panel.BackgroundTransparency = 0.15
		TweenService:Create(panel, TweenInfo.new(Theme.Motion.Fast), {BackgroundTransparency = 0.04}):Play()
	end
	function view.SetHealth(current, max)
		local fraction = max > 0 and current / max or 0
		local fill = fraction < 0.25 and Theme.Colors.Warning or Theme.Colors.BossFill
		bar.Set(fraction, string.format("%d / %d  ·  VITALITY", math.ceil(current), math.ceil(max)), fill)
	end
	function view.SetTime(seconds)
		seconds = math.max(seconds, 0)
		timer.Text = string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds) % 60)
	end
	function view.Hide()
		panel.Visible = false
	end
	return view
end
return View
