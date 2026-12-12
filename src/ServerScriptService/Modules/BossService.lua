-- World boss framework. The Hollow King is the first boss; attacks are telegraphed, server-authoritative,
-- and damage players as a percentage of their max health so the fight scales across stages.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Config = require(RS:WaitForChild("Config"))
local Progression = require(script.Parent.Progression)
local Remotes = RS:WaitForChild("Remotes")
local WorldEvent = Remotes:WaitForChild("WorldEvent")
local Feedback = Remotes:WaitForChild("CombatFeedback")
local C = Config.Boss

local BossService = {}

local state = "Idle"        -- Idle | Warning | Active
local vulnerable = false
local bossHealth, bossMax = 0, 0
local bossModel = nil
local yaw = 0
local facingLocked = false
local contributions = {}    -- [userId] = damage dealt
local activeUntil = 0
local PIVOT = CFrame.new(0, 8, 2) -- body part offset from the model origin (ground point)

-- ===== Pure helpers (unit-testable) =====
function BossService.MaxHealthFor(playerCount)
	return C.BaseHealth + C.HealthPerPlayer * math.min(playerCount, C.MaxScaledPlayers)
end

function BossService.InCircle(center, pos, radius)
	return Vector3.new(pos.X - center.X, 0, pos.Z - center.Z).Magnitude <= radius
end

-- cf: boss ground CFrame (forward is -Z). Box extends `length` forward and `width` across.
function BossService.InFrontBox(cf, pos, length, width)
	local lp = cf:PointToObjectSpace(Vector3.new(pos.X, cf.Position.Y, pos.Z))
	return math.abs(lp.X) <= width / 2 and lp.Z <= 2 and lp.Z >= -length
end

-- The pool grows with the number of players who dealt damage (up to RewardPoolXP), so a lone winner
-- gets RewardPoolPerPlayerXP instead of the whole pool.
function BossService.RewardPool(participants)
	return math.min(C.RewardPoolXP, C.RewardPoolPerPlayerXP * math.max(participants, 1))
end

-- Everyone who dealt damage is guaranteed a base amount first, then the rest of the pool is split by damage share,
-- so the total of these base rewards can never exceed the pool: the pool is a budget of base XP. Progression.AddXP then applies each
-- player's mutation XP multiplier, by design (Game Bible, Mutations), so what is actually paid can be higher. The base is MinRewardXP, or pool / participants when the
-- pool is too small to give everyone the minimum (more than 15 participants).
function BossService.RewardFor(damage, total, defeated, participants)
	if damage <= 0 or total <= 0 then return 0 end
	participants = math.max(participants or 1, 1)
	local pool = BossService.RewardPool(participants)
	local base = math.min(C.MinRewardXP, math.floor(pool / participants))
	local xp = base + math.floor((pool - base * participants) * damage / total)
	if not defeated then xp = math.floor(xp * C.FailRewardMult) end
	return xp
end

-- Small servers take less boss damage (a lone player cannot spread the attacks around).
function BossService.DamageMultiplier(playerCount)
	local m = C.SmallGroupDamageMult
	return math.clamp(m + (1 - m) * (playerCount - 1) / (C.FullDamagePlayers - 1), m, 1)
end

-- ===== Public interface used by CombatService =====
function BossService.GetTarget()
	if state == "Active" and vulnerable and bossHealth > 0 then
		return {Position = C.Position + Vector3.new(0, 3, 0), Radius = C.Radius}
	end
	return nil
end

function BossService.Damage(player, amount)
	if state ~= "Active" or not vulnerable or bossHealth <= 0 then return end
	local dealt = math.min(amount, bossHealth)
	bossHealth -= dealt
	contributions[player.UserId] = (contributions[player.UserId] or 0) + dealt
end

-- ===== Model =====
local function buildBoss()
	local model = Instance.new("Model")
	model.Name = "HollowKing"
	local bone = Color3.fromRGB(210, 198, 170)
	local dark = Color3.fromRGB(58, 50, 66)
	local glow = Color3.fromRGB(150, 255, 90)

	local function part(shape, size, cf, color, material)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local function blob(size, cf, color, material)
		local p = part(Enum.PartType.Block, size, cf, color, material)
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
		return p
	end
	local function box(size, cf, color, material)
		return part(Enum.PartType.Block, size, cf, color, material)
	end

	local body = blob(Vector3.new(15, 11, 19), CFrame.new(0, 8, 2), dark)
	model.PrimaryPart = body
	blob(Vector3.new(9, 8, 10), CFrame.new(0, 6.5, 12), dark)
	box(Vector3.new(3, 3, 12), CFrame.new(0, 5, 20), dark)
	box(Vector3.new(2, 2, 10), CFrame.new(0, 4.5, 28), dark)
	blob(Vector3.new(8, 7, 9), CFrame.new(0, 11.5, -9), bone)
	box(Vector3.new(6, 1.6, 8), CFrame.new(0, 7.8, -10), bone)
	for i = -2, 2 do
		box(Vector3.new(0.6, 1.4, 0.6), CFrame.new(i * 1.1, 8.9, -13.4), bone)
	end
	for _, s in ipairs({-1, 1}) do
		blob(Vector3.new(1.8, 1.8, 1.8), CFrame.new(s * 1.8, 12.5, -12.7), glow, Enum.Material.Neon)
		box(Vector3.new(0.4, 0.4, 10), CFrame.new(s * 4, 11, 2), glow, Enum.Material.Neon)
		box(Vector3.new(3.5, 6, 3.5), CFrame.new(s * 6, 3, -3), dark)
		box(Vector3.new(3.5, 6, 3.5), CFrame.new(s * 6.5, 3, 9), dark)
		for z = -3, 9, 4 do
			box(Vector3.new(0.8, 6, 0.8), CFrame.new(s * 7, 8, z) * CFrame.Angles(0, 0, math.rad(s * -22)), bone)
		end
	end
	for z = -4, 10, 3 do
		box(Vector3.new(1, 5 + (z % 2), 1), CFrame.new(0, 14.5, z) * CFrame.Angles(math.rad(10), 0, 0), bone)
	end
	return model
