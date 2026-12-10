local Players = game:GetService("Players")
local Modules = script.Parent:WaitForChild("Modules")
local DataService = require(Modules.DataService)
local Progression = require(Modules.Progression)
local OrbService = require(Modules.OrbService)
local CombatService = require(Modules.CombatService)
local BossService = require(Modules.BossService)
local EventService = require(Modules.EventService)
local AbilityService = require(Modules.AbilityService)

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

-- Studio only: set workspace attribute DebugResetSave = true to reset your saved character to a fresh Stage 1.
-- It backs the old record up first (Backup_P_<userid>_<time>) and then kicks you; press Play again.
if game:GetService("RunService"):IsStudio() then
	workspace:GetAttributeChangedSignal("DebugResetSave"):Connect(function()
		if not workspace:GetAttribute("DebugResetSave") then return end
		workspace:SetAttribute("DebugResetSave", false)
		for _, player in ipairs(Players:GetPlayers()) do
			local ok, backupKey = DataService.Reset(player)
			if ok then
				print("[Save] reset " .. player.Name .. "; backup at " .. backupKey)
				player:Kick("Save reset to a fresh Stage 1 character. Press Play again.")
			end
		end
	end)
end
CombatService.Start()
EventService.Start()
BossService.Start()
AbilityService.Start()
