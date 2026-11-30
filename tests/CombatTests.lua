-- Combat rule tests. Run in a Studio PLAY session on the server (fresh Config), e.g. via the command bar
-- on the server data model or the MCP execute_luau tool with datamodel_type = Server.
local CS = require(game.ServerScriptService.Modules.CombatService)
local results, fails = {}, 0
local function check(name, cond)
	if not cond then fails += 1 end
	table.insert(results, (cond and "PASS " or "FAIL ") .. name)
end
local O = Vector3.zero
local function cand(stage, dist, extra)
	local c = {Player = "s" .. stage .. "@" .. dist, Stage = stage, Position = Vector3.new(dist, 0, 0)}
	for k, v in pairs(extra or {}) do c[k] = v end
	return c
end
local function atk(stage, last, alive, bite)
	return {Stage = stage, Position = O, Alive = alive ~= false, LastBite = last, Bite = bite or 10}
end

-- Range boundary (stage1 vs stage1 reach = 4 + 1.2 + 1.2 = 6.4; avoid the exact float edge)
check("range: inside at 6.39", CS.ResolveBite(atk(1), {cand(1, 6.39)}, 100).Result == "Hit")
check("range: outside at 6.41", CS.ResolveBite(atk(1), {cand(1, 6.41)}, 100).Result == "Miss")

-- Cooldown boundary (0.6s with 10% tolerance = 0.54s)
check("cooldown: 0.53s since last bite rejected", CS.ResolveBite(atk(1, 99.47), {cand(1, 5)}, 100).Result == "Cooldown")
check("cooldown: 0.55s since last bite accepted", CS.ResolveBite(atk(1, 99.45), {cand(1, 5)}, 100).Result == "Hit")
check("cooldown: first bite ever accepted", CS.ResolveBite(atk(1, nil), {cand(1, 5)}, 100).Result == "Hit")

-- Stage gap 2 vs 3, both directions
check("gap 2 allowed (attacker smaller)", CS.ResolveBite(atk(1), {cand(3, 6)}, 100).Result == "Hit")
check("gap 2 allowed (attacker bigger)", CS.ResolveBite(atk(3), {cand(1, 6)}, 100).Result == "Hit")
check("gap 3 blocked (attacker smaller)", CS.ResolveBite(atk(1), {cand(4, 6)}, 100).Result == "Blocked")
check("gap 3 blocked (attacker bigger)", CS.ResolveBite(atk(4), {cand(1, 6)}, 100).Result == "Blocked")

-- Dead / respawning attacker
local dead = CS.ResolveBite(atk(1, nil, false), {cand(1, 5)}, 100)
check("dead attacker rejected", dead.Result == "Dead" and not CS.ConsumesBite[dead.Result])

-- Protected targets
check("shielded target alone -> Shielded", CS.ResolveBite(atk(1), {cand(1, 5, {Protected = true})}, 100).Result == "Shielded")
local mixed = CS.ResolveBite(atk(1), {cand(1, 4, {Protected = true}), cand(1, 6)}, 100)
check("shielded nearest, valid farther -> valid target hit", mixed.Result == "Hit" and mixed.Target.Position.X == 6)

-- Damage and defense
check("damage with 3% defense = 19.4", math.abs(CS.ResolveBite(atk(1, nil, true, 20), {cand(1, 5, {Defense = 0.03})}, 100).Damage - 19.4) < 1e-6)

-- Boss candidate ignores gap and shield; uses its own radius
check("boss in reach (radius 10) hit at 15", CS.ResolveBite(atk(1), {{Boss = true, Position = Vector3.new(15, 0, 0), Radius = 10, Stage = 1}}, 100).Result == "Hit")
check("boss out of reach at 16", CS.ResolveBite(atk(1), {{Boss = true, Position = Vector3.new(16, 0, 0), Radius = 10, Stage = 1}}, 100).Result == "Miss")
check("boss hit by a stage 8 attacker", CS.ResolveBite(atk(8), {{Boss = true, Position = Vector3.new(15, 0, 0), Radius = 10, Stage = 8}}, 100).Result == "Hit")

-- Repeated requests with the same cooldown bookkeeping the server uses
local last, seq = nil, {}
for _, now in ipairs({0, 0.1, 0.2, 0.6, 0.7, 1.3}) do
	local r = CS.ResolveBite(atk(1, last), {cand(1, 5)}, now)
	table.insert(seq, r.Result)
	if CS.ConsumesBite[r.Result] then last = now end
end
check("spam sequence = Hit,Cooldown,Cooldown,Hit,Cooldown,Hit", table.concat(seq, ",") == "Hit,Cooldown,Cooldown,Hit,Cooldown,Hit")

-- Feedback mapping
check("feedback: Blocked/Shielded map, others silent",
	CS.FeedbackFor("Blocked") == "Blocked" and CS.FeedbackFor("Shielded") == "Shielded"
	and CS.FeedbackFor("Hit") == nil and CS.FeedbackFor("Miss") == nil and CS.FeedbackFor("Cooldown") == nil and CS.FeedbackFor("Dead") == nil)

-- Kill credit window (10s)
check("kill credit at exactly 10s", CS.HasKillCredit(100, 110))
check("no kill credit at 10.01s", not CS.HasKillCredit(100, 110.01))
check("no kill credit without a recorded hit", not CS.HasKillCredit(nil, 110))

-- Kill XP + repeat window
local hist = {}
local xp, rep = CS.RegisterKill(hist, 1, 2, 3, 3, 0)
check("first kill pays 90, not repeat", xp == 90 and not rep)
xp, rep = CS.RegisterKill(hist, 1, 2, 3, 3, 60)
check("same victim at 60s pays 0 (repeat)", xp == 0 and rep)
xp, rep = CS.RegisterKill(hist, 1, 3, 3, 3, 61)
check("different victim still pays", xp == 90 and not rep)
xp, rep = CS.RegisterKill(hist, 1, 2, 3, 3, 170)
check("window refreshes on each kill (170s still repeat)", xp == 0 and rep)
xp, rep = CS.RegisterKill(hist, 1, 2, 3, 3, 300)
check("pays again after a full quiet window", xp == 90 and not rep)
check("2 stages below pays 25% (stage 2: 15)", (CS.RegisterKill({}, 9, 8, 4, 2, 0)) == 15)

table.insert(results, string.format("--- %d checks, %d failed ---", #results, fails))
return table.concat(results, "\n")
