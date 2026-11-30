local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("Config"))
local OrbService = require(script.Parent.OrbService)
local WorldEvent = RS:WaitForChild("Remotes"):WaitForChild("WorldEvent")
local C = Config.Events.OrbSurge

local EventService = {}

local function surge()
	local keys = {}
	for key, biome in pairs(Config.Biomes) do
		if biome.Bonus then table.insert(keys, key) end
	end
	table.sort(keys)
	local key = keys[math.random(#keys)]
	local biome = Config.Biomes[key]
	OrbService.Surge(key, C.Count, C.Duration, C.XPMult)
	WorldEvent:FireAllClients("Banner", string.format("ORB SURGE in %s!  %dx XP for %ds", biome.DisplayName, C.XPMult, C.Duration), biome.Color, 8)
end

function EventService.Start()
	task.spawn(function()
		task.wait(C.FirstDelay)
		while true do
			if #Players:GetPlayers() > 0 then surge() end
			task.wait(C.Interval)
		end
	end)
	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal("DebugSurge"):Connect(function()
			if workspace:GetAttribute("DebugSurge") then
				workspace:SetAttribute("DebugSurge", false)
				surge()
			end
		end)
	end
end

return EventService
