-- Ability tests. Run in a Studio PLAY session on the SERVER data model (MCP execute_luau, datamodel_type = Server).
-- Part 1 is pure rules (no player needed).
-- Part 2 drives the real first player through every kind of ability by pressing the REAL remote, so it needs a one-time hook
-- on the CLIENT data model first (run this once after pressing Play, datamodel_type = Client):
--   local p = game.Players.LocalPlayer
--   local R = game.ReplicatedStorage.Remotes:WaitForChild("Ability")
--   p:GetAttributeChangedSignal("TestFire"):Connect(function() R:FireServer() end)
-- (A test run on the server cannot call AbilityService.Activate directly: execute_luau loads its own copy of the module,
-- which does not know the players. Pressing the remote exercises the real instance and the full path.)
-- Part 2 overrides the "Stage" attribute temporarily (this resets the ability for that stage) and restores it at the end.
-- It does not change saved XP. It takes about 25 seconds and ends by killing the character once (no XP or stage loss on death).
-- Part 3 (optional, see the bottom) spawns the debug boss and checks that Tremor Stomp damages it.
local Players = game:GetService("Players")
local AS = require(game.ServerScriptService.Modules.AbilityService)
local CS = require(game.ServerScriptService.Modules.CombatService)
local Config = require(game.ReplicatedStorage.Config)
local A = Config.Abilities
local out, fails = {}, 0
-- check(name, cond, info?): info (measurements) is printed with every FAIL so a failure explains itself.
local function check(name, cond, info) if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name .. ((not cond and info) and ("  [" .. info .. "]") or "")) end
local function near(a, b, eps) return math.abs(a - b) <= (eps or 0.001) end

