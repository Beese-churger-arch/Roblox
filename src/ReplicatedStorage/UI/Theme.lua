-- PRIMAL SHIFT visual tokens. Keep public keys stable; views and shared components consume these values.
local Theme = {}

Theme.Fonts = {
	Display = Enum.Font.GothamBlack,
	Heading = Enum.Font.GothamBold,
	Body = Enum.Font.Gotham,
}

Theme.Colors = {
	-- Field Instrument surfaces: blue-slate glass, warm bone type, living rift light.
	Panel = Color3.fromRGB(14, 24, 34),
	PanelRaised = Color3.fromRGB(21, 35, 47),
	PanelEdge = Color3.fromRGB(83, 112, 124),
	Text = Color3.fromRGB(240, 246, 238),
	TextDim = Color3.fromRGB(165, 184, 188),
	TextMuted = Color3.fromRGB(116, 140, 147),
	Rift = Color3.fromRGB(182, 255, 190),
	RiftDeep = Color3.fromRGB(77, 202, 167),
	XPBack = Color3.fromRGB(35, 55, 64),
	Health = Color3.fromRGB(255, 112, 112),
	HealthBack = Color3.fromRGB(61, 37, 43),
	MutationOn = Color3.fromRGB(255, 218, 142),
	MutationOff = Color3.fromRGB(132, 153, 157),
	AffinityBack = Color3.fromRGB(29, 50, 57),
	BossPanel = Color3.fromRGB(20, 24, 38),
	BossBack = Color3.fromRGB(50, 43, 61),
	BossFill = Color3.fromRGB(183, 255, 151),
	DamageFlash = Color3.fromRGB(255, 48, 63),
	HitNumber = Color3.fromRGB(255, 235, 168),
	-- Semantic states: controllers provide kinds, views choose presentation.
	Info = Color3.fromRGB(221, 239, 231),
	Warning = Color3.fromRGB(255, 137, 115),
	Boss = Color3.fromRGB(207, 255, 160),
	Surge = Color3.fromRGB(255, 232, 151),
	Result = Color3.fromRGB(201, 255, 183),
	Escaped = Color3.fromRGB(186, 201, 211),
	Hint = Color3.fromRGB(177, 211, 211),
	Blocked = Color3.fromRGB(255, 175, 116),
	Shielded = Color3.fromRGB(141, 222, 255),
	Kill = Color3.fromRGB(255, 220, 145),
	RepeatKill = Color3.fromRGB(181, 194, 199),
}

Theme.PanelTransparency = 0.08
Theme.Corner = 14
Theme.Motion = {Fast = 0.18, Banner = 0.55, Toast = 0.7, Celebrate = 0.42}
Theme.Stroke = {Thin = 1, Strong = 1.5}

return Theme
