-- PRIMAL SHIFT: central tuning file. Everything balance-related lives here.
local Config = {}

-- Evolution ladder (XP = total XP needed to reach that stage)
Config.Stages = {
	{Name = "Spark",      XP = 0,     Scale = 1.0, Health = 100,  Speed = 18,   Bite = 10,  Color = Color3.fromRGB(120, 255, 210)},
	{Name = "Drifter",    XP = 100,   Scale = 1.4, Health = 130,  Speed = 18,   Bite = 14,  Color = Color3.fromRGB(90, 200, 255)},
	{Name = "Stalker",    XP = 400,   Scale = 1.9, Health = 180,  Speed = 18.5, Bite = 20,  Color = Color3.fromRGB(120, 140, 255)},
	{Name = "Predator",   XP = 1200,  Scale = 2.6, Health = 260,  Speed = 18.5, Bite = 30,  Color = Color3.fromRGB(190, 110, 255)},
	{Name = "Titan",      XP = 3500,  Scale = 3.5, Health = 380,  Speed = 18,   Bite = 44,  Color = Color3.fromRGB(255, 110, 200)},
	{Name = "Colossus",   XP = 9000,  Scale = 4.6, Health = 550,  Speed = 18,   Bite = 62,  Color = Color3.fromRGB(255, 120, 90)},
	{Name = "Primordial", XP = 22000, Scale = 6.0, Health = 800,  Speed = 17.5, Bite = 85,  Color = Color3.fromRGB(255, 200, 80)},
	{Name = "Sovereign",  XP = 50000, Scale = 8.0, Health = 1200, Speed = 17.5, Bite = 120, Color = Color3.fromRGB(255, 255, 255)},
}

-- Mutations, rarest first. Chance is percent per roll; rolls are mutually exclusive.
-- XPMult applies to orb XP. Speed/Bite are small combat bonuses.
-- A mutation is permanent once obtained (rolled on evolve while the player has none).
Config.Mutations = {
	{Name = "Celestial", Chance = 0.1, XPMult = 2.5,  Speed = 0.05, Bite = 0.10},
	{Name = "Volatile",  Chance = 1,   XPMult = 1.75, Bite = 0.08},
	{Name = "Chromatic", Chance = 5,   XPMult = 1.25, Speed = 0.05},
}

-- Biome zones. Bonus = tiny affinity bonus applied after evolving.
Config.Biomes = {
	Cradle  = {DisplayName = "Cradle",   Position = Vector3.new(0, 0, 0),     Radius = 50, Color = Color3.fromRGB(110, 255, 150), OrbXP = 5, OrbCount = 35},
	Volcano = {DisplayName = "Volcanic", Position = Vector3.new(0, 0, -110),  Radius = 55, Color = Color3.fromRGB(255, 110, 40),  OrbXP = 7, OrbCount = 30, Bonus = {Bite = 0.03}},
	Ice     = {DisplayName = "Frozen",   Position = Vector3.new(-95, 0, 55),  Radius = 55, Color = Color3.fromRGB(140, 220, 255), OrbXP = 7, OrbCount = 30, Bonus = {Defense = 0.03}},
	Storm   = {DisplayName = "Storm",    Position = Vector3.new(95, 0, 55),   Radius = 55, Color = Color3.fromRGB(255, 230, 80),  OrbXP = 7, OrbCount = 30, Bonus = {Speed = 0.03}},
}

Config.AffinityMinOrbs = 10   -- orbs of one biome needed before affinity can form
Config.OrbRespawnTime = 8     -- seconds

return Config
