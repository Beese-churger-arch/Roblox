local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("Config"))
local Progression = require(script.Parent.Progression)
local Remotes = RS:WaitForChild("Remotes")
local BiteRemote = Remotes:WaitForChild("Bite")
local Feedback = Remotes:WaitForChild("CombatFeedback")
local C = Config.Combat

local CombatService = {}
local lastBite = {}     -- [player] = os.clock() of last accepted bite
local recentKills = {}  -- [killerUserId] = {[victimUserId] = os.clock()}

local function radiusOf(stage)
	return 1.2 * Config.Stages[stage].Scale
end

-- ===== Pure rules (unit-testable without players) =====

-- Can a creature of `myStage` hurt candidate c? Bosses ignore the stage gap and shields.
-- Returns "Hit", "Blocked" (stage gap) or "Shielded" (spawn protection). Shared by bites and abilities.
function CombatService.CanHurt(myStage, c)
	if c.Boss then return "Hit" end
	if math.abs(c.Stage - myStage) >= C.StageGap then return "Blocked" end
	if c.Protected then return "Shielded" end
	return "Hit"
end

-- candidates: {{Player, Stage, Position, Protected, Defense, TakenMult, Boss, Radius}, ...}
-- Returns best, blocked (stage gap), shielded (spawn protection). Bosses ignore the stage gap and shields.
function CombatService.ChooseTarget(myStage, myPos, candidates)
	local best, bestDist = nil, math.huge
	local blocked, shielded = false, false
	for _, c in ipairs(candidates) do
		local dist = (c.Position - myPos).Magnitude
		local reach = C.BiteReach + radiusOf(myStage) + (c.Radius or radiusOf(c.Stage))
		if dist <= reach then
			local verdict = CombatService.CanHurt(myStage, c)
			if verdict == "Blocked" then
				blocked = true
			elseif verdict == "Shielded" then
				shielded = true
			elseif dist < bestDist then
				best, bestDist = c, dist
			end
		end
	end
	return best, blocked, shielded
end

-- attacker: {Stage, Position, Alive, LastBite, Bite, CooldownMult}. Returns {Result, Target, Damage}.
-- CooldownMult < 1 shortens the bite cooldown (Frenzy); a target's TakenMult < 1 reduces damage taken (Bulwark).
-- Result: Dead | Cooldown | Hit | Blocked | Shielded | Miss
function CombatService.ResolveBite(attacker, candidates, now)
	if not attacker.Alive then return {Result = "Dead"} end
	if attacker.LastBite and now - attacker.LastBite < C.BiteCooldown * (attacker.CooldownMult or 1) * 0.9 then
		return {Result = "Cooldown"}
	end
	local target, blocked, shielded = CombatService.ChooseTarget(attacker.Stage, attacker.Position, candidates)
	if target then
		return {Result = "Hit", Target = target, Damage = attacker.Bite * (1 - (target.Defense or 0)) * (target.TakenMult or 1)}
	end
	if blocked then return {Result = "Blocked"} end
	if shielded then return {Result = "Shielded"} end
	return {Result = "Miss"}
end

