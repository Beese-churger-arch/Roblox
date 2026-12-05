-- DataStore save/load round trip. Run in a Studio PLAY session on the SERVER data model
-- (MCP execute_luau, datamodel_type = Server). Needs Game Settings > Security > "Enable Studio Access to API Services".
-- Uses a fake player id (-90210), so it never touches a real player's save, and removes its record afterwards.
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("PrimalShiftData_v1")
local KEY = "P_-90210"
local out, fails = {}, 0
local function check(name, cond) if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name) end

local ok, err = pcall(function() return store:GetAsync(KEY) end)
if not ok then
	return "SAVE TEST BLOCKED: " .. tostring(err) .. "\nEnable Studio Access to API Services (Game Settings > Security) and make sure the place is published."
end

local DS = require(game.ServerScriptService.Modules.DataService)
local fake = {UserId = -90210, Name = "SaveTestUser"}
local data = DS.Load(fake)
check("a new key loads defaults and can save", data.XP == 0 and data.Mutation == "" and data._noSave == false)

data.XP, data.Kills, data.Mutation, data.Affinity, data.Orbs.Volcano = 777.5, 3, "Volatile", "Ice", 12
DS.Save(fake)
DS.Release(fake)
local again = DS.Load(fake)
check("XP, Kills, Mutation, Affinity and orb counts survive save + reload",
	again.XP == 777.5 and again.Kills == 3 and again.Mutation == "Volatile" and again.Affinity == "Ice" and again.Orbs.Volcano == 12)
check("loaded record can be saved again (not flagged no-save)", again._noSave == false)
local raw = store:GetAsync(KEY)
check("the stored record has no internal flags", raw ~= nil and raw._noSave == nil)

DS.Release(fake)
store:RemoveAsync(KEY)
check("test record removed", store:GetAsync(KEY) == nil)

table.insert(out, string.format("--- %d checks, %d failed ---", #out, fails))
return table.concat(out, "\n")
