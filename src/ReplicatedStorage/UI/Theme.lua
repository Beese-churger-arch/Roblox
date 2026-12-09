-- PRIMAL SHIFT visual tokens. Keep public keys stable; views and shared components consume these values.
local Theme = {}

Theme.Fonts = {
	Display = Enum.Font.GothamBlack,
	Heading = Enum.Font.GothamBold,
	Body = Enum.Font.Gotham,
}

Theme.Colors = {
	-- Mineral glass, warm bone, and one living Rift accent.
	Panel = Color3.fromRGB(13, 23, 32),
	PanelRaised = Color3.fromRGB(22, 37, 47),
	PanelEdge = Color3.fromRGB(95, 126, 135),
	Text = Color3.fromRGB(245, 239, 220),
	TextDim = Color3.fromRGB(183, 195, 186),
	TextMuted = Color3.fromRGB(132, 153, 155),
	Rift = Color3.fromRGB(255, 239, 204),
	RiftDeep = Color3.fromRGB(69, 193, 176),
	XPBack = Color3.fromRGB(31, 49, 57),
	Health = Color3.fromRGB(238, 113, 103),
	HealthBack = Color3.fromRGB(59, 38, 43),
	MutationOn = Color3.fromRGB(243, 194, 111),
	MutationOff = Color3.fromRGB(139, 153, 153),
	AffinityBack = Color3.fromRGB(29, 49, 55),
	BossPanel = Color3.fromRGB(24, 26, 39),
	BossBack = Color3.fromRGB(48, 43, 58),
	BossFill = Color3.fromRGB(184, 211, 137),
	DamageFlash = Color3.fromRGB(244, 61, 65),
	HitNumber = Color3.fromRGB(255, 226, 164),
	-- Semantic states: controllers provide kinds, views choose presentation.
	Info = Color3.fromRGB(229, 232, 213),
	Warning = Color3.fromRGB(244, 126, 99),
	Boss = Color3.fromRGB(203, 220, 146),
	Surge = Color3.fromRGB(244, 209, 125),
	Result = Color3.fromRGB(192, 220, 158),
	Escaped = Color3.fromRGB(184, 198, 199),
	Hint = Color3.fromRGB(166, 211, 204),
	Blocked = Color3.fromRGB(244, 155, 105),
	Shielded = Color3.fromRGB(124, 202, 213),
	Kill = Color3.fromRGB(244, 204, 130),
	RepeatKill = Color3.fromRGB(177, 190, 191),
}

Theme.PanelTransparency = 0.08
Theme.Corner = 10
Theme.Motion = {Fast = 0.18, Banner = 0.55, Toast = 0.7, Celebrate = 0.42}
Theme.Stroke = {Thin = 1, Strong = 1.5}

return Theme
