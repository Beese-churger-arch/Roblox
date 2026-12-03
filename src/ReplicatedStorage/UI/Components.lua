-- Small UI builders that read Theme. Views use these; either side may extend them.
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Theme)

local Components = {}

-- radius: a number (pixels) or a UDim
function Components.Corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = typeof(radius) == "UDim" and radius or UDim.new(0, radius or Theme.Corner)
	c.Parent = parent
	return c
end

function Components.Label(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Theme.Fonts.Heading
	l.TextColor3 = Theme.Colors.Text
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = ""
	for k, v in pairs(props or {}) do l[k] = v end
	l.Parent = parent
	return l
end

function Components.Panel(parent, props)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Theme.Colors.Panel
	f.BackgroundTransparency = Theme.PanelTransparency
	f.BorderSizePixel = 0
	for k, v in pairs(props or {}) do f[k] = v end
	f.Parent = parent
	Components.Corner(f)
	return f
end

-- Horizontal bar. props: Name, Size, Position, LayoutOrder, BackColor, FillColor, TextSize.
-- Returns {Root, Fill, Text, Set(fraction, labelText?, fillColor?)}
function Components.Bar(parent, props)
	props = props or {}
	local back = Instance.new("Frame")
	back.Name = props.Name or "Bar"
	back.BackgroundColor3 = props.BackColor or Theme.Colors.XPBack
	back.BorderSizePixel = 0
	back.Size = props.Size or UDim2.new(1, 0, 0, 20)
	back.Position = props.Position or UDim2.new()
	back.LayoutOrder = props.LayoutOrder or 0
	back.Parent = parent
	Components.Corner(back, UDim.new(0.5, 0))

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = props.FillColor or Theme.Colors.Text
	fill.BorderSizePixel = 0
	fill.Parent = back
	Components.Corner(fill, UDim.new(0.5, 0))

	local text = Components.Label(back, {Name = "Text", Size = UDim2.new(1, 0, 1, 0), TextSize = props.TextSize or 13,
		TextXAlignment = Enum.TextXAlignment.Center})

	local bar = {Root = back, Fill = fill, Text = text}
	function bar.Set(fraction, labelText, fillColor)
		TweenService:Create(fill, TweenInfo.new(Theme.Motion.Fast), {Size = UDim2.new(math.clamp(fraction, 0, 1), 0, 1, 0)}):Play()
		if labelText then text.Text = labelText end
		if fillColor then fill.BackgroundColor3 = fillColor end
	end
	return bar
end

return Components
