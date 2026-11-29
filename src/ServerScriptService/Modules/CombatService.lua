local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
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

-- Pure helper: picks the nearest valid target. candidates = {{Player, Stage, Position, Protected}, ...}
-- Returns best, blocked (stage gap), shielded (spawn protection)
function CombatService.ChooseTarget(myStage, myPos, candidates)
	local best, bestDist = nil, math.huge
	local blocked, shielded = false, false
	for _, c in ipairs(candidates) do
		local dist = (c.Position - myPos).Magnitude
		local reach = C.BiteReach + radiusOf(myStage) + radiusOf(c.Stage)
		if dist <= reach then
			if math.abs(c.Stage - myStage) >= C.StageGap then
				blocked = true
			elseif c.Protected then
				shielded = true
			elseif dist < bestDist then
				best, bestDist = c, dist
			end
		end
	end
	return best, blocked, shielded
end

-- Pure helper: XP for a kill. Anti-farming: weaker victims pay less, repeat victims pay nothing.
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
	local killerStage = killer:GetAttribute("Stage") or 1
	local now = os.clock()
	local per = recentKills[killer.UserId]
	if not per then
		per = {}
		recentKills[killer.UserId] = per
	end
	local last = per[victim.UserId]
	local isRepeat = last ~= nil and now - last < C.RepeatKillWindow
	per[victim.UserId] = now

	Progression.AddKill(killer)
	local xp = CombatService.KillXP(killerStage, victimStage, isRepeat)
	if xp > 0 then
		Progression.AddXP(killer, xp)
	end
	Feedback:FireClient(killer, "Kill", victim.DisplayName, xp, isRepeat)
end

local function onBite(player)
	local now = os.clock()
	if lastBite[player] and now - lastBite[player] < C.BiteCooldown * 0.9 then return end
	local char, hum, hrp, stage = getFighter(player)
	if not char then return end
	lastBite[player] = now
	endProtection(char) -- biting ends your own spawn shield

	local stats = Progression.GetStats(player)
	if not stats then return end

	local candidates = {}
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			local oc, _, ohrp, ostage = getFighter(other)
			if oc then
				table.insert(candidates, {Player = other, Stage = ostage, Position = ohrp.Position, Protected = oc:GetAttribute("Protected") == true})
			end
		end
	end

	local target, blocked, shielded = CombatService.ChooseTarget(stage, hrp.Position, candidates)
	if not target then
		if blocked then
			Feedback:FireClient(player, "Blocked")
		elseif shielded then
			Feedback:FireClient(player, "Shielded")
		end
		return
	end

	local tchar = target.Player.Character
	local thum = tchar and tchar:FindFirstChildOfClass("Humanoid")
	if not thum or thum.Health <= 0 then return end
	local victimStats = Progression.GetStats(target.Player)
	local dmg = stats.Bite * (1 - (victimStats and victimStats.Defense or 0))

	tchar:SetAttribute("LastAttacker", player.UserId)
	tchar:SetAttribute("LastHitTime", now)
	thum:TakeDamage(dmg)
	flash(target.Position, Config.Stages[stage].Color)
	Feedback:FireClient(player, "Hit", math.floor(dmg + 0.5))
	Feedback:FireClient(target.Player, "Damaged")
end

local function onCharacter(player, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	protect(char)
	hum.Died:Connect(function()
		local victimStage = player:GetAttribute("Stage") or 1
		local killerId = char:GetAttribute("LastAttacker")
		local t = char:GetAttribute("LastHitTime")
		if C.DeathXPLoss > 0 then
			Progression.RemoveXP(player, C.DeathXPLoss)
		end
		if killerId and t and os.clock() - t <= C.KillCredit then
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

return CombatService
