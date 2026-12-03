-- VIEW CONTRACT  HealthBar.Create(regions) -> {Set(current, max)}
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}

function View.Create(regions)
	local bar = Components.Bar(regions.Bottom, {Name = "HealthBar", Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 2,
		BackColor = Theme.Colors.HealthBack, FillColor = Theme.Colors.Health, TextSize = 12})
	local view = {}
	function view.Set(current, max)
		bar.Set(max > 0 and current / max or 0, string.format("%d / %d", math.ceil(current), math.ceil(max)))
	end
	return view
end

return View