-- Results that use up the bite (start the cooldown and end the attacker's own spawn shield)
CombatService.ConsumesBite = {Hit = true, Blocked = true, Shielded = true, Miss = true}

-- Client feedback kind for non-hit results (nil = no message)
function CombatService.FeedbackFor(result)
	if result == "Blocked" then return "Blocked" end
	if result == "Shielded" then return "Shielded" end
	return nil
end

-- A pending "next bite" bonus (Pounce) applies only while now <= untilTime. Returns the damage multiplier.
function CombatService.PendingBonus(mult, untilTime, now)
	if mult and untilTime and now <= untilTime then return mult end
	return 1
end

-- Does a death count as a kill for the last attacker?
function CombatService.HasKillCredit(lastHitTime, now)
	return lastHitTime ~= nil and now - lastHitTime <= C.KillCredit
end

function CombatService.KillXP(killerStage, victimStage, isRepeat)
	if isRepeat then return 0 end
	local mult = 1
	local diff = killerStage - victimStage
	if diff >= 2 then
		mult = C.KillXPMultTwoBelow
	elseif diff == 1 then
		mult = C.KillXPMultOneBelow
	end
	return math.floor(C.KillXPPerStage * victimStage * mult)
end

-- Records a kill in `history` and returns xp, isRepeat. The kill itself always counts on the leaderboard.
function CombatService.RegisterKill(history, killerId, victimId, killerStage, victimStage, now)
	local per = history[killerId]
	if not per then
		per = {}
		history[killerId] = per
	end
	local last = per[victimId]
	local isRepeat = last ~= nil and now - last < C.RepeatKillWindow
	per[victimId] = now
	return CombatService.KillXP(killerStage, victimStage, isRepeat), isRepeat
end

-- ===== Runtime =====

local function getBossService()
	local m = script.Parent:FindFirstChild("BossService")
	return m and require(m) or nil
end

local function getFighter(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local stage = player:GetAttribute("Stage")
	if char and hum and hrp and stage and hum.Health > 0 then
		return char, hum, hrp, stage
	end
	return nil
end

local function endProtection(char)
	if char:GetAttribute("Protected") then
		char:SetAttribute("Protected", false)
		local ff = char:FindFirstChild("SpawnShield")
		if ff then ff:Destroy() end
	end
end

local function protect(char)
	char:SetAttribute("Protected", true)
	local ff = Instance.new("ForceField")
	ff.Name = "SpawnShield"
	ff.Visible = true
	ff.Parent = char
	task.delay(C.RespawnProtection, function()
		if char.Parent then endProtection(char) end
	end)
end

local function flash(position, color)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.one * 3
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.3
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Position = position
	p.Parent = workspace
	Debris:AddItem(p, 0.15)
end

local function awardKill(killer, victim, victimStage)
	local xp, isRepeat = CombatService.RegisterKill(recentKills, killer.UserId, victim.UserId, killer:GetAttribute("Stage") or 1, victimStage, os.clock())
	Progression.AddKill(killer)
	if xp > 0 then
		Progression.AddXP(killer, xp)
	end
	Feedback:FireClient(killer, "Kill", victim.DisplayName, xp, isRepeat)
end

-- Candidates a bite or ability by `player` can hit: other living players, plus the boss while it is vulnerable.
function CombatService.Candidates(player, stage)
	local candidates = {}
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			local oc, _, ohrp, ostage = getFighter(other)
			if oc then
				local ostats = Progression.GetStats(other)
				table.insert(candidates, {Player = other, Stage = ostage, Position = ohrp.Position,
					Protected = oc:GetAttribute("Protected") == true, Defense = ostats and ostats.Defense or 0,
					TakenMult = other:GetAttribute("AbTakenMult") or 1})
			end
		end
	end
	local Boss = getBossService()
	local bossTarget = Boss and Boss.GetTarget()
	if bossTarget then
		table.insert(candidates, {Boss = true, Position = bossTarget.Position, Radius = bossTarget.Radius, Stage = stage, Defense = 0})
	end
	return candidates
end

-- Applies a landed hit: feedback, then boss damage, or player damage with kill credit. Returns true if damage was applied.
function CombatService.DealDamage(attacker, stage, target, damage, now)
	flash(target.Position, Config.Stages[stage].Color)
	Feedback:FireClient(attacker, "Hit", math.floor(damage + 0.5))
	if target.Boss then
		local Boss = getBossService()
		if Boss then Boss.Damage(attacker, damage) end
		return true
	end
	local tchar = target.Player.Character
	local thum = tchar and tchar:FindFirstChildOfClass("Humanoid")
	if not thum or thum.Health <= 0 then return false end
	tchar:SetAttribute("LastAttacker", attacker.UserId)
	tchar:SetAttribute("LastHitTime", now)
	thum:TakeDamage(damage)
	Feedback:FireClient(target.Player, "Damaged")
	return true
end

local function onBite(player)
	local now = os.clock()
	local char, _, hrp, stage = getFighter(player)
	if not char then return end
	local stats = Progression.GetStats(player)
	if not stats then return end

	local res = CombatService.ResolveBite(
		{Stage = stage, Position = hrp.Position, Alive = true, LastBite = lastBite[player],
			Bite = stats.Bite * (player:GetAttribute("AbBiteMult") or 1),
			CooldownMult = player:GetAttribute("AbBiteCooldownMult") or 1},
		CombatService.Candidates(player, stage), now)
	if not CombatService.ConsumesBite[res.Result] then return end
	lastBite[player] = now
	endProtection(char) -- biting ends your own spawn shield

	if res.Result == "Hit" then
		local damage = res.Damage
		local bonus = CombatService.PendingBonus(player:GetAttribute("AbNextBiteMult"), player:GetAttribute("AbNextBiteUntil"), now)
		if bonus ~= 1 then -- Pounce: the next bite after the leap hits harder, once
			damage *= bonus
			player:SetAttribute("AbNextBiteMult", nil)
			player:SetAttribute("AbNextBiteUntil", nil)
		end
		CombatService.DealDamage(player, stage, res.Target, damage, now)
	else
		local fb = CombatService.FeedbackFor(res.Result)
		if fb then Feedback:FireClient(player, fb) end
	end
end

local function onCharacter(player, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	protect(char)
	hum.Died:Connect(function()
		local victimStage = player:GetAttribute("Stage") or 1
		local killerId = char:GetAttribute("LastAttacker")
		if C.DeathXPLoss > 0 then
			Progression.RemoveXP(player, C.DeathXPLoss)
		end
		if killerId and CombatService.HasKillCredit(char:GetAttribute("LastHitTime"), os.clock()) then
			local killer = Players:GetPlayerByUserId(killerId)
			if killer and killer ~= player then
				awardKill(killer, player, victimStage)
			end
		end
	end)
end

function CombatService.Start()
	Players.RespawnTime = C.RespawnTime
	BiteRemote.OnServerEvent:Connect(onBite)

	local function setup(player)
		if RunService:IsStudio() then
			-- Studio-only test hook (like DebugBoss): a server script presses the bite as this player by bumping the attribute.
			-- Clients cannot set server attributes, and this does not exist outside Studio.
			player:GetAttributeChangedSignal("TestBite"):Connect(function() onBite(player) end)
		end
		player.CharacterAdded:Connect(function(char)
			onCharacter(player, char)
		end)
		if player.Character then
			task.spawn(onCharacter, player, player.Character)
		end
	end
	Players.PlayerAdded:Connect(setup)
	for _, p in ipairs(Players:GetPlayers()) do
		setup(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		lastBite[p] = nil
		recentKills[p.UserId] = nil
	end)
end

CombatService.EndProtection = endProtection -- abilities that attack end the spawn shield like a bite does

return CombatService
