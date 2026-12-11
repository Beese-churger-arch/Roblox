-- Active abilities: one per stage, tied to the current form (Config.Abilities). The client only sends a parameterless
-- request; the server owns cooldowns, movement and effects. Pure rules are at the top and are tested in tests/AbilityTests.lua.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Config = require(RS:WaitForChild("Config"))
local Progression = require(script.Parent.Progression)
local CombatService = require(script.Parent.CombatService)
local Remotes = RS:WaitForChild("Remotes")
local A = Config.Abilities

local AbilityService = {}
local state = {}      -- [player] = {ReadyAt = os.clock() time, Token = n, Aura = Part?}
local slowToken = {}  -- [player] = n

-- Player attributes that carry active effects (read by Progression.GetStats, CombatService and BossService).
local EFFECT_ATTRS = {"AbSpeedMult", "AbBiteMult", "AbBiteCooldownMult", "AbTakenMult", "AbNextBiteMult", "AbNextBiteUntil"}

local function radiusOf(stage)
	return 1.2 * Config.Stages[stage].Scale
end

-- ===== Pure rules =====

-- A request may arrive up to CooldownSlack seconds early (network jitter); anything earlier is rejected.
function AbilityService.CanUse(readyAt, now)
	return readyAt == nil or now >= readyAt - A.CooldownSlack
end

-- How far a dash, leap, blink or knockback may travel: the wanted distance, shortened to stop `margin` before a hit.
function AbilityService.ClampDistance(wanted, hitDistance, margin)
	if hitDistance == nil then return wanted end
	return math.clamp(hitDistance - margin, 0, wanted)
end

function AbilityService.HorizontalDir(v)
	local flat = Vector3.new(v.X, 0, v.Z)
	if flat.Magnitude < 1e-4 then return nil end
	return flat.Unit
end

-- Position along a line of length `dist` that rises and falls by `height` (0 = flat). a runs from 0 to 1.
function AbilityService.ArcPoint(start, dir, dist, height, a)
	return start + dir * (dist * a) + Vector3.new(0, height * 4 * a * (1 - a), 0)
end

-- Candidates (from CombatService.Candidates) that a stomp at `center` can hurt. Stage gap and spawn shield rules apply.
function AbilityService.StompTargets(stage, center, candidates, radius)
	local list = {}
	for _, c in ipairs(candidates) do
		local reach = radius + (c.Radius or radiusOf(c.Stage))
		if (c.Position - center).Magnitude <= reach and CombatService.CanHurt(stage, c) == "Hit" then
			table.insert(list, c)
		end
	end
	return list
end

function AbilityService.StompDamage(bite, frac, target)
	return bite * frac * (1 - (target.Defense or 0)) * (target.TakenMult or 1)
end

-- ===== Helpers =====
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

local function publish(player, stage, remaining)
	local def = A.ByStage[stage]
	player:SetAttribute("AbilityName", def.Name)
	player:SetAttribute("AbilityCooldown", def.Cooldown)
	player:SetAttribute("AbilityReadyAt", workspace:GetServerTimeNow() + (remaining or 0)) -- server time, the client reads it with GetServerTimeNow
end

local function clearSlow(player)
	slowToken[player] = (slowToken[player] or 0) + 1
	player:SetAttribute("AbSlowMult", nil)
	Progression.RefreshSpeed(player)
end

local function clearEffects(player)
	for _, name in ipairs(EFFECT_ATTRS) do
		player:SetAttribute(name, nil)
	end
	local s = state[player]
	if s then
		s.Token += 1
		if s.Aura then
			s.Aura:Destroy()
			s.Aura = nil
		end
	end
	Progression.RefreshSpeed(player)
end

local function flash(position, color, size)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.one * (size or 3)
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.35
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Position = position
	p.Parent = workspace
	Debris:AddItem(p, 0.2)
end

local function shockwave(center, radius, color)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.3, 2, 2)
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.25
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CFrame = CFrame.new(center.X, 0.45, center.Z) * CFrame.Angles(0, 0, math.rad(90))
	p.Parent = workspace
	TweenService:Create(p, TweenInfo.new(0.4), {Size = Vector3.new(0.3, radius * 2, radius * 2), Transparency = 1}):Play()
	Debris:AddItem(p, 0.5)
end

