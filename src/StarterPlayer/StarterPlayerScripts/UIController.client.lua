-- Claude-owned wiring. Reads game state (Player attributes, Humanoid health, remotes) and calls the views.
-- Views own all visuals; a view that errors or lacks a required function is replaced by a no-op and a warning,
-- so a styling mistake can never break the game.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Config = require(RS:WaitForChild("Config"))
local UI = RS:WaitForChild("UI")
local Layout = require(UI:WaitForChild("Layout"))
local Remotes = RS:WaitForChild("Remotes")
local BiteRemote = Remotes:WaitForChild("Bite")
local Feedback = Remotes:WaitForChild("CombatFeedback")
local EvolveNotice = Remotes:WaitForChild("EvolveNotice")
local WorldEvent = Remotes:WaitForChild("WorldEvent")
local AbilityRemote = Remotes:WaitForChild("Ability")
local player = Players.LocalPlayer

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local regions = Layout.CreateRoot(player)

local REQUIRED = {
	EvolutionPlate = {"Set", "Celebrate"},
	HealthBar = {"Set"},
	CombatFeedback = {"HitNumber", "Damaged", "Message"},
	BossBar = {"Show", "SetHealth", "SetTime", "Hide"},
	EventBanner = {"Show"},
	AbilityChip = {"Set"},
}

local noop = setmetatable({}, {__index = function() return function() end end})

-- Removes anything a failed view added to the UI so a half-built view never lingers on screen.
local function discardSince(before)
	for _, d in ipairs(regions.Gui:GetDescendants()) do
		if not before[d] then pcall(function() d:Destroy() end) end
	end
end

local function loadView(name)
	local before = {}
	for _, d in ipairs(regions.Gui:GetDescendants()) do before[d] = true end
	local ok, view = pcall(function()
		return require(UI.Views[name]).Create(regions)
	end)
	if not ok then
		warn("[UI] view " .. name .. " failed to load: " .. tostring(view))
		discardSince(before)
		return noop
	end
	for _, fn in ipairs(REQUIRED[name]) do
		if type(view[fn]) ~= "function" then
			warn("[UI] view " .. name .. " is missing function " .. fn)
			discardSince(before)
			return noop
		end
	end
	return view
end

local plate = loadView("EvolutionPlate")
local health = loadView("HealthBar")
local combat = loadView("CombatFeedback")
local boss = loadView("BossBar")
local banner = loadView("EventBanner")
local abilityChip = loadView("AbilityChip")

-- A view function that errors is logged and skipped, never allowed to break the game.
local function call(view, fn, ...)
	local ok, err = pcall(view[fn], ...)
	if not ok then warn("[UI] " .. fn .. " failed: " .. tostring(err)) end
end

-- ===== Evolution plate state =====
local function bonusText(bonus)
	local parts = {}
	if bonus.Bite then table.insert(parts, string.format("+%d%% bite", bonus.Bite * 100)) end
	if bonus.Defense then table.insert(parts, string.format("+%d%% defense", bonus.Defense * 100)) end
	if bonus.Speed then table.insert(parts, string.format("+%d%% speed", bonus.Speed * 100)) end
	return table.concat(parts, ", ")
end

local function plateState()
	local stage = player:GetAttribute("Stage") or 1
	local s = Config.Stages[stage]
	local aff = player:GetAttribute("Affinity") or ""
	local biome = aff ~= "" and Config.Biomes[aff] or nil
	local xp = player:GetAttribute("XP") or 0
	local base = player:GetAttribute("StageXP") or 0
	local nextXP = player:GetAttribute("NextXP") or base
	local isMax = nextXP <= base
	return {
		Stage = stage,
		StageName = player:GetAttribute("StageName") or s.Name,
		StageColor = s.Color,
		XP = xp, StageXP = base, NextXP = nextXP, IsMax = isMax,
		Fraction = isMax and 1 or math.clamp((xp - base) / (nextXP - base), 0, 1),
		Mutation = player:GetAttribute("Mutation") or "",
		Affinity = aff,
		AffinityName = biome and biome.DisplayName or "",
		AffinityColor = biome and biome.Color or Color3.new(1, 1, 1),
		AffinityBonusText = biome and bonusText(biome.Bonus) or "",
	}
