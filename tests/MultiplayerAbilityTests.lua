-- Two-player ability tests. Run on the SERVER data model (MCP execute_luau, datamodel_type = Server) of Studio's local test:
--   Test > Start Test Session > Server and Clients, with 2 players (Add Clients can add more; the first two by name are used).
-- No client scripts are needed: the Studio-only attributes TestBite and TestAbility press the bite / ability as a player
-- (CombatService.Start and AbilityService set them up when RunService:IsStudio()).
-- Set CASE below: 0 = all four (about 2 minutes, run it in pieces if execute_luau times out), or 1, 2, 3, 4,
-- or "selftest" (needs no players and no clients, takes about 2 seconds): checks that the harness itself cleans up after an error.
--   1  Tremor Stomp on a real player: damage is 40% of a bite, knockback ~6 studs away, 30% slow for 1s, nothing across a stage gap
--   2  Bulwark against a real bite: 40% less damage, 20% slower, back to normal after 3s
--   3  Pounce: the next bite after the leap does x1.5 once; a later bite does not
--   4  Boss reward split when a Stomp contributes damage (a debug boss with 40 health; the rewards must match BossService.RewardFor)
-- Timing: cases 1 to 3 happen far from the arena centre and can run any time. Case 4 refuses to run while a scheduled boss encounter
-- is running or starts within 90 s (the first one starts 240 s after the server starts and lasts until about 520 s).
-- Rules this test relies on: leave the server idle (no one biting or moving), and wait about 10 s after the clients join so the
-- spawn shields end. Do NOT run case 4 on a session where a player's UserId is positive (your real account): it pays XP, and
-- XP is saved. Local test players are normally Player1, Player2 with negative UserIds, and case 4 refuses to run otherwise.
-- Damage is compared as ratios to a control bite from the same attacker to the same victim, so it does not depend on stats.
-- The test changes the "Stage" attribute temporarily (this resets abilities) and restores it; it does not change saved XP
-- except in case 4 (rewards for the two test players).
local CASE = 0
-- Decided 2026-12-10 (Game Bible, Mutations): a mutation's XP multiplier applies to ALL XP, boss rewards included, and the boss reward pool
-- is a budget of base XP. So case 4 expects payout = RewardFor x multiplier and checks the pool on base XP. Set this to false only if
-- Progression.AddXP is ever changed to apply the multiplier to orb XP only.
local BOSS_REWARD_USES_MUTATION_MULT = true

local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Config)
local BossService = require(game.ServerScriptService.Modules.BossService) -- only the pure RewardFor / RewardPool are used
local A = Config.Abilities
local out, fails = {}, 0
local function check(name, cond, info) if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name .. ((not cond and info) and ("  [" .. info .. "]") or "")) end
local function note(text) table.insert(out, "INFO " .. text) end
local function near(a, b, eps) return math.abs(a - b) <= (eps or 0.001) end
local function fmt(x) return string.format("%.2f", x) end
local function xpMult(p) -- the XP multiplier of the player's mutation (1 if none)
	local name = p:GetAttribute("Mutation") or ""
	for _, m in ipairs(Config.Mutations) do
		if m.Name == name then return m.XPMult end
	end
	return 1
end
local function finish() return table.concat(out, "\n") .. "\n" .. fails .. " failure(s)" end

local function waitFor(cond, timeout)
	local t0 = os.clock()
	while os.clock() - t0 < (timeout or 1.5) do
		if cond() then return true end
		task.wait(0.05)
	end
	return cond()
end

-- ===== helpers =====
local function body(p)
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if c and h and r and h.Health > 0 then return c, h, r end
	return nil
end
local function press(p, attr) p:SetAttribute(attr, (p:GetAttribute(attr) or 0) + 1) end
-- Presses the ability as p. True if the server accepted it (the published ready time moved forward).
local function ability(p)
	local before = p:GetAttribute("AbilityReadyAt") or 0
	press(p, "TestAbility")
	return waitFor(function() return (p:GetAttribute("AbilityReadyAt") or 0) > before + 0.5 end, 1.5)
