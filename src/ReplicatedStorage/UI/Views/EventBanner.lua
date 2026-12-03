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
	local icons = {Warning = "!", Boss = "✦", Surge = "✧", Result = "✓", Escaped = "↗", Info = "•"}
	local view = {}
	local token = 0
	function view.Show(kind, text, hold, colorOverride)
		token += 1
		local mine = token
		local color = colorOverride or Theme.Colors[kind] or Theme.Colors.Info
		icon.Text = icons[kind] or "•"
		icon.TextColor3 = color
		label.Text = text
		label.TextColor3 = color
		accent.BackgroundColor3 = color
		root.Visible = true
		root.BackgroundTransparency = 0.04
		label.TextTransparency = 0
		TweenService:Create(root, TweenInfo.new(Theme.Motion.Fast), {BackgroundTransparency = 0.04}):Play()
		task.delay(hold or 4, function()
			if mine ~= token then return end
			local ti = TweenInfo.new(Theme.Motion.Banner)
			TweenService:Create(label, ti, {TextTransparency = 1}):Play()
			TweenService:Create(icon, ti, {TextTransparency = 1}):Play()
			TweenService:Create(root, ti, {BackgroundTransparency = 1}):Play()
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
