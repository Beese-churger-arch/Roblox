-- HealthBar.Create(regions) -> {Set(current, max)}
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}
function View.Create(regions)
	local root = Components.Panel(regions.Bottom, {
		Name = "HealthBar", Size = UDim2.new(1, 0, 0, 23), LayoutOrder = 2,
		BackgroundColor3 = Theme.Colors.PanelRaised, BackgroundTransparency = 0.12,
	})
	local label = Components.Label(root, {
		Name = "HealthLabel", Position = UDim2.new(0, 10, 0, 1), Size = UDim2.new(0, 64, 1, -2),
		Font = Theme.Fonts.Display, TextSize = 10, TextColor3 = Theme.Colors.Health,
		Text = "VITALS",
	})
	local bar = Components.Bar(root, {
		Name = "HealthTrack", Position = UDim2.new(0, 70, 0, 5), Size = UDim2.new(1, -80, 0, 13),
		BackColor = Theme.Colors.HealthBack, FillColor = Theme.Colors.Health, TextSize = 9,
	})
	bar.Text.TextColor3 = Theme.Colors.Text
	local view = {}
	function view.Set(current, max)
		local fraction = max > 0 and current / max or 0
		local color = fraction < 0.25 and Theme.Colors.Warning or Theme.Colors.Health
		bar.Set(fraction, string.format("%d / %d", math.ceil(current), math.ceil(max)), color)
	end
	return view
end
return View
