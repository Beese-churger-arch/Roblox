-- ChatGPT-owned: all visual tokens. Change values freely; keep the keys (views and components read them).
local Theme = {}

Theme.Fonts = {
	Display = Enum.Font.GothamBlack,  -- large all-caps calls
	Heading = Enum.Font.GothamBold,
	Body = Enum.Font.Gotham,
}

Theme.Colors = {
	Panel = Color3.fromRGB(12, 16, 22),
	Text = Color3.new(1, 1, 1),
	TextDim = Color3.fromRGB(190, 200, 215),
	XPBack = Color3.fromRGB(35, 42, 55),
	Health = Color3.fromRGB(255, 90, 100),
	HealthBack = Color3.fromRGB(35, 20, 24),
	MutationOn = Color3.fromRGB(255, 220, 120),
	MutationOff = Color3.fromRGB(150, 160, 175),
	BossPanel = Color3.fromRGB(14, 10, 18),
	BossBack = Color3.fromRGB(40, 30, 46),
	BossFill = Color3.fromRGB(150, 255, 90),
	DamageFlash = Color3.fromRGB(255, 30, 40),
	HitNumber = Color3.fromRGB(255, 240, 150),
	-- Message / banner kinds (the controller passes a kind; the view picks the color)
	Info = Color3.new(1, 1, 1),
	Warning = Color3.fromRGB(255, 90, 90),   -- boss countdown
	Boss = Color3.fromRGB(150, 255, 90),     -- boss arrival
	Surge = Color3.fromRGB(255, 245, 170),   -- orb surge (server may override with the biome color)
	Result = Color3.fromRGB(255, 220, 120),  -- boss fell
	Escaped = Color3.fromRGB(200, 200, 210), -- boss escaped
	Hint = Color3.fromRGB(200, 210, 225),
	Blocked = Color3.fromRGB(255, 170, 80),
	Shielded = Color3.fromRGB(140, 220, 255),
	Kill = Color3.fromRGB(255, 220, 120),
	RepeatKill = Color3.fromRGB(190, 190, 190),
}

Theme.PanelTransparency = 0.2
Theme.Corner = 12
Theme.Motion = {Fast = 0.15, Banner = 0.6, Toast = 0.8}

return Theme
