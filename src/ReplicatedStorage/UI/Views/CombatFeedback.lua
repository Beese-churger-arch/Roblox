-- CombatFeedback.Create(regions) -> {HitNumber(n), Damaged(), Message(kind, text, hold?)}
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}
function View.Create(regions)
	local msg = Components.Panel(regions.Bottom, {
		Name = "CombatMessage", Size = UDim2.new(1, 0, 0, 31), LayoutOrder = 1,
		BackgroundColor3 = Theme.Colors.PanelRaised, BackgroundTransparency = 0.05, Visible = false,
	})
	local messageTone = Instance.new("UIGradient")
	messageTone.Color = ColorSequence.new(Color3.fromRGB(30, 49, 57), Theme.Colors.PanelRaised)
	messageTone.Rotation = 90
	messageTone.Parent = msg
	local outline = Instance.new("UIStroke")
	outline.Color = Theme.Colors.PanelEdge
	outline.Transparency = 0.25
	outline.Thickness = 1
	outline.Parent = msg
	local msgText = Components.Label(msg, {
		Name = "MessageText", Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -16, 1, 0),
		Font = Theme.Fonts.Heading, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.7,
	})

	local vignette = Instance.new("Frame")
	vignette.Name = "DamageFlash"
	vignette.Size = UDim2.fromScale(1, 1)
	vignette.BackgroundColor3 = Theme.Colors.DamageFlash
	vignette.BackgroundTransparency = 1
	vignette.BorderSizePixel = 0
	vignette.Parent = regions.Overlay
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.45, 1),
		NumberSequenceKeypoint.new(1, 0.15),
	})
	gradient.Parent = vignette

	local view = {}
	local messageToken = 0
	local fades = {} -- running fade tweens; a new message must cancel them or they would hide it
	function view.Message(kind, text, hold)
		messageToken += 1
		local mine = messageToken
		for _, t in ipairs(fades) do t:Cancel() end
		table.clear(fades)
		msgText.Text = text
		msgText.TextColor3 = Theme.Colors[kind] or Theme.Colors.Info
		msgText.TextTransparency = 0
		msg.Visible = true
		msg.BackgroundTransparency = 0.05
		task.delay(hold or 1.6, function()
			if mine ~= messageToken then return end
			local fadeBg = TweenService:Create(msg, TweenInfo.new(0.2), {BackgroundTransparency = 1})
			local fadeText = TweenService:Create(msgText, TweenInfo.new(0.2), {TextTransparency = 1})
			table.insert(fades, fadeBg)
			table.insert(fades, fadeText)
			fadeBg:Play()
			fadeText:Play()
			task.delay(0.22, function()
				if mine == messageToken then
					msg.Visible = false
					msgText.TextTransparency = 0
				end
			end)
		end)
	end

	function view.Damaged()
		vignette.BackgroundTransparency = 0.55
		TweenService:Create(vignette, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
	end

	function view.HitNumber(n)
		local label = Components.Label(regions.Toast, {
			Name = "HitNumber", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.random(-24, 24), 0.42, 0), Size = UDim2.fromOffset(132, 42),
			Font = Theme.Fonts.Display, TextSize = 28, TextColor3 = Theme.Colors.HitNumber,
			TextStrokeTransparency = 0.35, TextXAlignment = Enum.TextXAlignment.Center, Text = "−" .. tostring(n),
		})
		local tween = TweenService:Create(label, TweenInfo.new(0.72, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = label.Position - UDim2.fromOffset(0, 46), TextTransparency = 1, TextStrokeTransparency = 1,
		})
		tween:Play()
		task.delay(0.8, function() label:Destroy() end)
	end
	return view
end
return View
