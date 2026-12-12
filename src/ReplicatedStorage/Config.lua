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
-- XPMult multiplies all XP the player earns (orbs, kills and boss rewards, in Progression.AddXP). Open design question: orb XP only?
-- See TECHNICAL_DESIGN.md open question 5. Speed/Bite are small combat bonuses.
-- A mutation is permanent once obtained (rolled on evolve while the player has none).
Config.Mutations = {
	{Name = "Celestial", Chance = 0.1, XPMult = 2.5,  Speed = 0.05, Bite = 0.10},
	{Name = "Volatile",  Chance = 1,   XPMult = 1.75, Bite = 0.08},
	{Name = "Chromatic", Chance = 5,   XPMult = 1.25, Speed = 0.05},
}

-- Biome zones. Bonus = tiny affinity bonus applied after evolving.
Config.Biomes = {
	Cradle  = {DisplayName = "Cradle",   Position = Vector3.new(0, 0, 0),     Radius = 50, Color = Color3.fromRGB(110, 255, 150), OrbXP = 5, OrbCount = 35},
	Volcano = {DisplayName = "Cinderfall", Position = Vector3.new(0, 0, -110),  Radius = 55, Color = Color3.fromRGB(255, 110, 40),  OrbXP = 7, OrbCount = 30, Bonus = {Bite = 0.03}},
	Ice     = {DisplayName = "Rimeglass",   Position = Vector3.new(-95, 0, 55),  Radius = 55, Color = Color3.fromRGB(140, 220, 255), OrbXP = 7, OrbCount = 30, Bonus = {Defense = 0.03}},
	Storm   = {DisplayName = "Thunderreach",    Position = Vector3.new(95, 0, 55),   Radius = 55, Color = Color3.fromRGB(255, 230, 80),  OrbXP = 7, OrbCount = 30, Bonus = {Speed = 0.03}},
}

Config.AffinityMinOrbs = 10   -- orbs of one biome needed before affinity can form
Config.OrbRespawnTime = 8     -- seconds

-- Combat tuning (server-validated; see CombatService)
Config.Combat = {
	BiteCooldown = 0.6,       -- seconds between bites
	BiteReach = 4,            -- studs added to both creature radii to get bite range
	StageGap = 3,             -- fights blocked when stages differ by this many or more
	KillCredit = 10,          -- seconds after the last hit that a death still counts as a kill
	KillXPPerStage = 30,      -- kill XP = this x victim stage x multiplier below
	KillXPMultOneBelow = 0.6, -- victim is 1 stage below the killer
	KillXPMultTwoBelow = 0.25,-- victim is 2+ stages below the killer
	RepeatKillWindow = 120,   -- same victim again within this many seconds gives no XP
	RespawnTime = 4,          -- seconds
	RespawnProtection = 3,    -- seconds of shield after spawning; ends early if you bite
	DeathXPLoss = 0,          -- fraction of XP progress inside the current stage lost on death (never drops a stage)
}

-- World boss: The Hollow King (generic framework; add more bosses later)
Config.Boss = {
	Name = "The Hollow King",
	FirstSpawnDelay = 240,    -- seconds after the server starts
	SpawnInterval = 900,      -- seconds between encounter starts
	WarningTime = 60,
	Duration = 180,           -- seconds before the boss escapes
	MinPlayers = 1,
	BaseHealth = 1500,
	HealthPerPlayer = 1000,   -- added per player in the server at spawn (counted up to MaxScaledPlayers)
	MaxScaledPlayers = 15,
	Radius = 10,              -- bite reach radius in studs
	Position = Vector3.new(0, 0, 0),
	RiseTime = 3,
	AttackInterval = 3.5,
	Slam = {Radius = 16, Telegraph = 1.5, DamagePct = 0.30, ZoneRadius = 9, ZoneDuration = 6, ZoneTickPct = 0.06},
	Bite = {Length = 26, Width = 14, Telegraph = 1.0, DamagePct = 0.45},
	RewardPoolXP = 1500,      -- split by damage contribution
	MinRewardXP = 100,        -- minimum for anyone who dealt damage
	FailRewardMult = 0.25,    -- reward multiplier if the boss escapes
	RewardPoolPerPlayerXP = 300, -- the pool grows by this per player who dealt damage, up to RewardPoolXP (a solo win pays 300)
	SmallGroupDamageMult = 0.5,  -- boss damage multiplier with one player in the server...
	FullDamagePlayers = 4,       -- ...rising linearly to 1.0 at this many players
}

-- Active abilities: one per stage, tied to the current form (approved by the Game Director 2026-12-09).
-- The server owns cooldowns and effects (see AbilityService). Kinds: Dash, Leap, Blink, Stomp, Buff.
-- Buff fields: SpeedMult, BiteMult, BiteCooldownMult (0.75 = bites 25% faster), TakenMult (0.6 = take 40% less damage).
Config.Abilities = {
	Key = "E",
	CooldownSlack = 0.15,  -- seconds a request may arrive before the cooldown ends (network jitter)
	ByStage = {
		{Name = "Flicker Dash",  Kind = "Dash",  Distance = 14, Time = 0.2, Cooldown = 6},
		{Name = "Veil Glide",    Kind = "Buff",  Duration = 3, Cooldown = 12, SpeedMult = 1.4},
		{Name = "Pounce",        Kind = "Leap",  Distance = 18, Time = 0.35, Arc = 5, Cooldown = 10, NextBiteMult = 1.5, NextBiteWindow = 1.5},
		{Name = "Frenzy",        Kind = "Buff",  Duration = 4, Cooldown = 16, BiteCooldownMult = 0.75},
		{Name = "Bulwark",       Kind = "Buff",  Duration = 3, Cooldown = 18, TakenMult = 0.6, SpeedMult = 0.8},
		{Name = "Tremor Stomp",  Kind = "Stomp", Radius = 14, Cooldown = 20, DamageFrac = 0.4, KnockbackDistance = 6, KnockbackTime = 0.2, SlowMult = 0.7, SlowDuration = 1},
		{Name = "Rift Step",     Kind = "Blink", Distance = 30, Cooldown = 14},
		{Name = "Crown Surge",   Kind = "Buff",  Duration = 6, Cooldown = 30, BiteMult = 1.25, SpeedMult = 1.15},
	},
}

-- Recurring world events
Config.Events = {
	OrbSurge = {FirstDelay = 90, Interval = 300, Duration = 30, Count = 40, XPMult = 2},
}

return Config
