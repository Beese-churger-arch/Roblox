-- AbilityChip.Create(regions) -> {Set(state)}
-- state = {Name, Key, Remaining, Cooldown}: the stage ability, its key ("E", or "" on touch) and the seconds left on its cooldown.
-- Name is "" until the first stage is known. Visuals only: the controller owns the data and the input.
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}
function View.Create(regions)
	local chip = Components.Panel(regions.Bottom, {
		Name = "AbilityChip", Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 0,
		BackgroundColor3 = Theme.Colors.PanelRaised, BackgroundTransparency = 0.12, Visible = false, ClipsDescendants = true,
	})
	local outline = Instance.new("UIStroke")
	outline.Color = Theme.Colors.PanelEdge
	outline.Transparency = 0.4
	outline.Thickness = Theme.Stroke.Thin
	outline.Parent = chip
	local fill = Instance.new("Frame")
	fill.Name = "CooldownFill"
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Theme.Colors.RiftDeep
	fill.BackgroundTransparency = 0.55
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.Parent = chip
	local text = Components.Label(chip, {
		Name = "AbilityText", Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -16, 1, 0), ZIndex = 2,
		Font = Theme.Fonts.Heading, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local view = {}
	function view.Set(s)
		if s.Name == "" then
			chip.Visible = false
			return
		end
		chip.Visible = true
		local ready = s.Remaining <= 0.05
		local key = s.Key ~= "" and ("[" .. s.Key .. "]  ") or ""
		if ready then
			text.Text = key .. string.upper(s.Name) .. "  ·  READY"
			text.TextColor3 = Theme.Colors.Text
			fill.BackgroundTransparency = 0.45
			fill.Size = UDim2.new(1, 0, 1, 0)
		else
			text.Text = string.format("%s%s  ·  %.1fs", key, string.upper(s.Name), s.Remaining)
			text.TextColor3 = Theme.Colors.TextDim
			fill.BackgroundTransparency = 0.7
			fill.Size = UDim2.new(math.clamp(1 - s.Remaining / math.max(s.Cooldown, 0.01), 0, 1), 0, 1, 0)
		end
	end
	return view
end
return View
