-- Boss helper tests. Run in a Studio PLAY session on the server (see CombatTests.lua).
-- Live encounter test (Studio only): set workspace attributes DebugBossHealth, DebugBossDuration, then DebugBoss = true
-- (3s warning). DebugSurge = true triggers an orb surge immediately.
local BS = require(game.ServerScriptService.Modules.BossService)
local results, fails = {}, 0
local function check(name, cond) if not cond then fails += 1 end table.insert(results, (cond and "PASS " or "FAIL ") .. name) end

check("max health: 1 player = 2500", BS.MaxHealthFor(1) == 2500)
check("max health: 10 players = 11500", BS.MaxHealthFor(10) == 11500)
check("max health capped at 15 players (30 -> 16500)", BS.MaxHealthFor(30) == 16500)

local c = Vector3.new(0, 0, 0)
check("circle: inside", BS.InCircle(c, Vector3.new(10, 5, 10), 16))
check("circle: outside", not BS.InCircle(c, Vector3.new(12, 0, 12), 16))
check("circle ignores height", BS.InCircle(c, Vector3.new(3, 99, 3), 16))

local cf = CFrame.new(0, 0, 0) -- faces -Z; box runs z = 0 to -26, width 14
check("box: directly ahead 10 studs", BS.InFrontBox(cf, Vector3.new(0, 3, -10), 26, 14))
check("box: at far end (-25.9)", BS.InFrontBox(cf, Vector3.new(0, 3, -25.9), 26, 14))
check("box: beyond length (-27)", not BS.InFrontBox(cf, Vector3.new(0, 3, -27), 26, 14))
check("box: side edge (6.9) in", BS.InFrontBox(cf, Vector3.new(6.9, 3, -10), 26, 14))
check("box: wide of width (7.5) out", not BS.InFrontBox(cf, Vector3.new(7.5, 3, -10), 26, 14))
check("box: behind boss (+10) safe", not BS.InFrontBox(cf, Vector3.new(0, 3, 10), 26, 14))
local turned = CFrame.Angles(0, math.rad(90), 0) -- now faces -X
check("box: rotated boss hits along -X", BS.InFrontBox(turned, Vector3.new(-10, 3, 0), 26, 14))
check("box: rotated boss misses old forward", not BS.InFrontBox(turned, Vector3.new(0, 3, -10), 26, 14))

-- reward pool grows with participants, capped at the full pool
check("pool: 1 participant = 300", BS.RewardPool(1) == 300)
check("pool: 3 participants = 900", BS.RewardPool(3) == 900)
check("pool: 5 participants = 1500 (full)", BS.RewardPool(5) == 1500)
check("pool: 10 participants stays 1500", BS.RewardPool(10) == 1500)
check("pool: 0 participants treated as 1", BS.RewardPool(0) == 300)
check("solo full-contribution win = 300", BS.RewardFor(1000, 1000, true, 1) == 300)
check("5 players, sole damage dealer = 1500", BS.RewardFor(1000, 1000, true, 5) == 1500)
check("5 players, 10% share = 150", BS.RewardFor(100, 1000, true, 5) == 150)
check("tiny share floors to the 100 minimum", BS.RewardFor(1, 1000, true, 5) == 100)
check("solo escape = 75 (300 x 25%)", BS.RewardFor(1000, 1000, false, 1) == 75)
check("escape, 10% of a 5-player pool = 37", BS.RewardFor(100, 1000, false, 5) == 37)
check("no damage = 0", BS.RewardFor(0, 1000, true, 5) == 0)
check("nobody damaged = 0", BS.RewardFor(5, 0, true, 5) == 0)

-- boss damage multiplier by server size
local function near(a, b) return math.abs(a - b) < 0.001 end
check("damage mult: 1 player = 0.5", near(BS.DamageMultiplier(1), 0.5))
check("damage mult: 2 players = 0.667", near(BS.DamageMultiplier(2), 2 / 3))
check("damage mult: 3 players = 0.833", near(BS.DamageMultiplier(3), 5 / 6))
check("damage mult: 4 players = 1", near(BS.DamageMultiplier(4), 1))
check("damage mult: 12 players stays 1", near(BS.DamageMultiplier(12), 1))
check("damage mult: 0 players clamps to 0.5", near(BS.DamageMultiplier(0), 0.5))

table.insert(results, string.format("--- %d checks, %d failed ---", #results, fails))
return table.concat(results, "\n")