-- ===== Part 1: pure rules =====
check("eight abilities, one per stage", #A.ByStage == #Config.Stages)
local kinds = {Dash = true, Leap = true, Blink = true, Stomp = true, Buff = true}
local allOK = true
for i, d in ipairs(A.ByStage) do
	local length = d.Duration or ((d.Time or 0) + (d.NextBiteWindow or 0))
	if not kinds[d.Kind] or d.Cooldown <= length then allOK = false end
end
check("every ability has a known kind and a cooldown longer than its effect", allOK)

check("CanUse: never used", AS.CanUse(nil, 5))
check("CanUse: ready time passed", AS.CanUse(10, 10.5))
check("CanUse: exactly the slack early is allowed", AS.CanUse(10, 10 - A.CooldownSlack))
check("CanUse: just beyond the slack is rejected", not AS.CanUse(10, 10 - A.CooldownSlack - 0.01))
check("CanUse: spam right after use is rejected", not AS.CanUse(6 + 0, 0.5))

check("ClampDistance: no hit keeps the wanted distance", AS.ClampDistance(14, nil, 2) == 14)
check("ClampDistance: far wall keeps the wanted distance", AS.ClampDistance(14, 40, 2) == 14)
check("ClampDistance: near wall stops short by the margin", near(AS.ClampDistance(14, 10, 3), 7))
check("ClampDistance: wall inside the margin gives zero", AS.ClampDistance(14, 2, 3) == 0)

check("HorizontalDir: straight up has no direction", AS.HorizontalDir(Vector3.new(0, 5, 0)) == nil)
local hd = AS.HorizontalDir(Vector3.new(3, 9, 4))
check("HorizontalDir: flattens and normalizes", near(hd.X, 0.6) and near(hd.Y, 0) and near(hd.Z, 0.8))

local s0, dir = Vector3.new(1, 3, 1), Vector3.new(0, 0, -1)
check("ArcPoint: start", (AS.ArcPoint(s0, dir, 18, 5, 0) - s0).Magnitude < 1e-6)
check("ArcPoint: end lands at the full distance, same height", (AS.ArcPoint(s0, dir, 18, 5, 1) - (s0 + dir * 18)).Magnitude < 1e-6)
check("ArcPoint: midpoint is the peak height", near(AS.ArcPoint(s0, dir, 18, 5, 0.5).Y, 8))

check("CanHurt: boss ignores the stage gap and shields", CS.CanHurt(1, {Boss = true, Stage = 8, Protected = true}) == "Hit")
check("CanHurt: gap of 2 is allowed", CS.CanHurt(3, {Stage = 5}) == "Hit")
check("CanHurt: gap of 3 is blocked", CS.CanHurt(3, {Stage = 6}) == "Blocked")
check("CanHurt: spawn shield protects", CS.CanHurt(3, {Stage = 3, Protected = true}) == "Shielded")

local function cand(stage, dist, extra)
	local c = {Player = "p" .. stage .. "@" .. dist, Stage = stage, Position = Vector3.new(dist, 0, 0)}
	for k, v in pairs(extra or {}) do c[k] = v end
	return c
end
local stomp = A.ByStage[6]
local list = AS.StompTargets(6, Vector3.zero, {
	cand(6, 5), cand(5, 10), cand(3, 5), cand(6, 5, {Protected = true}), cand(6, 60), {Boss = true, Position = Vector3.new(20, 0, 0), Radius = 10, Stage = 6},
}, stomp.Radius)
check("StompTargets: near same stage, near one below, and the boss are hit (3)", #list == 3)
local sawGap, sawShield, sawFar = false, false, false
for _, c in ipairs(list) do
	if c.Stage == 3 then sawGap = true end
	if c.Protected then sawShield = true end
	if c.Position.X == 60 then sawFar = true end
end
check("StompTargets: stage gap, shielded and out-of-range are skipped", not sawGap and not sawShield and not sawFar)
check("StompDamage: 40% of bite, then defense, then taken multiplier", near(AS.StompDamage(100, 0.4, {Defense = 0.1, TakenMult = 0.6}), 21.6))

check("PendingBonus: inside the window", CS.PendingBonus(1.5, 10, 9) == 1.5)
check("PendingBonus: boundary", CS.PendingBonus(1.5, 10, 10) == 1.5)
check("PendingBonus: expired", CS.PendingBonus(1.5, 10, 10.1) == 1)
check("PendingBonus: none pending", CS.PendingBonus(nil, nil, 5) == 1)

local target = cand(3, 2)
local bite = {Stage = 3, Position = Vector3.zero, Alive = true, Bite = 20}
check("Frenzy: bite 0.5s after the last is on cooldown normally", CS.ResolveBite({Stage = 3, Position = Vector3.zero, Alive = true, Bite = 20, LastBite = 0}, {target}, 0.5).Result == "Cooldown")
check("Frenzy: the same bite lands with the 0.75 cooldown multiplier", CS.ResolveBite({Stage = 3, Position = Vector3.zero, Alive = true, Bite = 20, LastBite = 0, CooldownMult = 0.75}, {target}, 0.5).Result == "Hit")
check("Frenzy: still rejected well inside the shortened cooldown", CS.ResolveBite({Stage = 3, Position = Vector3.zero, Alive = true, Bite = 20, LastBite = 0, CooldownMult = 0.75}, {target}, 0.3).Result == "Cooldown")
local plain = CS.ResolveBite(bite, {cand(3, 2)}, 5)
local bulwark = CS.ResolveBite(bite, {cand(3, 2, {TakenMult = 0.6})}, 5)
check("Bulwark: a bite does 40% less damage", near(plain.Damage, 20) and near(bulwark.Damage, 12))

-- ===== Part 2: live abilities on the real player (through the real remote) =====
local player = Players:GetPlayers()[1]
if not player or not player.Character then
	check("live part skipped: no player character", false)
	return table.concat(out, "\n") .. "\n" .. fails .. " failure(s)"
end
local char = player.Character
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")
local origStage = player:GetAttribute("Stage")
-- Waits for a condition instead of a fixed delay (up to `timeout` seconds). Returns true if it became true.
local function waitFor(cond, timeout)
	local t0 = os.clock()
	while os.clock() - t0 < (timeout or 1.5) do
		if cond() then return true end
		task.wait(0.05)
	end
	return cond()
end
-- If the character died or respawned since the last step, switch to the new one and say so (a stale Humanoid would make speed
-- and position checks read the dead body). The deliberate death at the end is not reported.
local step, replaced = "start", {}
local function refresh()
	if player.Character ~= char or hum.Parent == nil or hum.Health <= 0 then
		waitFor(function()
			local c = player.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			return h ~= nil and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") ~= nil
		end, 10)
		char = player.Character
		hum = char:FindFirstChildOfClass("Humanoid")
		hrp = char:FindFirstChild("HumanoidRootPart")
		table.insert(replaced, step)
	end
end
-- Switches the player's stage and waits until the server has published that stage's ability, ready at once.
local function useStage(stage)
	refresh()
	step = "stage " .. stage
	player:SetAttribute("Stage", stage)
	local def = A.ByStage[stage]
	waitFor(function() return player:GetAttribute("AbilityName") == def.Name and player:GetAttribute("AbilityReadyAt") <= workspace:GetServerTimeNow() + 0.3 end, 1.5)
	task.wait(0.1)
end
local function place(pos, lookAt)
	refresh()
	char:PivotTo(CFrame.lookAt(pos, lookAt)); hrp.AssemblyLinearVelocity = Vector3.zero
	waitFor(function() return (hrp.Position - pos).Magnitude < 3 end, 1)
	task.wait(0.15)
end
-- Presses the ability through the real remote. Returns true if the server accepted it (the published ready time moved forward).
-- It waits up to 1.5s for that, so a slow remote is not mistaken for a rejection; a rejected press costs the full 1.5s.
local function fire()
	local before = player:GetAttribute("AbilityReadyAt")
	player:SetAttribute("TestFire", (player:GetAttribute("TestFire") or 0) + 1)
	local accepted = waitFor(function() return player:GetAttribute("AbilityReadyAt") > before + 0.5 end, 1.5)
	if accepted then task.wait(0.15) end
	return accepted
end
local function fmt(x) return string.format("%.2f", x) end
local C0 = Vector3.new(0, 3.2, 0)

-- The world boss (Hollow King) encounter starts FirstSpawnDelay seconds after the server starts (a WarningTime warning, then the boss), then every SpawnInterval. Its body blocks
-- dashes and blinks and its attacks can kill the test character, which made earlier live runs fail at random. Refuse to start
-- the live part while an encounter is running or about to start, and fail loudly if one appears mid-run.
local B = Config.Boss
local function bossConflict()
	if workspace:FindFirstChild("HollowKing") then return "the Hollow King is active right now" end
	local t = workspace.DistributedGameTime
	local sinceFirst = t - B.FirstSpawnDelay
	if sinceFirst < 0 then
		if -sinceFirst < 90 then return string.format("a boss encounter starts in about %d s", -sinceFirst) end
	else
		local into = sinceFirst % B.SpawnInterval
		if into < B.WarningTime + B.Duration + 30 then return "a boss encounter should be running now" end
		local untilNext = B.SpawnInterval - into
		if untilNext < 90 then return string.format("a boss encounter starts in about %d s", untilNext) end
	end
	return nil
end
local conflict = bossConflict()
if conflict then
	table.insert(out, "ABORT live part: " .. conflict .. ". Wait for it to pass (about 2 minutes) and rerun; the pure checks above still count.")
	return table.concat(out, "\n") .. "\n" .. (fails + 1) .. " failure(s)"
end

useStage(1)
place(Vector3.new(0, 3.2, 0), Vector3.new(0, 3.2, -10))
if not fire() then
	table.insert(out, "ABORT live part: the real remote did not fire. Run the client hook (see the header) on the CLIENT data model first, in the same Play session.")
	player:SetAttribute("Stage", origStage)
	return table.concat(out, "\n") .. "\n" .. (fails + 1) .. " failure(s)"
end
useStage(2); useStage(1) -- the preflight press used the cooldown; a stage change resets it
check("stage 1 publishes Flicker Dash", player:GetAttribute("AbilityName") == "Flicker Dash" and player:GetAttribute("AbilityCooldown") == 6)
place(C0, C0 + Vector3.new(0, 0, -10))
local p0 = hrp.Position
local tFire = workspace:GetServerTimeNow()
check("dash fires via the remote", fire())
local ready1 = player:GetAttribute("AbilityReadyAt")
local second = fire()
check("pressing again at once is rejected", not second and player:GetAttribute("AbilityReadyAt") == ready1, "second=" .. tostring(second))
task.wait(0.3)
check("dash moved about 14 studs forward", near((hrp.Position - p0).Magnitude, 14, 1.5), "moved " .. fmt((hrp.Position - p0).Magnitude))
check("cooldown is published as 6s from the press", near(ready1 - tFire, 6, 0.8), "ready1 - press = " .. fmt(ready1 - tFire))
useStage(2)
check("a new stage resets the cooldown and name", player:GetAttribute("AbilityName") == "Veil Glide" and player:GetAttribute("AbilityReadyAt") <= workspace:GetServerTimeNow() + 0.3)

useStage(1)
place(Vector3.new(168, 3.2, 10), Vector3.new(200, 3.2, 10))
local e0 = hrp.Position.X
fire()
task.wait(0.3)
check("dash stops before the east wall (x < 175) and moved a little", hrp.Position.X < 175 and hrp.Position.X - e0 > 3, "x " .. fmt(e0) .. " -> " .. fmt(hrp.Position.X))

useStage(2)
place(C0, C0 + Vector3.new(0, 0, -10))
local baseSpeed = hum.WalkSpeed
check("Veil Glide fires", fire())
check("speed x1.4 while active", near(hum.WalkSpeed, baseSpeed * 1.4, 0.05) and player:GetAttribute("AbSpeedMult") == 1.4, "base " .. fmt(baseSpeed) .. " now " .. fmt(hum.WalkSpeed))
check("an aura ring is attached", char:FindFirstChild("AbilityAura") ~= nil)
task.wait(A.ByStage[2].Duration)
check("speed returns to normal after 3s", near(hum.WalkSpeed, baseSpeed, 0.05) and player:GetAttribute("AbSpeedMult") == nil, "base " .. fmt(baseSpeed) .. " now " .. fmt(hum.WalkSpeed))
check("aura is gone", char:FindFirstChild("AbilityAura") == nil)

useStage(3)
place(C0, C0 + Vector3.new(0, 0, -10))
local q0 = hrp.Position
check("Pounce fires", fire())
check("next-bite bonus is x1.5 with a future expiry", player:GetAttribute("AbNextBiteMult") == 1.5 and player:GetAttribute("AbNextBiteUntil") > os.clock())
task.wait(0.4) -- the leap takes 0.35s
local pm = ((hrp.Position - q0) * Vector3.new(1, 0, 1)).Magnitude
check("Pounce moved about 18 studs along the ground", near(pm, 18, 2), "moved " .. fmt(pm))
task.wait(A.ByStage[3].NextBiteWindow + 0.2)
check("the bonus expires", player:GetAttribute("AbNextBiteMult") == nil)

useStage(4)
check("Frenzy fires", fire())
check("Frenzy sets the bite cooldown multiplier to 0.75", player:GetAttribute("AbBiteCooldownMult") == 0.75)
useStage(5)
local base5 = hum.WalkSpeed
check("Bulwark fires", fire())
check("Bulwark: take 40% less, 20% slower", player:GetAttribute("AbTakenMult") == 0.6 and near(hum.WalkSpeed, base5 * 0.8, 0.1), "base " .. fmt(base5) .. " now " .. fmt(hum.WalkSpeed))
useStage(8)
check("changing stage clears the old buff", player:GetAttribute("AbTakenMult") == nil)
local base8 = hum.WalkSpeed
check("Crown Surge fires", fire())
check("Crown Surge: +25% bite, +15% speed", player:GetAttribute("AbBiteMult") == 1.25 and near(hum.WalkSpeed, base8 * 1.15, 0.1), "base " .. fmt(base8) .. " now " .. fmt(hum.WalkSpeed))

useStage(7)
place(Vector3.new(0, 3.2, 20), Vector3.new(0, 3.2, 0))
local b0 = hrp.Position
check("Rift Step fires", fire())
check("Rift Step blinked about 30 studs", near((hrp.Position - b0).Magnitude, 30, 1.5), "moved " .. fmt((hrp.Position - b0).Magnitude))
useStage(1); useStage(7) -- setting the same stage again would not reset the cooldown, so toggle
place(Vector3.new(-150, 3.2, 0), Vector3.new(-200, 3.2, 0))
fire()
check("Rift Step stops before the west wall (x > -175)", hrp.Position.X > -175 and hrp.Position.X < -150, "x " .. fmt(hrp.Position.X))

useStage(6)
check("Tremor Stomp fires with nothing in range (no error)", fire())

check("no boss encounter started during the live run", workspace:FindFirstChild("HollowKing") == nil and bossConflict() == nil, "an encounter overlapped the run, so failures above may come from the boss, not the abilities")
if #replaced > 0 then
	table.insert(out, "INFO the character had died or respawned before these steps (checks after them used the new character): " .. table.concat(replaced, ", "))
end
useStage(2)
fire()
step = "final death test"
hum.Health = 0
task.wait(0.4)
check("dying clears active effects", player:GetAttribute("AbSpeedMult") == nil)

player:SetAttribute("Stage", origStage)
return table.concat(out, "\n") .. "\n" .. fails .. " failure(s)"

--[[ ===== Part 3 (optional, run as its own execute_luau after the character has respawned): Tremor Stomp on the debug boss =====
local Players = game:GetService("Players")
local player = Players:GetPlayers()[1]
local char = player.Character
local orig = player:GetAttribute("Stage")
workspace:SetAttribute("DebugBossHealth", 1000000)
workspace:SetAttribute("DebugBossDuration", 90)
workspace:SetAttribute("DebugBoss", true)
local boss
for i = 1, 60 do boss = workspace:FindFirstChild("HollowKing"); if boss then break end task.wait(0.5) end
task.wait(5) -- the boss rises for 3s before it can be hurt
player:SetAttribute("Stage", 1); task.wait(0.3); player:SetAttribute("Stage", 6); task.wait(0.4)
char:PivotTo(CFrame.lookAt(Vector3.new(9, 3.2, 0), Vector3.new(0, 3.2, 0))); task.wait(0.3)
local h0 = boss:GetAttribute("Health")
player:SetAttribute("TestFire", (player:GetAttribute("TestFire") or 0) + 1)
task.wait(1.5)
print("boss health drop", h0 - boss:GetAttribute("Health"), "(expected 40% of the stage's bite, e.g. 12 for a Predator with Bite 30)")
player:SetAttribute("Stage", orig)
]]
