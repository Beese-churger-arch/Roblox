local Players = game:GetService("Players")
local Modules = script.Parent:WaitForChild("Modules")
local DataService = require(Modules.DataService)
local Progression = require(Modules.Progression)
local OrbService = require(Modules.OrbService)
local CombatService = require(Modules.CombatService)
local BossService = require(Modules.BossService)
local EventService = require(Modules.EventService)

Players.PlayerAdded:Connect(function(player)
	task.spawn(Progression.SetupPlayer, player)
end)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(Progression.SetupPlayer, player)
end

Players.PlayerRemoving:Connect(function(player)
	DataService.Release(player)
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		DataService.Save(player)
	end
end)

task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			DataService.Save(player)
		end
	end
end)

OrbService.Start()
CombatService.Start()
EventService.Start()
BossService.Start()
