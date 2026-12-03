-- VIEW CONTRACT  BossBar.Create(regions) -> {Show(name, maxHealth, durationSeconds), SetHealth(current, max), SetTime(secondsLeft), Hide()}
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}

function View.Create(regions)
	local panel = Components.Panel(regions.Top, {Name = "BossBar", Size = UDim2.new(1, 0, 0, 70), LayoutOrder = 1,
		BackgroundColor3 = Theme.Colors.BossPanel, Visible = false})
	local name = Components.Label(panel, {Name = "BossName", Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(0.6, 0, 0, 26), TextSize = 20,
		Font = Theme.Fonts.Display, TextColor3 = Theme.Colors.BossFill})
	local timer = Components.Label(panel, {Name = "BossTimer", Position = UDim2.new(0.6, 0, 0, 6), Size = UDim2.new(0.4, -14, 0, 26), TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.Colors.TextDim})
	local bar = Components.Bar(panel, {Name = "BossHealth", Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 22),
		BackColor = Theme.Colors.BossBack, FillColor = Theme.Colors.BossFill, TextColor = Color3.new(0, 0, 0)})
	bar.Text.TextColor3 = Color3.new(0, 0, 0)

	local view = {}
	function view.Show(bossName, maxHealth, duration)
		name.Text = string.upper(bossName)
		bar.Set(1, string.format("%d / %d", maxHealth, maxHealth))
		view.SetTime(duration)
		panel.Visible = true
	end
	function view.SetHealth(current, max)
		bar.Set(max > 0 and current / max or 0, string.format("%d / %d", math.ceil(current), math.ceil(max)))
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