end
-- Sets p to a stage and waits for the server to publish that stage's ability, ready at once. Always resets the cooldown.
local function setStage(p, stage)
	p:SetAttribute("Stage", stage % #A.ByStage + 1)
	task.wait(0.15)
	p:SetAttribute("Stage", stage)
	local def = A.ByStage[stage]
	waitFor(function() return p:GetAttribute("AbilityName") == def.Name and (p:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow() + 0.3 end, 1.5)
	task.wait(0.1)
end
local function prepare(p) -- full 100 health, no passive regeneration (it would blur small damage numbers)
	local c, h = body(p)
	if not c then return false end
	local regen = c:FindFirstChild("Health")
	if regen and regen:IsA("Script") then regen:Destroy() end
	h.MaxHealth = 100
	h.Health = 100
	return true
end
local function heal(p) local _, h = body(p); if h then h.Health = h.MaxHealth end end
local function place(p, pos, lookAt)
	local c, _, r = body(p)
	c:PivotTo(CFrame.lookAt(pos, lookAt))
	r.AssemblyLinearVelocity = Vector3.zero
end
local function unshielded(p) -- the spawn shield blocks damage until it ends or the player attacks
	return waitFor(function() local c = p.Character; return c ~= nil and c:GetAttribute("Protected") ~= true end, 15)
end
local function hpDrop(victim, action)
	local _, h = body(victim)
	local before = h.Health
	action()
	task.wait(0.15)
	local _, h2 = body(victim)
	return before - (h2 and h2.Health or 0)
end
local function biteOnce(attacker, victim) return hpDrop(victim, function() press(attacker, "TestBite") end) end
local function gap() task.wait(0.8) end -- longer than the 0.6s bite cooldown
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function ready(...)
	for _, p in ipairs({...}) do
		if not prepare(p) then check("both players have a living character", false, p.Name) return false end
	end
	for _, p in ipairs({...}) do
		if not unshielded(p) then check("spawn shield ended for " .. p.Name, false, "still protected after 15 s: wait longer after the clients join") return false end
	end
	return true
end
local function restore(origStage) for p, st in pairs(origStage) do if st then p:SetAttribute("Stage", st) end end end

-- Runs body(), then cleanup() on EVERY exit: a normal end, an early return or an error. An error is rethrown after the cleanup, so it
-- still shows up as a failure; it just can no longer leave shared state behind (a heal loop, workspace attributes).
local function withCleanup(body, cleanup)
	local ok, err = pcall(body)
	local cleaned, cleanupErr = pcall(cleanup)
	if not ok then error(err, 0) end
	if not cleaned then error(cleanupErr, 0) end
end

-- ===== Case 1: Tremor Stomp on a real player =====
local function case1(atk, vic)
	note("--- Case 1: Tremor Stomp on a real player ---")
	if not ready(atk, vic) then return end
	local def = A.ByStage[6]
	setStage(atk, 6); setStage(vic, 6)
	local o = Vector3.new(0, 3.2, 60)
	place(atk, o, o + Vector3.new(0, 0, -1)); place(vic, o + Vector3.new(0, 0, -6), o + Vector3.new(0, 0, -12))
	task.wait(0.5)

	local biteDrop = biteOnce(atk, vic)
	check("control bite lands on the other player", biteDrop > 0.5, "drop " .. fmt(biteDrop))
	heal(vic); gap()
	if biteDrop <= 0.5 then return end

	local _, vh, vr = body(vic)
	local _, _, ar = body(atk)
	local base = vh.WalkSpeed
	local vPos0, aPos0 = vr.Position, ar.Position
	local accepted
	local stompDrop = hpDrop(vic, function() accepted = ability(atk) end)
	check("Tremor Stomp fires", accepted == true)
	check("stomp damage is 40% of a bite", near(stompDrop / biteDrop, def.DamageFrac, 0.03), "stomp " .. fmt(stompDrop) .. " / bite " .. fmt(biteDrop) .. " = " .. fmt(stompDrop / biteDrop))
	check("stomp counts for kill credit (LastAttacker)", vic.Character:GetAttribute("LastAttacker") == atk.UserId)
	check("victim is slowed to 70%", near(vh.WalkSpeed, base * def.SlowMult, 0.1) and vic:GetAttribute("AbSlowMult") == def.SlowMult, "base " .. fmt(base) .. " now " .. fmt(vh.WalkSpeed))
	task.wait(0.4)
	local _, _, vr2 = body(vic)
	local disp = flat(vr2.Position - vPos0)
	local away = flat(vPos0 - aPos0).Unit
	check("knockback moved the victim about 6 studs", disp.Magnitude >= 4.5 and disp.Magnitude <= 6.8, "moved " .. fmt(disp.Magnitude))
	check("knockback was directly away from the attacker", disp.Magnitude > 0.1 and disp.Unit:Dot(away) > 0.9, "dot " .. fmt(disp.Magnitude > 0.1 and disp.Unit:Dot(away) or 0))
	task.wait(1.2)
	local _, vh3, vr3 = body(vic)
	check("slow ends after about 1s", near(vh3.WalkSpeed, base, 0.1) and vic:GetAttribute("AbSlowMult") == nil, "now " .. fmt(vh3.WalkSpeed))
	check("the victim was not snapped back after ownership returned to its client", flat(vr3.Position - vPos0).Magnitude >= 4.5, "moved " .. fmt(flat(vr3.Position - vPos0).Magnitude))

	-- a stage gap of 4 blocks it
	setStage(atk, 6); setStage(vic, 2); heal(vic)
	place(atk, o, o + Vector3.new(0, 0, -1)); place(vic, o + Vector3.new(0, 0, -6), o + Vector3.new(0, 0, -12))
	task.wait(0.5)
	local _, _, vr4 = body(vic)
	local p4 = vr4.Position
	local gapDrop = hpDrop(vic, function() ability(atk) end)
	task.wait(0.4)
	local _, _, vr5 = body(vic)
	check("a stage gap of 4 takes no damage", gapDrop < 0.01, "drop " .. fmt(gapDrop))
	check("a stage gap of 4 gives no knockback or slow", flat(vr5.Position - p4).Magnitude < 0.5 and vic:GetAttribute("AbSlowMult") == nil, "moved " .. fmt(flat(vr5.Position - p4).Magnitude))
end

-- ===== Case 2: Bulwark against a real bite =====
local function case2(atk, vic)
	note("--- Case 2: Bulwark against a real bite ---")
	if not ready(atk, vic) then return end
	local def = A.ByStage[5]
	setStage(atk, 5); setStage(vic, 5)
	local o = Vector3.new(0, 3.2, 60)
	place(atk, o, o + Vector3.new(0, 0, -1)); place(vic, o + Vector3.new(0, 0, -6), o + Vector3.new(0, 0, -12))
	task.wait(0.5)

	local d1 = biteOnce(atk, vic)
	check("control bite lands", d1 > 0.5, "drop " .. fmt(d1))
	heal(vic); gap()
	if d1 <= 0.5 then return end
	local _, vh = body(vic)
	local base = vh.WalkSpeed
	check("Bulwark fires", ability(vic))
	task.wait(0.3)
	check("Bulwark makes the user 20% slower", near(vh.WalkSpeed, base * def.SpeedMult, 0.1), "base " .. fmt(base) .. " now " .. fmt(vh.WalkSpeed))
	local d2 = biteOnce(atk, vic)
	check("a bite during Bulwark does 40% less damage", near(d2 / d1, def.TakenMult, 0.03), "bite " .. fmt(d2) .. " / control " .. fmt(d1) .. " = " .. fmt(d2 / d1))
	heal(vic)
	task.wait(def.Duration + 0.3)
	gap()
	local d3 = biteOnce(atk, vic)
	check("after Bulwark ends a bite does full damage again", near(d3 / d1, 1, 0.03), "bite " .. fmt(d3) .. " / control " .. fmt(d1) .. " = " .. fmt(d3 / d1))
	check("speed is back to normal", near(vh.WalkSpeed, base, 0.1), "now " .. fmt(vh.WalkSpeed))
	heal(vic)
end

-- ===== Case 3: Pounce bonus on a real hit =====
local function case3(atk, vic)
	note("--- Case 3: Pounce bonus on a real hit ---")
	if not ready(atk, vic) then return end
	local def = A.ByStage[3]
	setStage(atk, 3); setStage(vic, 3)
	local o = Vector3.new(0, 3.2, 60)
	place(atk, o, o + Vector3.new(0, 0, -1)); place(vic, o + Vector3.new(0, 0, -5), o + Vector3.new(0, 0, -12))
	task.wait(0.5)
	local d1 = biteOnce(atk, vic)
	check("control bite lands", d1 > 0.5, "drop " .. fmt(d1))
	heal(vic); gap()
	if d1 <= 0.5 then return end

	-- leap from 16 studs away, then bite
	place(vic, o + Vector3.new(0, 0, -16), o + Vector3.new(0, 0, -30))
	task.wait(0.4)
	check("Pounce fires", ability(atk))
	task.wait(def.Time + 0.2)
	check("the next-bite bonus is set", atk:GetAttribute("AbNextBiteMult") == def.NextBiteMult)
	local _, _, ar = body(atk)
	local _, _, vr = body(vic)
	note("after the leap the attacker is " .. fmt((flat(ar.Position - vr.Position)).Magnitude) .. " studs from the victim")
	local d2 = biteOnce(atk, vic)
	check("the first bite after the leap does x1.5", near(d2 / d1, def.NextBiteMult, 0.03), "bite " .. fmt(d2) .. " / control " .. fmt(d1) .. " = " .. fmt(d2 / d1))
	heal(vic); gap()
	local d3 = biteOnce(atk, vic)
	check("the bonus is used up: the next bite is normal", near(d3 / d1, 1, 0.03), "bite " .. fmt(d3) .. " / control " .. fmt(d1) .. " = " .. fmt(d3 / d1))
	heal(vic)

	-- the bonus expires if no bite lands in time
	setStage(atk, 3)
	place(atk, o, o + Vector3.new(0, 0, -1)); place(vic, o + Vector3.new(0, 0, -16), o + Vector3.new(0, 0, -30))
	task.wait(0.4)
	ability(atk)
	task.wait(def.Time + def.NextBiteWindow + 0.3)
	check("the unused bonus has expired", atk:GetAttribute("AbNextBiteMult") == nil)
	local d4 = biteOnce(atk, vic)
	if d4 > 0.5 then
		check("a late bite is normal", near(d4 / d1, 1, 0.03), "bite " .. fmt(d4) .. " / control " .. fmt(d1) .. " = " .. fmt(d4 / d1))
	else
		note("the late bite was out of reach after the leap, so only the expiry itself was checked")
	end
	heal(vic)
end

-- The scheduled world boss encounter starts FirstSpawnDelay seconds after the server starts (a WarningTime warning, then the boss),
-- then every SpawnInterval. Case 4 spawns its own debug boss, so it must not overlap a scheduled encounter.
local function bossConflict()
	local B = Config.Boss
	if workspace:FindFirstChild("HollowKing") then return "the Hollow King is active right now" end
	local sinceFirst = workspace.DistributedGameTime - B.FirstSpawnDelay
	if sinceFirst < 0 then
		if -sinceFirst < 90 then return string.format("a scheduled boss encounter starts in about %d s", -sinceFirst) end
	else
		local into = sinceFirst % B.SpawnInterval
		if into < B.WarningTime + B.Duration + 30 then return "a scheduled boss encounter should be running now" end
		local untilNext = B.SpawnInterval - into
		if untilNext < 90 then return string.format("a scheduled boss encounter starts in about %d s", untilNext) end
	end
	return nil
end

-- ===== Case 4: boss reward split when a Stomp contributes damage =====
-- seam (test-only, used by the self-test): {conflict = function() -> string?, fault = function()} replaces the boss-schedule check and
-- runs right after the heal loop and the debug boss attributes are set.
local function case4(stomper, biter, seam)
	note("--- Case 4: boss reward split with Stomp damage ---")
	for _, p in ipairs({stomper, biter}) do
		if p.UserId > 0 then
			check("case 4 only runs for test players (negative UserId): the reward would be saved to a real account", false, p.Name .. " has UserId " .. p.UserId)
			return
		end
	end
	local conflict = (seam and seam.conflict or bossConflict)()
	if conflict then
		check("no scheduled boss encounter overlaps case 4", false, conflict .. ". Run case 4 within the first 150 s of the server, or after about 520 s")
		return
	end
	if not ready(stomper, biter) then return end
	setStage(stomper, 6)
	setStage(biter, 1)
	-- Every XP increase during the case is recorded per player, so the boss payout (always the largest, at least MinRewardXP) can be told
	-- apart from orb or kill XP that arrives meanwhile. The XP attribute is floor(XP), so deltas are exact to within 1.
	local deltas = {[stomper] = {}, [biter] = {}}
	local conns = {}
	local mult = {}
	for _, p in ipairs({stomper, biter}) do mult[p] = BOSS_REWARD_USES_MUTATION_MULT and xpMult(p) or 1 end
	local function payout(p) local m = 0; for _, d in ipairs(deltas[p]) do m = math.max(m, d) end return m end
	local function otherXP(p) local sum = 0; for _, d in ipairs(deltas[p]) do sum += d end return sum - payout(p) end

	-- From here on this case changes shared state: a heal loop (the boss attacks, so both players are kept alive) and the debug boss
	-- attributes (left set, the next boss of the session would be this 40-health, 60 s one). withCleanup undoes both on every exit.
	local healing = false
	local function cleanup()
		healing = false
		for _, c in ipairs(conns) do c:Disconnect() end
		table.clear(conns)
		workspace:SetAttribute("DebugBossHealth", nil)
		workspace:SetAttribute("DebugBossDuration", nil)
		workspace:SetAttribute("DebugBoss", nil)
	end
	withCleanup(function()
		healing = true
		task.spawn(function() while healing do heal(stomper); heal(biter); task.wait(0.2) end end)
		for _, p in ipairs({stomper, biter}) do
			local last = p:GetAttribute("XP") or 0
			table.insert(conns, p:GetAttributeChangedSignal("XP"):Connect(function()
				local now = p:GetAttribute("XP") or 0
				if now > last then table.insert(deltas[p], now - last) end
				last = now
			end))
		end
		workspace:SetAttribute("DebugBossHealth", 40)
		workspace:SetAttribute("DebugBossDuration", 60)
		workspace:SetAttribute("DebugBoss", true)
		if seam and seam.fault then seam.fault() end

		local boss
		waitFor(function() boss = workspace:FindFirstChild("HollowKing"); return boss ~= nil end, 20)
		check("the debug boss spawned", boss ~= nil)
		if not boss then return end
		task.wait(Config.Boss.RiseTime + 1.5)
		local center = boss:GetPivot().Position
		place(stomper, Vector3.new(center.X + 20, 3.2, center.Z), Vector3.new(center.X, 3.2, center.Z))
		place(biter, Vector3.new(center.X - 9, 3.2, center.Z), Vector3.new(center.X, 3.2, center.Z))
		task.wait(0.4)

		local function bossHealth() return (boss.Parent and boss:GetAttribute("Health")) or 0 end
		-- The boss health attribute is broadcast a few times a second, so poll for the drop instead of waiting a fixed time.
		local function dropped(prev) return waitFor(function() return bossHealth() < prev - 0.001 end, 2.5) end
		local h0 = bossHealth()
		check("boss starts at 40 health", near(h0, 40, 0.01), "health " .. tostring(h0))
		check("Tremor Stomp fires at the boss", ability(stomper))
		dropped(h0)
		local h1 = bossHealth()
		local dStomp = h0 - h1
		check("the stomp hurt the boss", dStomp > 0, "health " .. tostring(h0) .. " -> " .. tostring(h1))
		local dBite, tries = 0, 0
		while bossHealth() > 0 and tries < 12 do
			local before = bossHealth()
			press(biter, "TestBite")
			dropped(before)
			task.wait(0.8) -- longer than the bite cooldown
			dBite += before - bossHealth()
			tries += 1
		end
		check("the boss was defeated", bossHealth() <= 0, "health " .. tostring(bossHealth()) .. " after " .. tries .. " bites")
		note(string.format("measured damage: stomper %s, biter %s, total %s", fmt(dStomp), fmt(dBite), fmt(dStomp + dBite)))

		-- rewards arrive when the encounter ends
		waitFor(function() return payout(stomper) >= Config.Boss.MinRewardXP and payout(biter) >= Config.Boss.MinRewardXP end, 12)
		healing = false
		local total = dStomp + dBite
		local gotS, gotB = payout(stomper), payout(biter)
		local expS = BossService.RewardFor(dStomp, total, true, 2)
		local expB = BossService.RewardFor(dBite, total, true, 2)
		local pool = BossService.RewardPool(2)
		note(string.format("boss payout: stomper %d (RewardFor %d x %.2f %s), biter %d (RewardFor %d x %.2f %s); other XP meanwhile: stomper %d, biter %d",
			gotS, expS, mult[stomper], tostring(stomper:GetAttribute("Mutation") or ""), gotB, expB, mult[biter], tostring(biter:GetAttribute("Mutation") or ""), otherXP(stomper), otherXP(biter)))
		check("both players were paid", gotS > 0 and gotB > 0, "stomper " .. gotS .. ", biter " .. gotB)
		check("the stomper (Stomp damage only) got at least the minimum reward", gotS >= Config.Boss.MinRewardXP, "got " .. gotS)
		check("the biter got more (bigger damage share)", gotB > gotS, "biter " .. gotB .. " vs stomper " .. gotS)
		check("the stomper's payout is RewardFor(its damage) x its XP multiplier", math.abs(gotS - expS * mult[stomper]) <= 1.01, "got " .. gotS .. " expected " .. fmt(expS * mult[stomper]))
		check("the biter's payout is RewardFor(its damage) x its XP multiplier", math.abs(gotB - expB * mult[biter]) <= 1.01, "got " .. gotB .. " expected " .. fmt(expB * mult[biter]))
		check("payouts before mutation multipliers stay within the pool", gotS / mult[stomper] + gotB / mult[biter] <= pool + 2, "base total " .. fmt(gotS / mult[stomper] + gotB / mult[biter]) .. " of " .. pool)
		if gotS + gotB > pool then
			note(string.format("the total actually paid (%d) is above the %d pool because of mutation multipliers: by design the pool is a base-XP budget and AddXP applies XPMult to boss rewards", gotS + gotB, pool))
		end
	end, cleanup)
end

-- ===== Self-test of the harness (CASE = "selftest"): needs no players =====
-- A stand-in for a Player with just what the cases use, publishing the ability attributes the way AbilityService does.
local function fakePlayer(name, userId)
	local attrs = {}
	local model = Instance.new("Model")
	model.Name = name
	local hum = Instance.new("Humanoid")
	hum.Parent = model
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Parent = model
	local p = {Name = name, UserId = userId, Character = model}
	local signals, live = {}, 0
	function p:GetAttributeChangedSignal(k)
		signals[k] = signals[k] or Instance.new("BindableEvent")
		local ev = signals[k]
		return {Connect = function(_, f)
			live += 1
			local c = ev.Event:Connect(f)
			return {Disconnect = function() if c.Connected then live -= 1 end c:Disconnect() end}
		end}
	end
	function p.Live() return live end
	function p:SetAttribute(k, v)
		local changed = attrs[k] ~= v
		attrs[k] = v
		if changed and signals[k] then signals[k]:Fire() end
		if k == "Stage" and A.ByStage[v] then
			attrs.AbilityName = A.ByStage[v].Name
			attrs.AbilityReadyAt = 0
		end
	end
	function p:GetAttribute(k) return attrs[k] end
	return p
end

local function selftest()
	note("--- Self-test: the harness must clean up after an error ---")
	-- withCleanup itself
	local log = {}
	withCleanup(function() table.insert(log, "body") end, function() table.insert(log, "cleanup") end)
	check("withCleanup runs the cleanup after a normal body", table.concat(log, ",") == "body,cleanup", table.concat(log, ","))
	log = {}
	withCleanup(function() table.insert(log, "body"); return end, function() table.insert(log, "cleanup") end)
	check("withCleanup runs the cleanup after an early return", table.concat(log, ",") == "body,cleanup", table.concat(log, ","))
	log = {}
	local ok, err = pcall(withCleanup, function() table.insert(log, "body"); error("boom", 0) end, function() table.insert(log, "cleanup") end)
	check("withCleanup runs the cleanup when the body errors, and rethrows the error", not ok and err == "boom" and table.concat(log, ",") == "body,cleanup", tostring(err) .. " / " .. table.concat(log, ","))

	-- case 4 with an error injected right after its heal loop and debug attributes are set
	local s, b = fakePlayer("SelfTestStomper", -101), fakePlayer("SelfTestBiter", -102)
	local _, hum = body(s)
	local attrsSet, loopRunning, listening = false, false, false
	local ok4, err4 = pcall(case4, s, b, {
		conflict = function() return nil end, -- ignore the scheduled boss encounter
		fault = function()
			attrsSet = workspace:GetAttribute("DebugBossHealth") == 40 and workspace:GetAttribute("DebugBossDuration") == 60
			hum.Health = 10
			task.wait(0.5)
			loopRunning = hum.Health == hum.MaxHealth -- the heal loop restored it, so it is running
			listening = s.Live() > 0 and b.Live() > 0
			error("injected fault", 0)
		end,
	})
	check("the fault was injected after the debug attributes were set", attrsSet)
	check("the fault was injected while the heal loop was running", loopRunning)
	check("the fault was injected while the XP listeners were connected", listening)
	check("the injected error still reaches the caller", not ok4 and tostring(err4):find("injected fault", 1, true) ~= nil, tostring(err4))
	check("DebugBossHealth is cleared after the error", workspace:GetAttribute("DebugBossHealth") == nil, tostring(workspace:GetAttribute("DebugBossHealth")))
	check("DebugBossDuration is cleared after the error", workspace:GetAttribute("DebugBossDuration") == nil, tostring(workspace:GetAttribute("DebugBossDuration")))
	check("DebugBoss is not left set after the error", workspace:GetAttribute("DebugBoss") ~= true, tostring(workspace:GetAttribute("DebugBoss")))
	check("the XP listeners were disconnected after the error", s.Live() == 0 and b.Live() == 0, "live: " .. s.Live() .. ", " .. b.Live())
	hum.Health = 10
	task.wait(0.7) -- three heal ticks, if the loop were still running
	check("the heal loop stopped after the error", hum.Health == 10, "health is " .. fmt(hum.Health) .. " (the loop is still healing)")
	workspace:SetAttribute("DebugBossHealth", nil)
	workspace:SetAttribute("DebugBossDuration", nil)
	workspace:SetAttribute("DebugBoss", nil)
	for _, p in ipairs({s, b}) do p.Character:Destroy() end
end

if CASE == "selftest" then
	selftest()
	return finish()
end

local list = Players:GetPlayers()
table.sort(list, function(a, b) return a.Name < b.Name end)
if #list < 2 then
	table.insert(out, "ABORT: need two players. Use Test > Start Test Session > Server and Clients with 2 players.")
	fails += 1
	return finish()
end
local P1, P2 = list[1], list[2]
note("players: " .. P1.Name .. " (UserId " .. P1.UserId .. ") and " .. P2.Name .. " (UserId " .. P2.UserId .. ")")
local origStage = {[P1] = P1:GetAttribute("Stage"), [P2] = P2:GetAttribute("Stage")}

local cases = {
	function() case1(P1, P2) end,
	function() case2(P1, P2) end,
	function() case3(P1, P2) end,
	function() case4(P1, P2) end,
}
for i, fn in ipairs(cases) do
	if CASE == 0 or CASE == i then
		local ok, err = pcall(fn)
		if not ok then check("case " .. i .. " ran without an error", false, tostring(err)) end
	end
end
restore(origStage)
note("stages restored; evolving from the case 4 reward (if it ran) replaces the stage override anyway")
return finish()
