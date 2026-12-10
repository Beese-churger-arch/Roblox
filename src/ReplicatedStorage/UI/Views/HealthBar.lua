-- HealthBar.Create(regions) -> {Set(current, max)}
-- Keep the text label directly under HealthBar; tests and preview tools read this stable path.
-- HealthBar sits in regions.Vitals (the row inside Bottom), left of the AbilityChip.
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}
function View.Create(regions)
	local bar = Components.Bar(regions.Vitals, {
		Name = "HealthBar", Size = UDim2.new(0.5, -3, 1, 0), LayoutOrder = 1,
		BackColor = Theme.Colors.HealthBack, FillColor = Theme.Colors.Health, TextSize = 12,
	})
	local edge = Instance.new("UIStroke")
	edge.Color = Theme.Colors.PanelEdge
	edge.Transparency = 0.55
	edge.Thickness = Theme.Stroke.Thin
	edge.Parent = bar.Root
	bar.Text.Name = "Text"
	bar.Text.Font = Theme.Fonts.Heading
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