-- A thin neon ring around the creature's feet for the length of a buff.
local function aura(player, char, hrp, stage, duration)
	local s = state[player]
	if s.Aura then s.Aura:Destroy() end
	local size = radiusOf(stage) * 2.6
	local ring = Instance.new("Part")
	ring.Name = "AbilityAura"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.25, size, size)
	ring.Material = Enum.Material.Neon
	ring.Color = Config.Stages[stage].Color
	ring.Transparency = 0.4
	ring.CanCollide = false
	ring.CanTouch = false
	ring.CanQuery = false
	ring.Massless = true
	ring.CFrame = hrp.CFrame * CFrame.new(0, -2.8, 0) * CFrame.Angles(0, 0, math.rad(90))
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = ring
	weld.Parent = ring
	ring.Parent = char
	Debris:AddItem(ring, duration + 0.2)
	s.Aura = ring
end

-- Distance a body at hrp can travel along d before something solid (a wall, another creature) is within `margin`.
local function clearDistance(char, hrp, d, wanted, margin)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {char}
	params.RespectCanCollide = true
	local hit = workspace:Raycast(hrp.Position, d * (wanted + margin), params)
	return AbilityService.ClampDistance(wanted, hit and hit.Distance or nil, margin)
end

-- Moves a character over `duration` seconds from where it is now, along d for dist studs (optionally arcing up by `arc`).
-- Network ownership is taken by the server for the move so a client cannot fight it, then handed back.
local function lunge(char, hrp, d, dist, duration, arc)
	if dist < 0.05 then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local start = hrp.Position
	pcall(function() hrp:SetNetworkOwner(nil) end)
	task.spawn(function()
		local t0 = os.clock()
		while hrp.Parent and hum and hum.Health > 0 do
			local a = math.clamp((os.clock() - t0) / duration, 0, 1)
			local pos = AbilityService.ArcPoint(start, d, dist, arc, a)
			hrp.CFrame = CFrame.lookAt(pos, pos + d)
			if a >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		if hrp.Parent then
			hrp.AssemblyLinearVelocity = Vector3.zero
			pcall(function() hrp:SetNetworkOwnershipAuto() end)
		end
	end)
end

-- ===== Ability kinds. ctx = {Char, Hum, Hrp, Stage} =====
local KINDS = {}

KINDS.Dash = function(player, ctx, def)
	local d = AbilityService.HorizontalDir(ctx.Hrp.CFrame.LookVector)
	if not d then return end
	flash(ctx.Hrp.Position, Config.Stages[ctx.Stage].Color)
	lunge(ctx.Char, ctx.Hrp, d, clearDistance(ctx.Char, ctx.Hrp, d, def.Distance, radiusOf(ctx.Stage)), def.Time, 0)
end

KINDS.Blink = function(player, ctx, def)
	local d = AbilityService.HorizontalDir(ctx.Hrp.CFrame.LookVector)
	if not d then return end
	local color = Config.Stages[ctx.Stage].Color
	local dist = clearDistance(ctx.Char, ctx.Hrp, d, def.Distance, radiusOf(ctx.Stage))
	flash(ctx.Hrp.Position, color, 5)
	ctx.Char:PivotTo(ctx.Char:GetPivot() + d * dist)
	flash(ctx.Hrp.Position, color, 5)
end

KINDS.Leap = function(player, ctx, def)
	local d = AbilityService.HorizontalDir(ctx.Hrp.CFrame.LookVector)
	if not d then return end
	flash(ctx.Hrp.Position, Config.Stages[ctx.Stage].Color)
	lunge(ctx.Char, ctx.Hrp, d, clearDistance(ctx.Char, ctx.Hrp, d, def.Distance, radiusOf(ctx.Stage)), def.Time, def.Arc or 0)
	-- the next bite that lands within the window hits harder (consumed in CombatService)
	local window = def.Time + def.NextBiteWindow
	player:SetAttribute("AbNextBiteMult", def.NextBiteMult)
	player:SetAttribute("AbNextBiteUntil", os.clock() + window)
	local s = state[player]
	s.Token += 1
	local mine = s.Token
	task.delay(window, function()
		if state[player] and state[player].Token == mine then clearEffects(player) end
	end)
end

