-- VIEW CONTRACT  EventBanner.Create(regions) -> {Show(kind, text, hold?, colorOverride?)}
-- One shared presenter for every world event message. Kinds: Warning, Boss, Surge, Result, Escaped, Info.
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent.Theme)
local Components = require(script.Parent.Parent.Components)

local View = {}

function View.Create(regions)
	local label = Components.Label(regions.Top, {Name = "EventBanner", Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 2, TextSize = 26,
		Font = Theme.Fonts.Display, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, Visible = false})
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MaxTextSize = 26
	constraint.Parent = label

	local view = {}
	local token = 0
	function view.Show(kind, text, hold, colorOverride)
		token += 1
		local mine = token
		label.Text = text
		label.TextColor3 = colorOverride or Theme.Colors[kind] or Theme.Colors.Info
		label.TextTransparency = 0
		label.TextStrokeTransparency = 0.4
		label.Visible = true
		task.delay(hold or 4, function()
			if mine ~= token then return end
			local t = TweenService:Create(label, TweenInfo.new(Theme.Motion.Banner), {TextTransparency = 1, TextStrokeTransparency = 1})
			t:Play()
			t.Completed:Connect(function()
				if mine == token then label.Visible = false end
			end)
		end)
	end
	return view
end

return View
