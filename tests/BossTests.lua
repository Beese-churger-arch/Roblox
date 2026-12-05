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
check("solo escape = 75 (300 x 25%)", BS.RewardFor(1000, 1000, false, 1) == 75)
-- everyone gets a base first (100, or pool / participants if the pool is too small), then the rest is split by damage share
check("5 players, equal shares: 300 each", BS.RewardFor(200, 1000, true, 5) == 300)
local top, small = BS.RewardFor(700, 1000, true, 5), BS.RewardFor(75, 1000, true, 5)
check("5 players, 70% dealer = 800 and a 7.5% dealer = 175", top == 800 and small == 175)
check("that split pays exactly the pool (1500)", top + 4 * small == 1500)
local dominant, tiny = BS.RewardFor(960, 1000, true, 5), BS.RewardFor(10, 1000, true, 5)
check("96% dealer + four 1% dealers never exceeds the pool (was 1840)", dominant + 4 * tiny <= 1500)
check("a tiny share still gets the 100 minimum when the pool allows", tiny >= 100)
check("20 participants: pool cannot cover 100 each, 75 each", BS.RewardFor(50, 1000, true, 20) == 75)
check("escape pays 25%: 5 players, 70% dealer = 200", BS.RewardFor(700, 1000, false, 5) == 200)
check("no damage = 0, nobody damaged = 0", BS.RewardFor(0, 1000, true, 5) == 0 and BS.RewardFor(5, 0, true, 5) == 0)

-- property: the total paid never exceeds the pool, for 1 to 30 participants with very uneven damage
do
	local rng = Random.new(12345)
	local violations = 0
	for n = 1, 30 do
		for _ = 1, 200 do
			local dmg, total = {}, 0
			for i = 1, n do
				dmg[i] = math.floor(rng:NextNumber() ^ 3 * 1000) + 1
				total += dmg[i]
			end
			local paid = 0
			for i = 1, n do paid += BS.RewardFor(dmg[i], total, true, n) end
			if paid > BS.RewardPool(n) then violations += 1 end
		end
	end
	check("6000 random uneven splits never pay more than the pool", violations == 0)
end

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