KINDS.Buff = function(player, ctx, def)
	local s = state[player]
	s.Token += 1
	local mine = s.Token
	player:SetAttribute("AbSpeedMult", def.SpeedMult)
	player:SetAttribute("AbBiteMult", def.BiteMult)
	player:SetAttribute("AbBiteCooldownMult", def.BiteCooldownMult)
	player:SetAttribute("AbTakenMult", def.TakenMult)
	Progression.RefreshSpeed(player)
	aura(player, ctx.Char, ctx.Hrp, ctx.Stage, def.Duration)
	task.delay(def.Duration, function()
		if state[player] and state[player].Token == mine then clearEffects(player) end
	end)
end

KINDS.Stomp = function(player, ctx, def)
	CombatService.EndProtection(ctx.Char) -- attacking ends your own spawn shield, like a bite
	local now = os.clock()
	local center = ctx.Hrp.Position
	local stats = Progression.GetStats(player)
	shockwave(center, def.Radius, Config.Stages[ctx.Stage].Color)
	if not stats then return end
	for _, c in ipairs(AbilityService.StompTargets(ctx.Stage, center, CombatService.Candidates(player, ctx.Stage), def.Radius)) do
		local damage = AbilityService.StompDamage(stats.Bite, def.DamageFrac, c)
		if CombatService.DealDamage(player, ctx.Stage, c, damage, now) and c.Player then
			local victim = c.Player
			local vchar, _, vhrp, vstage = getFighter(victim)
			if vchar then
				local d = AbilityService.HorizontalDir(vhrp.Position - center) or AbilityService.HorizontalDir(ctx.Hrp.CFrame.LookVector)
				if d then
					lunge(vchar, vhrp, d, clearDistance(vchar, vhrp, d, def.KnockbackDistance, radiusOf(vstage)), def.KnockbackTime, 0)
				end
				clearSlow(victim)
				victim:SetAttribute("AbSlowMult", def.SlowMult)
				Progression.RefreshSpeed(victim)
				local mine = slowToken[victim]
				task.delay(def.SlowDuration, function()
					if slowToken[victim] == mine then clearSlow(victim) end
				end)
			end
		end
	end
end

-- ===== Activation =====
-- Validates and runs the ability for the player's current stage. Returns true if it fired.
function AbilityService.Activate(player)
	local s = state[player]
	if not s then return false end
	local char, hum, hrp, stage = getFighter(player)
	if not char then return false end
	local def = A.ByStage[stage]
	local kind = def and KINDS[def.Kind]
	if not kind then return false end
	local now = os.clock()
	if not AbilityService.CanUse(s.ReadyAt, now) then return false end
	s.ReadyAt = now + def.Cooldown
	publish(player, stage, def.Cooldown)
	kind(player, {Char = char, Hum = hum, Hrp = hrp, Stage = stage}, def)
	return true
end

local function onStage(player)
	local stage = player:GetAttribute("Stage")
	local s = state[player]
	if not s or not stage or not A.ByStage[stage] then return end
	clearEffects(player)
	clearSlow(player)
	s.ReadyAt = 0 -- a new form brings a new ability, ready at once
	publish(player, stage, 0)
end

local function setup(player)
	state[player] = {ReadyAt = 0, Token = 0}
	if RunService:IsStudio() then
		-- Studio-only test hook (like DebugBoss): a server script presses the ability as this player by bumping the attribute.
		player:GetAttributeChangedSignal("TestAbility"):Connect(function() AbilityService.Activate(player) end)
	end
	player:GetAttributeChangedSignal("Stage"):Connect(function() onStage(player) end)
	onStage(player) -- the Stage attribute may already be set
	local function onCharacter(char)
		clearEffects(player)
		clearSlow(player)
		local hum = char:WaitForChild("Humanoid", 10)
		if hum then
			hum.Died:Connect(function()
				clearEffects(player)
				clearSlow(player)
			end)
		end
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter, player.Character) end
end

function AbilityService.Start()
	local remote = Remotes:FindFirstChild("Ability")
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = "Ability"
		remote.Parent = Remotes
	end
	remote.OnServerEvent:Connect(function(player)
		AbilityService.Activate(player)
	end)
	Players.PlayerAdded:Connect(setup)
	for _, p in ipairs(Players:GetPlayers()) do
		setup(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		state[p] = nil
		slowToken[p] = nil
	end)
end

return AbilityService