end

local function place(offsetY)
	local cf = CFrame.new(C.Position + Vector3.new(0, offsetY, 0)) * CFrame.Angles(0, yaw, 0)
	bossModel:PivotTo(cf * PIVOT)
end

local function groundCFrame()
	return CFrame.new(C.Position) * CFrame.Angles(0, yaw, 0)
end

-- ===== Attacks =====
local function alivePlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			table.insert(list, {Player = p, Hum = hum, Root = hrp})
		end
	end
	return list
end

local function damagePlayers(predicate, pct)
	local mult = BossService.DamageMultiplier(#Players:GetPlayers())
	for _, f in ipairs(alivePlayers()) do
		if predicate(f.Root.Position) then
			f.Hum:TakeDamage(f.Hum.MaxHealth * pct * mult * (f.Player:GetAttribute("AbTakenMult") or 1))
			Feedback:FireClient(f.Player, "Damaged")
		end
	end
end

local function marker(shape, size, cf, color, transparency, lifetime)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Parent = workspace
	Debris:AddItem(p, lifetime)
	return p
end

local function discMarker(center, radius, color, transparency, lifetime)
	return marker(Enum.PartType.Cylinder, Vector3.new(0.3, radius * 2, radius * 2),
		CFrame.new(center.X, 0.45, center.Z) * CFrame.Angles(0, 0, math.rad(90)), color, transparency, lifetime)
end

local function shockwave(center, radius)
	local p = discMarker(center, 1, Color3.fromRGB(255, 240, 200), 0.2, 0.6)
	TweenService:Create(p, TweenInfo.new(0.4), {
		Size = Vector3.new(0.3, radius * 2, radius * 2), Transparency = 1,
	}):Play()
end

local function spawnZone(center, radius, duration)
	local disc = discMarker(center, radius, Color3.fromRGB(190, 60, 255), 0.55, duration + 0.5)
	task.spawn(function()
		local t = 0
		while t < duration and state == "Active" and disc.Parent do
			task.wait(0.5)
			t += 0.5
			damagePlayers(function(pos) return BossService.InCircle(center, pos, radius) end, C.Slam.ZoneTickPct * 0.5)
		end
		if disc.Parent then disc:Destroy() end
	end)
end

local function doSlam()
	local alive = alivePlayers()
	if #alive == 0 then return end
	local S = C.Slam
	local target = alive[math.random(#alive)]
	local center = Vector3.new(target.Root.Position.X, 0, target.Root.Position.Z)
	local tele = discMarker(center, S.Radius, Color3.fromRGB(255, 60, 60), 0.6, S.Telegraph)
	TweenService:Create(tele, TweenInfo.new(S.Telegraph), {Transparency = 0.25}):Play()
	task.wait(S.Telegraph)
	if state ~= "Active" then return end
	damagePlayers(function(pos) return BossService.InCircle(center, pos, S.Radius) end, S.DamagePct)
	shockwave(center, S.Radius)
	spawnZone(center, S.ZoneRadius, S.ZoneDuration)
end

local function doBite()
	local alive = alivePlayers()
	if #alive == 0 then return end
	local B = C.Bite
	local nearest, nd = alive[1], math.huge
	for _, f in ipairs(alive) do
		local d = (f.Root.Position - C.Position).Magnitude
		if d < nd then nearest, nd = f, d end
	end
	local dir = nearest.Root.Position - C.Position
	yaw = math.atan2(-dir.X, -dir.Z)
	facingLocked = true
	place(0)
	local cf = groundCFrame()
	local tele = marker(Enum.PartType.Block, Vector3.new(B.Width, 0.3, B.Length), cf * CFrame.new(0, 0.45, -B.Length / 2),
		Color3.fromRGB(255, 60, 60), 0.6, B.Telegraph)
	TweenService:Create(tele, TweenInfo.new(B.Telegraph), {Transparency = 0.25}):Play()
	task.wait(B.Telegraph)
	if state == "Active" then
		damagePlayers(function(pos) return BossService.InFrontBox(cf, pos, B.Length, B.Width) end, B.DamagePct)
		marker(Enum.PartType.Block, Vector3.new(B.Width, 0.3, B.Length), cf * CFrame.new(0, 0.5, -B.Length / 2),
			Color3.fromRGB(255, 240, 200), 0.3, 0.25)
	end
	facingLocked = false
end

-- ===== Encounter =====
local function sendTo(player, ...)
	WorldEvent:FireClient(player, ...)
end

local function runEncounter(warning)
	if state ~= "Idle" then return end
	state = "Warning"
	WorldEvent:FireAllClients("Warning", warning, C.Name)
	local remaining = warning
	while remaining > 0 do
		task.wait(1)
		remaining -= 1
		if remaining == 30 or remaining == 10 then
			WorldEvent:FireAllClients("Warning", remaining, C.Name)
		end
	end

	local studio = RunService:IsStudio()
	local count = #Players:GetPlayers()
	bossMax = (studio and workspace:GetAttribute("DebugBossHealth")) or BossService.MaxHealthFor(count)
	bossHealth = bossMax
	local duration = (studio and workspace:GetAttribute("DebugBossDuration")) or C.Duration
	contributions = {}
	vulnerable = false
	yaw = 0
	facingLocked = false

	bossModel = buildBoss()
	bossModel:SetAttribute("MaxHealth", bossMax)
	bossModel:SetAttribute("Health", bossHealth)
	bossModel.Parent = workspace
	place(-24)
	state = "Active"
	activeUntil = os.clock() + duration
	WorldEvent:FireAllClients("Spawn", C.Name, bossMax, duration)

	-- rise from beneath the arena
	local t0 = os.clock()
	while os.clock() - t0 < C.RiseTime do
		task.wait(0.05)
		local a = math.clamp((os.clock() - t0) / C.RiseTime, 0, 1)
		place(-24 * (1 - a))
	end
	place(0)
	vulnerable = true

	local attackCount = 0
	local nextAttack = os.clock() + 1.5
	local lastSent = -1
	local lastBroadcast = 0
	while state == "Active" and bossHealth > 0 and os.clock() < activeUntil do
		task.wait(0.1)
		if not facingLocked then
			local alive = alivePlayers()
			local nearest, nd = nil, math.huge
			for _, f in ipairs(alive) do
				local d = (f.Root.Position - C.Position).Magnitude
				if d < nd then nearest, nd = f, d end
			end
			if nearest then
				local dir = nearest.Root.Position - C.Position
				local goal = math.atan2(-dir.X, -dir.Z)
				local diff = (goal - yaw + math.pi) % (2 * math.pi) - math.pi
				yaw += diff * 0.2
				place(0)
			end
		end
		if os.clock() >= nextAttack then
			nextAttack = os.clock() + C.AttackInterval
			attackCount += 1
			task.spawn(attackCount % 2 == 1 and doSlam or doBite)
		end
		if bossHealth ~= lastSent and os.clock() - lastBroadcast >= 0.25 then
			lastSent = bossHealth
			lastBroadcast = os.clock()
			bossModel:SetAttribute("Health", bossHealth)
			WorldEvent:FireAllClients("Health", bossHealth, bossMax)
		end
	end

	-- resolve
	vulnerable = false
	local defeated = bossHealth <= 0
	bossModel:SetAttribute("Health", bossHealth)
	WorldEvent:FireAllClients("Health", bossHealth, bossMax)
	local total, participants = 0, 0
	for _, d in pairs(contributions) do
		total += d
		participants += 1
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local dmg = contributions[p.UserId] or 0
		local xp = BossService.RewardFor(dmg, total, defeated, participants)
		if xp > 0 then Progression.AddXP(p, xp) end
		sendTo(p, "End", defeated and "Defeated" or "Escaped", xp, total > 0 and math.floor(dmg / total * 100 + 0.5) or 0)
	end
	state = "Idle"

	-- sink back down
	local s0 = os.clock()
	while os.clock() - s0 < 2 do
		task.wait(0.05)
		place(-24 * math.clamp((os.clock() - s0) / 2, 0, 1))
	end
	bossModel:Destroy()
	bossModel = nil
end

function BossService.Start()
	task.spawn(function()
		task.wait(C.FirstSpawnDelay)
		while true do
			local nextStart = os.clock() + C.SpawnInterval
			if #Players:GetPlayers() >= C.MinPlayers then
				runEncounter(C.WarningTime)
			end
			task.wait(math.max(nextStart - os.clock(), 30))
		end
	end)
	Players.PlayerAdded:Connect(function(p)
		task.wait(4)
		if state == "Active" and p.Parent then
			sendTo(p, "Spawn", C.Name, bossMax, math.max(activeUntil - os.clock(), 0))
		end
	end)
	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal("DebugBoss"):Connect(function()
			if workspace:GetAttribute("DebugBoss") then
				workspace:SetAttribute("DebugBoss", false)
				task.spawn(runEncounter, 3)
			end
		end)
	end
end

return BossService
