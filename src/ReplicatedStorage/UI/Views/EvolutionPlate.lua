-- EvolutionPlate.Create(regions) -> {Set(state), Celebrate(info)}
-- Views only render supplied state; the controller owns game data and event connections.
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}

local function stroke(parent, color, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Transparency = transparency
	s.Thickness = thickness or 1
	s.Parent = parent
	return s
end

function View.Create(regions)
	local plate = Components.Panel(regions.Bottom, {
		Name = "EvolutionPlate", Size = UDim2.new(1, 0, 0, 104), LayoutOrder = 3,
		BackgroundColor3 = Theme.Colors.Panel, BackgroundTransparency = 0.04,
	})
	stroke(plate, Theme.Colors.PanelEdge, 0.28, 1)
	local plateTone = Instance.new("UIGradient")
	plateTone.Color = ColorSequence.new(Color3.fromRGB(25, 41, 49), Theme.Colors.Panel)
	plateTone.Rotation = 90
	plateTone.Parent = plate
	local accent = Instance.new("Frame")
	accent.Name = "RiftEdge"
	accent.BorderSizePixel = 0
	accent.BackgroundColor3 = Theme.Colors.RiftDeep
	accent.Position = UDim2.new(0, 0, 0, 13)
	accent.Size = UDim2.new(0, 3, 0, 38)
	accent.Parent = plate
	Components.Corner(accent, UDim.new(0.5, 0))

	local eyebrow = Components.Label(plate, {
		Name = "StageIndex", Position = UDim2.new(0, 16, 0, 7), Size = UDim2.new(0, 92, 0, 14),
		Font = Theme.Fonts.Body, TextSize = 12, TextColor3 = Theme.Colors.TextMuted, Text = "FORM 01",
	})
	local stage = Components.Label(plate, {
		Name = "Stage", Position = UDim2.new(0, 15, 0, 20), Size = UDim2.new(0.43, 0, 0, 32),
		Font = Theme.Fonts.Display, TextSize = 25, TextColor3 = Theme.Colors.Text, Text = "SPARK",
	})
	local rift = Instance.new("ImageLabel")
	rift.Name = "RiftMark"
	rift.AnchorPoint = Vector2.new(1, 0)
	rift.Position = UDim2.new(1, -12, 0, 8)
	rift.Size = UDim2.new(0, 38, 0, 32)
	rift.BackgroundTransparency = 1
	rift.BorderSizePixel = 0
	rift.Image = "rbxassetid://75914878694376"
	rift.ScaleType = Enum.ScaleType.Fit
	rift.ImageColor3 = Color3.new(1, 1, 1)
	rift.Parent = plate
	local mutation = Components.Label(plate, {
		Name = "Mutation", Position = UDim2.new(0.44, 0, 0, 15), Size = UDim2.new(0.48, -12, 0, 22),
		Font = Theme.Fonts.Heading, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Theme.Colors.MutationOff, Text = "UNMUTATED",
	})
	local bar = Components.Bar(plate, {
		Name = "XPBar", Position = UDim2.new(0, 15, 0, 55), Size = UDim2.new(1, -30, 0, 20),
		BackColor = Theme.Colors.XPBack, FillColor = Theme.Colors.RiftDeep, TextSize = 12,
	})
	bar.Fill.Name = "RiftFill"
	local segments = Instance.new("Frame")
	segments.Name = "GrowthSegments"
	segments.BackgroundTransparency = 1
	segments.Size = UDim2.new(1, 0, 1, 0)
	segments.ZIndex = bar.Root.ZIndex + 2
	segments.Parent = bar.Root
	for i = 1, 7 do
		local divider = Instance.new("Frame")
		divider.Name = "SegmentDivider" .. i
		divider.BorderSizePixel = 0
		divider.BackgroundColor3 = Theme.Colors.Panel
		divider.BackgroundTransparency = 0.3
		divider.Size = UDim2.new(0, 2, 1, 0)
		divider.Position = UDim2.new(i / 8, -1, 0, 0)
		divider.ZIndex = segments.ZIndex
		divider.Parent = segments
	end
	bar.Text.ZIndex = segments.ZIndex + 1 -- keep the XP numbers readable above the dividers

	local chips = Instance.new("Frame")
	chips.Name = "StatusChips"
	chips.BackgroundTransparency = 1
	chips.Position = UDim2.new(0, 14, 0, 79)
	chips.Size = UDim2.new(1, -28, 0, 18)
	chips.Parent = plate
	local chipLayout = Instance.new("UIListLayout")
	chipLayout.FillDirection = Enum.FillDirection.Horizontal
	chipLayout.SortOrder = Enum.SortOrder.LayoutOrder
	chipLayout.Padding = UDim.new(0, 7)
	chipLayout.Parent = chips

	local affinityChip = Components.Label(chips, {
		Name = "Affinity", LayoutOrder = 1, Size = UDim2.new(0.62, -4, 1, 0),
		Font = Theme.Fonts.Body, TextSize = 12, TextColor3 = Theme.Colors.TextDim, TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local mutationChip = Components.Label(chips, {
		Name = "MutationStatus", LayoutOrder = 2, Size = UDim2.new(0.38, -4, 1, 0),
		Font = Theme.Fonts.Body, TextSize = 12, TextColor3 = Theme.Colors.MutationOff,
		TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local toast = Components.Panel(regions.Toast, {
		Name = "EvolveToastPanel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.36, 0),
		Size = UDim2.new(0.9, 0, 0, 78), BackgroundColor3 = Theme.Colors.PanelRaised, BackgroundTransparency = 0.05,
	})
	stroke(toast, Theme.Colors.RiftDeep, 0.2, 1.5)
	local toastLimit = Instance.new("UISizeConstraint") -- 0.9 of a desktop screen is far too wide
	toastLimit.MaxSize = Vector2.new(560, 200)
	toastLimit.Parent = toast
	local toastTitle = Components.Label(toast, {
		Name = "EvolveToast", Position = UDim2.new(0, 10, 0, 7), Size = UDim2.new(1, -20, 0, 36),
		TextSize = 25, Font = Theme.Fonts.Display, TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Theme.Colors.Rift, TextTransparency = 1, TextStrokeTransparency = 1,
	})
	local toastSub = Components.Label(toast, {
		Name = "MutationToast", Position = UDim2.new(0, 10, 0, 43), Size = UDim2.new(1, -20, 0, 22),
		TextSize = 13, Font = Theme.Fonts.Heading, TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Theme.Colors.MutationOn, TextTransparency = 1, TextStrokeTransparency = 1,
	})
	toast.Visible = false
	local token = 0

	local view = {}
	function view.Set(s)
		eyebrow.Text = string.format("FORM %02d", s.Stage)
		stage.Text = string.upper(s.StageName)
		stage.TextColor3 = Theme.Colors.Text
		bar.Set(s.Fraction, s.IsMax and "MAX EVOLUTION" or string.format("%d / %d XP", s.XP, s.NextXP), s.StageColor)
		if s.Mutation ~= "" then
			mutation.Text = "RIFT MUTATION"
			mutation.TextColor3 = Theme.Colors.MutationOn
			mutationChip.Text = string.upper(s.Mutation)
			mutationChip.TextColor3 = Theme.Colors.MutationOn
		else
			mutation.Text = "UNMUTATED"
			mutation.TextColor3 = Theme.Colors.TextMuted
			mutationChip.Text = "NO MUTATION"
			mutationChip.TextColor3 = Theme.Colors.MutationOff
		end
		if s.Affinity ~= "" then
			affinityChip.Text = string.upper(s.AffinityName) .. "  ·  " .. s.AffinityBonusText
			affinityChip.TextColor3 = s.AffinityColor
		else
			affinityChip.Text = "NO BIOME AFFINITY"
			affinityChip.TextColor3 = Theme.Colors.TextDim
		end
	end

	function view.Celebrate(info)
		token += 1
		local mine = token
		toast.Visible = true
		toastTitle.Text = "FORM SHIFT  /  " .. string.upper(info.StageName)
		toastTitle.TextColor3 = info.StageColor
		toastTitle.TextTransparency = 0
		toastTitle.TextStrokeTransparency = 0.55
		toastSub.Text = info.Mutation ~= "" and ("RIFT AWAKENED  ·  " .. string.upper(info.Mutation)) or "A NEW FORM TAKES SHAPE"
		toastSub.TextTransparency = 0
		toastSub.TextStrokeTransparency = 1
		toast.Size = UDim2.new(0.9, 0, 0, 62)
		TweenService:Create(toast, TweenInfo.new(Theme.Motion.Celebrate, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0.9, 0, 0, 78)}):Play()
		task.delay(2.6, function()
			if mine ~= token then return end
			local fade = TweenInfo.new(Theme.Motion.Toast)
			TweenService:Create(toastTitle, fade, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
			TweenService:Create(toastSub, fade, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
			task.delay(Theme.Motion.Toast, function()
				if mine == token then toast.Visible = false end
			end)
		end)
	end

	return view
end

return View
