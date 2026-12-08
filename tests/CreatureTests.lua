-- Creature build checks. Run in a Studio PLAY session on the SERVER data model (MCP execute_luau, datamodel_type = Server).
-- Builds every stage x mutation x biome-affinity combination on the real player character.
local CV = require(game.ServerScriptService.Modules.CreatureVisual)
local char = game.Players:GetPlayers()[1].Character
local out, fails, combos = {}, 0, 0
local MAX_PARTS = 75 -- Sovereign is the largest (about 67); raise only on purpose, parts add up with many players

for stage = 1, 8 do
	local maxParts = 0
	for _, mut in ipairs({"", "Chromatic", "Volatile", "Celestial"}) do
		for _, aff in ipairs({"", "Volcano", "Ice", "Storm"}) do
			combos += 1
			local ok, err = pcall(CV.Apply, char, stage, mut, aff)
			local c = char:FindFirstChild("Creature")
			if not ok or not c or not c.PrimaryPart then
				fails += 1
				table.insert(out, string.format("FAIL stage %d mut=%q aff=%q: %s", stage, mut, aff, tostring(err)))
			else
				local parts, emitters, highlights, anchored = 0, 0, 0, 0
				for _, d in ipairs(c:GetDescendants()) do
					if d:IsA("BasePart") then
						parts += 1
						if d.Anchored or d.CanCollide then anchored += 1 end
					elseif d:IsA("ParticleEmitter") then emitters += 1
					elseif d:IsA("Highlight") then highlights += 1 end
				end
				maxParts = math.max(maxParts, parts)
				if highlights > 0 or anchored > 0 or emitters > 1 or parts > MAX_PARTS then
					fails += 1
					table.insert(out, string.format("FAIL stage %d mut=%q aff=%q: parts=%d emitters=%d highlights=%d anchored/colliding=%d", stage, mut, aff, parts, emitters, highlights, anchored))
				end
			end
		end
	end
	table.insert(out, string.format("stage %d ok (max %d parts)", stage, maxParts))
end

local glowing = 0
for stage = 1, 8 do
	CV.Apply(char, stage, "", "")
	if char.Creature.Body.Material == Enum.Material.Neon then glowing += 1 end
end
table.insert(out, (glowing == 0 and "PASS " or "FAIL ") .. "no stage's main body glows (the rift is the brightest element)")
if glowing > 0 then fails += 1 end

table.insert(out, string.format("--- %d combinations built, %d failed ---", combos, fails))
return table.concat(out, "\n")
