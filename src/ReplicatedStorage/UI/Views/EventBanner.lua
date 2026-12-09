-- EventBanner.Create(regions) -> {Show(kind, text, hold?, colorOverride?)}
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}
function View.Create(regions)
	local root = Components.Panel(regions.Top, {
		Name = "EventBanner", Size = UDim2.new(1, 0, 0, 43), LayoutOrder = 2,
		BackgroundColor3 = Theme.Colors.PanelRaised, BackgroundTransparency = 0.04, Visible = false,
	})
	local bannerEdge = Instance.new("UIStroke")
	bannerEdge.Color = Theme.Colors.PanelEdge
	bannerEdge.Transparency = 0.48
	bannerEdge.Thickness = Theme.Stroke.Thin
	bannerEdge.Parent = root
	local bannerTone = Instance.new("UIGradient")
	bannerTone.Color = ColorSequence.new(Color3.fromRGB(30, 49, 57), Theme.Colors.PanelRaised)
	bannerTone.Rotation = 90
	bannerTone.Parent = root
	local accent = Instance.new("Frame")
	accent.Name = "EventAccent"
	accent.BorderSizePixel = 0
	accent.Position = UDim2.new(0, 0, 0, 7)
	accent.Size = UDim2.new(0, 3, 1, -14)
	accent.BackgroundColor3 = Theme.Colors.Rift
	accent.Parent = root
	Components.Corner(accent, UDim.new(0.5, 0))
	local icon = Components.Label(root, {
		Name = "EventIcon", Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0, 26, 1, 0),
		Font = Theme.Fonts.Display, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center,
	})
	local label = Components.Label(root, {
		Name = "EventText", Position = UDim2.new(0, 37, 0, 2), Size = UDim2.new(1, -47, 1, -4),
		Font = Theme.Fonts.Display, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd, TextStrokeTransparency = 0.7,
	})
	-- Only glyphs the Gotham fonts actually contain (the four-point stars U+2726/U+2727 render as empty boxes).
	local icons = {Warning = "!", Boss = "★", Surge = "☆", Result = "✓", Escaped = "↗", Info = "•"}
	local view = {}
	local token = 0
	local fades = {} -- running fade tweens; a new banner must cancel them or they would hide it

	local function stopFades()
		for _, t in ipairs(fades) do t:Cancel() end
		table.clear(fades)
	end

	function view.Show(kind, text, hold, colorOverride)
		token += 1
		local mine = token
		stopFades()
		local color = colorOverride or Theme.Colors[kind] or Theme.Colors.Info
		icon.Text = icons[kind] or "•"
		icon.TextColor3 = color
		label.Text = text
		label.TextColor3 = color
		accent.BackgroundColor3 = color
		icon.TextTransparency = 0
		label.TextTransparency = 0
		root.BackgroundTransparency = 0.04
		root.Visible = true
		task.delay(hold or 4, function()
			if mine ~= token then return end
			local ti = TweenInfo.new(Theme.Motion.Banner)
			for _, pair in ipairs({{label, {TextTransparency = 1}}, {icon, {TextTransparency = 1}}, {root, {BackgroundTransparency = 1}}}) do
				local t = TweenService:Create(pair[1], ti, pair[2])
				table.insert(fades, t)
				t:Play()
			end
			task.delay(Theme.Motion.Banner + 0.03, function()
				if mine == token then
					root.Visible = false
					label.TextTransparency = 0
					icon.TextTransparency = 0
					root.BackgroundTransparency = 0.04
				end
			end)
		end)
	end
	return view
end
return View