end

local function refreshPlate()
	local s = plateState()
	call(plate, "Set", s)
	player.CameraMinZoomDistance = 10 + s.Stage * 3
	player.CameraMaxZoomDistance = 40 + s.Stage * 14
end
player.AttributeChanged:Connect(refreshPlate)
refreshPlate()

EvolveNotice.OnClientEvent:Connect(function(stage, name, mutation)
	call(plate, "Celebrate", {Stage = stage, StageName = name, StageColor = Config.Stages[stage].Color, Mutation = mutation})
end)

-- ===== Health =====
local function hookCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	local function update() call(health, "Set", hum.Health, hum.MaxHealth) end
	update()
	hum.HealthChanged:Connect(update)
	hum:GetPropertyChangedSignal("MaxHealth"):Connect(update)
end
player.CharacterAdded:Connect(hookCharacter)
if player.Character then task.spawn(hookCharacter, player.Character) end

-- ===== Combat feedback =====
Feedback.OnClientEvent:Connect(function(kind, a, b, c2)
	if kind == "Hit" then
		call(combat, "HitNumber", a)
	elseif kind == "Damaged" then
		call(combat, "Damaged")
	elseif kind == "Blocked" then
		call(combat, "Message", "Blocked", "Too far apart to fight!")
	elseif kind == "Shielded" then
		call(combat, "Message", "Shielded", "Target is protected!")
	elseif kind == "Kill" then
		if c2 then
			call(combat, "Message", "RepeatKill", "DEVOURED " .. a .. "  (repeat kill: no XP)")
		else
			call(combat, "Message", "Kill", "DEVOURED " .. a .. "  +" .. b .. " XP")
		end
	end
end)

-- ===== Bite input: F, click, or the on-screen button on mobile =====
local lastPress = 0
ContextActionService:BindAction("Bite", function(_, state)
	if state == Enum.UserInputState.Begin and os.clock() - lastPress > 0.25 then
		lastPress = os.clock()
		BiteRemote:FireServer()
	end
	return Enum.ContextActionResult.Pass
end, true, Enum.KeyCode.F, Enum.UserInputType.MouseButton1)
ContextActionService:SetTitle("Bite", "BITE")
call(combat, "Message", "Hint", "Click or press F to bite", 8)

-- ===== Stage ability: E, or the on-screen button on mobile. The server owns cooldown and effects. =====
local ABILITY_KEY = Enum.KeyCode[Config.Abilities.Key]
local keyLabel = UserInputService.KeyboardEnabled and Config.Abilities.Key or ""

local function abilityState()
	local readyAt = player:GetAttribute("AbilityReadyAt") or 0
	return {
		Name = player:GetAttribute("AbilityName") or "",
		Key = keyLabel,
		Remaining = math.max(0, readyAt - workspace:GetServerTimeNow()),
		Cooldown = player:GetAttribute("AbilityCooldown") or 0,
	}
end

local lastAbilityPress = 0
ContextActionService:BindAction("Ability", function(_, state)
	if state == Enum.UserInputState.Begin and os.clock() - lastAbilityPress > 0.25 then
		lastAbilityPress = os.clock()
		AbilityRemote:FireServer()
	end
	return Enum.ContextActionResult.Sink
end, true, ABILITY_KEY)
ContextActionService:SetTitle("Ability", "USE")

-- Touch: Roblox stacks action buttons by default, which put this one over the bottom HUD. Place it directly above BITE instead
-- (same size and parent, so it follows BITE on any phone and orientation), clear of the centered HUD and the jump button.
if UserInputService.TouchEnabled then
	task.spawn(function()
		local bite, ability
		for _ = 1, 50 do
			bite, ability = ContextActionService:GetButton("Bite"), ContextActionService:GetButton("Ability")
			if bite and ability then break end
			task.wait(0.1)
		end
		if not (bite and ability) then return end
		local placing = false
		local function place()
			if placing then return end
			placing = true
			ability.Size = bite.Size
			ability.Position = UDim2.new(bite.Position.X.Scale, bite.Position.X.Offset,
				bite.Position.Y.Scale, bite.Position.Y.Offset - bite.AbsoluteSize.Y - 8)
			placing = false
		end
		place()
		bite:GetPropertyChangedSignal("Position"):Connect(place)
		bite:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	end)
