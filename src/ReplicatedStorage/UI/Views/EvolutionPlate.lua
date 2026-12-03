-- VIEW CONTRACT  EvolutionPlate.Create(regions) -> {Set(state), Celebrate(info)}
-- state: {Stage, StageName, StageColor, XP, StageXP, NextXP, Fraction, IsMax, Mutation, Affinity, AffinityName, AffinityColor, AffinityBonusText}
-- info (evolved): {Stage, StageName, StageColor, Mutation}  (Mutation is "" unless one was just gained)
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}

function View.Create(regions)
	local plate = Components.Panel(regions.Bottom, {Name = "EvolutionPlate", Size = UDim2.new(1, 0, 0, 96), LayoutOrder = 3})
	local stage = Components.Label(plate, {Name = "Stage", Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(0.5, 0, 0, 30), TextSize = 24})
	local mutation = Components.Label(plate, {Name = "Mutation", Position = UDim2.new(0.4, 0, 0, 6), Size = UDim2.new(0.6, -14, 0, 30), TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Right})
	local bar = Components.Bar(plate, {Name = "XPBar", Position = UDim2.new(0, 14, 0, 42), Size = UDim2.new(1, -28, 0, 20)})
	local affinity = Components.Label(plate, {Name = "Affinity", Position = UDim2.new(0, 14, 0, 68), Size = UDim2.new(1, -28, 0, 20), TextSize = 13,
		Font = Theme.Fonts.Body, TextColor3 = Theme.Colors.TextDim})

	local toast = Components.Label(regions.Toast, {Name = "EvolveToast", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.16, 0),
		Size = UDim2.new(0.9, 0, 0, 60), TextSize = 40, Font = Theme.Fonts.Display, TextXAlignment = Enum.TextXAlignment.Center,
		TextTransparency = 1, TextStrokeTransparency = 1})
	local toast2 = Components.Label(regions.Toast, {Name = "MutationToast", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.16, 62),
		Size = UDim2.new(0.9, 0, 0, 40), TextSize = 26, Font = Theme.Fonts.Display, TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Theme.Colors.MutationOn, TextTransparency = 1, TextStrokeTransparency = 1})
	for _, t in ipairs({toast, toast2}) do
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = t.TextSize
		c.Parent = t
	end

	local view = {}

	function view.Set(s)
		stage.Text = string.upper(s.StageName)
		bar.Set(s.Fraction, s.IsMax and "MAX EVOLUTION" or string.format("%d / %d XP", s.XP, s.NextXP), s.StageColor)
		if s.Mutation ~= "" then
			mutation.Text = "MUTATION: " .. string.upper(s.Mutation)
			mutation.TextColor3 = Theme.Colors.MutationOn
		else
			mutation.Text = "No mutation yet"
			mutation.TextColor3 = Theme.Colors.MutationOff
		end
		if s.Affinity ~= "" then
			affinity.Text = "Affinity: " .. s.AffinityName .. "  (" .. s.AffinityBonusText .. ")"
			affinity.TextColor3 = s.AffinityColor
		else
			affinity.Text = "Affinity: none yet - gather orbs in a biome zone"
			affinity.TextColor3 = Theme.Colors.TextDim
		end
	end

	local token = 0
	function view.Celebrate(info)
		token += 1
		local mine = token
		toast.Text = "EVOLVED: " .. string.upper(info.StageName)
		toast.TextColor3 = info.StageColor
		toast.TextTransparency = 0
		toast.TextStrokeTransparency = 0.4
		if info.Mutation ~= "" then
			toast2.Text = "MUTATION: " .. string.upper(info.Mutation) .. "!"
			toast2.TextTransparency = 0
			toast2.TextStrokeTransparency = 0.4
		end
		task.delay(3, function()
			if mine ~= token then return end
			local ti = TweenInfo.new(Theme.Motion.Toast)
			TweenService:Create(toast, ti, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
			TweenService:Create(toast2, ti, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		end)
	end

	return view
end

return View
