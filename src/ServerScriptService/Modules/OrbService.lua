local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Progression = require(script.Parent.Progression)

local OrbService = {}
local rng = Random.new()
local folder

local function randomPoint(biome)
	local angle = rng:NextNumber(0, math.pi * 2)
	local r = math.sqrt(rng:NextNumber()) * (biome.Radius - 4)
	return biome.Position + Vector3.new(math.cos(angle) * r, 2.5, math.sin(angle) * r)
end

local function spawnOrb(key)
	local biome = Config.Biomes[key]
	local orb = Instance.new("Part")
	orb.Name = "Orb"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * 1.6
	orb.Material = Enum.Material.Neon
	orb.Color = biome.Color
	orb.Anchored = true
	orb.CanCollide = false
	orb.CanTouch = false
	orb.Position = randomPoint(biome)
	orb:SetAttribute("Biome", key)
	orb.Parent = folder
end

function OrbService.Start()
	folder = workspace:FindFirstChild("Orbs") or Instance.new("Folder")
	folder.Name = "Orbs"
	folder.Parent = workspace
	folder:ClearAllChildren()

	for key, biome in pairs(Config.Biomes) do
		for _ = 1, biome.OrbCount do
			spawnOrb(key)
		end
	end

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {folder}

	-- server-side collection: radius grows with creature size
	task.spawn(function()
		while true do
			task.wait(0.1)
			for _, player in ipairs(Players:GetPlayers()) do
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local stage = player:GetAttribute("Stage")
				if hum and hrp and hum.Health > 0 and stage then
					local radius = 3 + 1.4 * Config.Stages[stage].Scale
					for _, part in ipairs(workspace:GetPartBoundsInRadius(hrp.Position, radius, params)) do
						if part.Parent == folder and not part:GetAttribute("Taken") then
							part:SetAttribute("Taken", true)
							local key = part:GetAttribute("Biome")
							part:Destroy()
							Progression.AddXP(player, Config.Biomes[key].OrbXP, key)
							task.delay(Config.OrbRespawnTime, spawnOrb, key)
						end
					end
				end
			end
		end
	end)
end

return OrbService
