-- VIEW CONTRACT  CombatFeedback.Create(regions) -> {HitNumber(n), Damaged(), Message(kind, text, hold?)}
-- Message kinds: Hint, Blocked, Shielded, Kill, RepeatKill (colors come from Theme.Colors[kind]).
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}

function View.Create(regions)
	local msg = Components.Label(regions.Bottom, {Name = "CombatMessage", Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, TextSize = 20,
		Font = Theme.Fonts.Heading, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.5, Visible = false})

	local vignette = Instance.new("Frame")
	vignette.Name = "DamageFlash"
	vignette.Size = UDim2.fromScale(1, 1)
	vignette.BackgroundColor3 = Theme.Colors.DamageFlash
	vignette.BackgroundTransparency = 1
	vignette.BorderSizePixel = 0
	vignette.Parent = regions.Overlay

	local view = {}
	local token = 0

	function view.Message(kind, text, hold)
		token += 1
		local mine = token
		msg.Text = text
		msg.TextColor3 = Theme.Colors[kind] or Theme.Colors.Info
		msg.Visible = true
		task.delay(hold or 1.6, function()
			if mine == token then msg.Visible = false end
		end)
	end

	function view.Damaged()
		vignette.BackgroundTransparency = 0.6
		TweenService:Create(vignette, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
	end

	function view.HitNumber(n)
		local l = Components.Label(regions.Toast, {Name = "HitNumber", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.random(-30, 30), 0.42, 0), Size = UDim2.fromOffset(120, 40), TextSize = 30,
			Font = Theme.Fonts.Display, TextColor3 = Theme.Colors.HitNumber, TextStrokeTransparency = 0.4,
			TextXAlignment = Enum.TextXAlignment.Center, Text = "-" .. n})
		TweenService:Create(l, TweenInfo.new(0.7), {Position = l.Position - UDim2.fromOffset(0, 50), TextTransparency = 1, TextStrokeTransparency = 1}):Play()
		task.delay(0.8, function() l:Destroy() end)
	end

	return view
end

return View
