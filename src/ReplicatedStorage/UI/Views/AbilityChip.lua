-- AbilityChip.Create(regions) -> {Set(state)}
-- state = {Name, Key, Remaining, Cooldown}: the stage ability, its key ("E", or "" on touch) and the seconds left on its cooldown.
-- Name is "" until the first stage is known. Visuals only: the controller owns the data and the input.
-- Sits in regions.Vitals, right of the HealthBar (half the row, 20 design px tall).
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)
local AbilityIcons = require(script.Parent.Parent.AbilityIcons)

local View = {}
function View.Create(regions)
	local chip = Components.Panel(regions.Vitals, {
		Name = "AbilityChip", Size = UDim2.new(0.5, -3, 1, 0), LayoutOrder = 2,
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
	Components.Corner(fill) -- ClipsDescendants clips to the rectangle, not the rounded corners
	local iconBox = Instance.new("Frame") -- holds the ability icon (14 design px square), redrawn when the ability changes
	iconBox.Name = "Icon"
	iconBox.BackgroundTransparency = 1
	iconBox.AnchorPoint = Vector2.new(0, 0.5)
	iconBox.Position = UDim2.new(0, 7, 0.5, 0)
	iconBox.Size = UDim2.new(0, AbilityIcons.Size, 0, AbilityIcons.Size)
	iconBox.ZIndex = 2
	iconBox.Parent = chip
	local icon, iconName
	local text = Components.Label(chip, {
		Name = "AbilityText", Position = UDim2.new(0, 26, 0, 0), Size = UDim2.new(1, -32, 1, 0), ZIndex = 2,
		Font = Theme.Fonts.Heading, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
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
		local tint = ready and Theme.Colors.Text or Theme.Colors.TextDim
		if s.Name ~= iconName then
			iconName = s.Name
			iconBox:SetAttribute("Ability", s.Name) -- which ability the drawn icon is for (read by tests)
			iconBox:ClearAllChildren()
			icon = AbilityIcons.Draw(iconBox, s.Name, tint)
		end
		if icon then icon.SetColor(tint) end
		local key = s.Key ~= "" and ("[" .. s.Key .. "] ") or ""
		if ready then
			text.Text = key .. string.upper(s.Name) .. " · READY"
			text.TextColor3 = Theme.Colors.Text
			fill.BackgroundTransparency = 0.45
			fill.Size = UDim2.new(1, 0, 1, 0)
		else
			text.Text = string.format("%s%s · %.1fs", key, string.upper(s.Name), s.Remaining)
			text.TextColor3 = Theme.Colors.TextDim
			fill.BackgroundTransparency = 0.7
			fill.Size = UDim2.new(math.clamp(1 - s.Remaining / math.max(s.Cooldown, 0.01), 0, 1), 0, 1, 0)
		end
	end
	return view
end
return View
