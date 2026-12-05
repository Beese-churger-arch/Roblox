local DataStoreService = game:GetService("DataStoreService")

local DataService = {}
local store = nil
local cache = {}

pcall(function()
	store = DataStoreService:GetDataStore("PrimalShiftData_v1")
end)

local function defaults()
	return {XP = 0, Kills = 0, Mutation = "", Affinity = "", Orbs = {Cradle = 0, Volcano = 0, Ice = 0, Storm = 0}}
end

local function reconcile(data)
	local d = defaults()
	if type(data) ~= "table" then return d end
	for k, v in pairs(data) do
		if k == "Orbs" and type(v) == "table" then
			for bk, bv in pairs(v) do d.Orbs[bk] = bv end
		else
			d[k] = v
		end
	end
	return d
end

function DataService.Load(player)
	local loaded, failed = nil, false
	if store then
		local ok, result = pcall(function()
			return store:GetAsync("P_" .. player.UserId)
		end)
		if ok then
			loaded = result
		else
			failed = true
			warn("[DataService] Load failed for " .. player.Name .. " (progress will not save this session): " .. tostring(result))
		end
	else
		failed = true
	end
	local data = reconcile(loaded)
	data._noSave = failed
	cache[player] = data
	return data
end

function DataService.Get(player)
	return cache[player]
end

function DataService.Save(player)
	local data = cache[player]
	if not data or data._noSave or not store then return end
	local copy = {XP = data.XP, Kills = data.Kills, Mutation = data.Mutation, Affinity = data.Affinity, Orbs = data.Orbs}
	local ok, err = pcall(function()
		store:SetAsync("P_" .. player.UserId, copy)
	end)
	if not ok then
		warn("[DataService] Save failed for " .. player.Name .. ": " .. tostring(err))
	end
end

function DataService.Release(player)
	DataService.Save(player)
	cache[player] = nil
end

-- Studio-only tooling (called from Main): resets a player's progress to a fresh Stage 1 character.
-- The current record is copied to a Backup_ key first; the new defaults are saved when the player leaves.
function DataService.Reset(player)
	local data = cache[player]
	if not data or data._noSave or not store then return false end
	local backupKey = "Backup_P_" .. player.UserId .. "_" .. os.date("!%Y%m%d_%H%M%S")
	local ok, err = pcall(function()
		store:SetAsync(backupKey, {XP = data.XP, Kills = data.Kills, Mutation = data.Mutation, Affinity = data.Affinity, Orbs = data.Orbs})
	end)
	if not ok then
		warn("[DataService] reset aborted, backup failed: " .. tostring(err))
		return false
	end
	cache[player] = defaults()
	cache[player]._noSave = false
	return true, backupKey
end

return DataService