end

task.spawn(function()
	while true do
		local s = abilityState()
		call(abilityChip, "Set", s)
		-- short title: a long one wraps and clips in the round touch button
		ContextActionService:SetTitle("Ability", s.Remaining > 0.05 and tostring(math.ceil(s.Remaining)) or "USE")
		task.wait(0.1)
	end
end)

-- ===== World events (boss and banners) =====
local warnToken, bossToken = 0, 0

WorldEvent.OnClientEvent:Connect(function(kind, a, b, c2)
	if kind == "Banner" then
		call(banner, "Show", "Surge", a, c2 or 6, b)
	elseif kind == "Warning" then
		warnToken += 1
		local token = warnToken
		task.spawn(function()
			for s = a, 1, -1 do
				if token ~= warnToken then return end
				call(banner, "Show", "Warning", string.upper(b) .. " AWAKENS IN " .. s .. "s", 1.3)
				task.wait(1)
			end
		end)
	elseif kind == "Spawn" then
		warnToken += 1
		bossToken += 1
		local token = bossToken
		call(boss, "Show", a, b, c2)
		call(banner, "Show", "Boss", string.upper(a) .. " HAS AWAKENED!", 3)
		local endsAt = os.clock() + c2
		task.spawn(function()
			while token == bossToken do
				call(boss, "SetTime", endsAt - os.clock())
				task.wait(0.25)
			end
		end)
	elseif kind == "Health" then
		call(boss, "SetHealth", a, b)
	elseif kind == "End" then
		bossToken += 1
		call(boss, "Hide")
		if a == "Defeated" then
			call(banner, "Show", "Result", "THE BOSS FALLS!  +" .. b .. " XP  (" .. c2 .. "% of the damage)", 5)
		else
			call(banner, "Show", "Escaped", "THE BOSS ESCAPED...  +" .. b .. " XP", 5)
		end
	end
end)

-- ===== Studio-only UI preview: set workspace attribute DebugUIPreview = true =====
if RunService:IsStudio() then
	workspace:GetAttributeChangedSignal("DebugUIPreview"):Connect(function()
		if not workspace:GetAttribute("DebugUIPreview") then return end
		task.spawn(function()
			for stage = 1, #Config.Stages do
				local s = Config.Stages[stage]
				local nextXP = Config.Stages[stage + 1] and Config.Stages[stage + 1].XP or s.XP
				call(plate, "Set", {Stage = stage, StageName = s.Name, StageColor = s.Color, XP = s.XP + 40, StageXP = s.XP, NextXP = nextXP,
					IsMax = stage == #Config.Stages, Fraction = 0.5, Mutation = stage % 3 == 0 and "Volatile" or "",
					Affinity = stage % 2 == 0 and "Ice" or "", AffinityName = "Rimeglass", AffinityColor = Config.Biomes.Ice.Color, AffinityBonusText = "+3% defense"})
				call(health, "Set", 100 - stage * 10, 100)
				task.wait(0.5)
			end
			call(plate, "Celebrate", {Stage = 4, StageName = "Predator", StageColor = Config.Stages[4].Color, Mutation = "Celestial"})
			call(combat, "HitNumber", 30)
			call(combat, "Damaged")
			call(combat, "Message", "Blocked", "Too far apart to fight!")
			task.wait(1)
			call(banner, "Show", "Warning", "THE HOLLOW KING AWAKENS IN 60s", 2)
			call(boss, "Show", "The Hollow King", 2500, 180)
			call(boss, "SetHealth", 1500, 2500)
			call(boss, "SetTime", 95)
			task.wait(2.5)
			call(banner, "Show", "Surge", "ORB SURGE in Thunderreach!  2x XP for 30s", 2, Config.Biomes.Storm.Color)
			task.wait(2.5)
			call(banner, "Show", "Result", "THE BOSS FALLS!  +375 XP  (25% of the damage)", 2)
			call(boss, "Hide")
			workspace:SetAttribute("DebugUIPreview", false)
		end)
	end)
end
