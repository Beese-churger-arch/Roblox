-- One-time Studio command-bar / MCP script that builds the static arena, spawn and lighting.
-- Run in Edit mode. Safe to re-run (it replaces Workspace.Arena).
local ws = workspace
local base = ws:FindFirstChild("Baseplate")
base.Anchored = true
base.Color = Color3.fromRGB(70, 82, 90)
base.Material = Enum.Material.Slate
base.Position = Vector3.new(0, -base.Size.Y / 2, 0) -- top surface at y = 0

local arena = ws:FindFirstChild("Arena")
if arena then arena:Destroy() end
arena = Instance.new("Folder")
arena.Name = "Arena"
arena.Parent = ws

local Config = require(game:GetService("ReplicatedStorage").Config)
for key, biome in pairs(Config.Biomes) do
	local disc = Instance.new("Part")
	disc.Name = key .. "Zone"
	disc.Shape = Enum.PartType.Cylinder
	disc.Anchored = true
	disc.CanCollide = true
	disc.Material = Enum.Material.SmoothPlastic
	disc.Color = biome.Color:Lerp(Color3.new(0, 0, 0), 0.6)
	disc.Size = Vector3.new(0.4, biome.Radius * 2, biome.Radius * 2)
	disc.CFrame = CFrame.new(biome.Position.X, 0.2, biome.Position.Z) * CFrame.Angles(0, 0, math.rad(90))
	disc.Parent = arena

	local rim = Instance.new("Part")
	rim.Name = key .. "Rim"
	rim.Shape = Enum.PartType.Cylinder
	rim.Anchored = true
	rim.CanCollide = false
	rim.Material = Enum.Material.Neon
	rim.Color = biome.Color
	rim.Size = Vector3.new(0.3, biome.Radius * 2 + 1.5, biome.Radius * 2 + 1.5)
	rim.CFrame = CFrame.new(biome.Position.X, 0.05, biome.Position.Z) * CFrame.Angles(0, 0, math.rad(90))
	rim.Parent = arena
end

-- spawn in the Cradle
local spawn = ws:FindFirstChildOfClass("SpawnLocation")
if spawn then
	spawn.Position = Vector3.new(0, 0.5, 0)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Duration = 0
	spawn.Neutral = true
end

-- mood lighting
local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 15.5  -- bright enough that dark creature bodies stay readable
Lighting.Brightness = 3
Lighting.Ambient = Color3.fromRGB(110, 115, 130)
Lighting.OutdoorAmbient = Color3.fromRGB(130, 135, 150)
local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
bloom.Intensity = 0.7
bloom.Size = 24
bloom.Threshold = 1.2
bloom.Parent = Lighting
