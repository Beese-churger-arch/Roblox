local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local CreatureVisual = require(script.Parent.CreatureVisual)
local EvolveNotice = RS:WaitForChild("Remotes"):WaitForChild("EvolveNotice")

local Progression = {}

function Progression.StageFromXP(xp)
	local idx = 1
	for i, s in ipairs(Config.Stages) do
		if xp >= s.XP then idx = i end
	end
	return idx
end
local stageFromXP = Progression.StageFromXP

local function getMutation(name)
	for _, m in ipairs(Config.Mutations) do
		if m.Name == name then return m end
	end
	return nil
end

local function rollMutation()
	local r = math.random() * 100
	local c = 0
	for _, m in ipairs(Config.Mutations) do
		c += m.Chance
		if r < c then return m.Name end
	end
	return ""
end

local function computeAffinity(data)
	local best, bestCount, tie = "", 0, false
	for key, biome in pairs(Config.Biomes) do
		if biome.Bonus then
			local n = data.Orbs[key] or 0
			if n > bestCount then
				best, bestCount, tie = key, n, false
			elseif n == bestCount and n > 0 then
				tie = true
			end
		end
	end
	if bestCount < Config.AffinityMinOrbs or tie then
		return data.Affinity
	end
	return best
end

-- Combat-relevant stats for a player (used by character setup and, later, combat)
function Progression.GetStats(player)
	local data = DataService.Get(player)
	if not data then return nil end
	local stage = stageFromXP(data.XP)
	local s = Config.Stages[stage]
	local m = getMutation(data.Mutation)
	local biome = data.Affinity ~= "" and Config.Biomes[data.Affinity] or nil
	local bonus = biome and biome.Bonus or {}
	local speedB = (m and m.Speed or 0) + (bonus.Speed or 0)
	local biteB = (m and m.Bite or 0) + (bonus.Bite or 0)
	return {
		Stage = stage,
		Scale = s.Scale,
		MaxHealth = s.Health,
		WalkSpeed = s.Speed * (1 + speedB) * (player:GetAttribute("AbSpeedMult") or 1) * (player:GetAttribute("AbSlowMult") or 1),
		Bite = s.Bite * (1 + biteB),
		Defense = bonus.Defense or 0,
	}
end

-- Re-applies WalkSpeed (ability buffs and slows are Player attributes read by GetStats).
function Progression.RefreshSpeed(player)
	local stats = Progression.GetStats(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if stats and hum then hum.WalkSpeed = stats.WalkSpeed end
end

local function publish(player)
	local data = DataService.Get(player)
	if not data then return end
	local stage = stageFromXP(data.XP)
	local s = Config.Stages[stage]
	local nextS = Config.Stages[stage + 1]
	player:SetAttribute("XP", math.floor(data.XP))
	player:SetAttribute("Stage", stage)
	player:SetAttribute("StageName", s.Name)
	player:SetAttribute("StageXP", s.XP)
	player:SetAttribute("NextXP", nextS and nextS.XP or s.XP)
	player:SetAttribute("Mutation", data.Mutation)
	player:SetAttribute("Affinity", data.Affinity)
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Stage.Value = stage
		ls.Kills.Value = data.Kills
		ls.XP.Value = math.floor(data.XP)
	end
end

function Progression.ApplyCharacter(player, healFull)
	local character = player.Character
	local data = DataService.Get(player)
	if not character or not data then return end
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local stats = Progression.GetStats(player)
	local ratio = hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 1
	hum.MaxHealth = stats.MaxHealth
	hum.Health = healFull and stats.MaxHealth or math.max(1, stats.MaxHealth * ratio)
	hum.WalkSpeed = stats.WalkSpeed
	CreatureVisual.Apply(character, stats.Stage, data.Mutation, data.Affinity)
end

function Progression.AddXP(player, amount, biomeKey)
	local data = DataService.Get(player)
	if not data then return end
	local m = getMutation(data.Mutation)
	local oldStage = stageFromXP(data.XP)
	data.XP += amount * (m and m.XPMult or 1)
	if biomeKey then
		data.Orbs[biomeKey] = (data.Orbs[biomeKey] or 0) + 1
	end
	local newStage = stageFromXP(data.XP)
	if newStage > oldStage then
		local rolled = ""
		for _ = oldStage + 1, newStage do
			if data.Mutation == "" then
				local r = rollMutation()
				if r ~= "" then
					data.Mutation = r
					rolled = r
				end
			end
		end
		data.Affinity = computeAffinity(data)
		publish(player)
		Progression.ApplyCharacter(player, true)
		EvolveNotice:FireClient(player, newStage, Config.Stages[newStage].Name, rolled)
	else
		publish(player)
	end
end

-- Removes a fraction of the XP progress inside the current stage. Never drops a stage.
function Progression.RemoveXP(player, fraction)
	local data = DataService.Get(player)
	if not data then return end
	local s = Config.Stages[stageFromXP(data.XP)]
	local progress = data.XP - s.XP
	data.XP -= progress * math.clamp(fraction, 0, 1)
	publish(player)
end

function Progression.AddKill(player)
	local data = DataService.Get(player)
	if not data then return end
	data.Kills += 1
	publish(player)
end

function Progression.SetupPlayer(player)
	DataService.Load(player)

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, n in ipairs({"Stage", "Kills", "XP"}) do
		local v = Instance.new("IntValue")
		v.Name = n
		v.Parent = ls
	end
	ls.Parent = player
	publish(player)

	local function onCharacter(char)
		char:WaitForChild("Humanoid")
		char:WaitForChild("HumanoidRootPart")
		task.wait(0.1)
		if player.Character == char then
			Progression.ApplyCharacter(player, true)
		end
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

return Progression
