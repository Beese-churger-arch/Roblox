-- Ability icon tests. Pure: run with MCP execute_luau in Studio (Edit mode is fine).
local Config = require(game.ReplicatedStorage.Config)
local Icons = require(game.ReplicatedStorage.UI.AbilityIcons)
local out, fails = {}, 0
local function check(name, cond, info) if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name .. ((not cond and info) and ("  [" .. info .. "]") or "")) end

local N = Icons.Size
local seen = {}
for _, def in ipairs(Config.Abilities.ByStage) do
	local rows = Icons.Rows[def.Name]
	check(def.Name .. ": has an icon", rows ~= nil)
	if rows then
		local shapeOK = #rows == N
		local lit = 0
		for _, r in ipairs(rows) do
			if #r ~= N or r:find("[^#%.]") then shapeOK = false end
			lit += select(2, r:gsub("#", ""))
		end
		check(def.Name .. ": is " .. N .. "x" .. N .. " of '.' and '#'", shapeOK)
		check(def.Name .. ": is neither blank nor a solid block", lit >= 25 and lit <= 140, lit .. " lit pixels")
		-- the rectangles must rebuild exactly the same picture: every lit pixel covered once, nothing else
		local grid, overlap = {}, false
		for y = 1, N do grid[y] = {} end
		local rects = Icons.Rects(rows)
		for _, r in ipairs(rects) do
			for y = r.y + 1, r.y + r.h do
				for x = r.x + 1, r.x + r.w do
					if grid[y] and grid[y][x] then overlap = true end
					if grid[y] then grid[y][x] = true end
				end
			end
		end
		local exact = true
		for y = 1, N do
			for x = 1, N do
				if (rows[y]:sub(x, x) == "#") ~= (grid[y][x] == true) then exact = false end
			end
		end
		check(def.Name .. ": rectangles rebuild the icon exactly, with no overlap", exact and not overlap)
		check(def.Name .. ": needs at most 30 Frames", #rects <= 30, #rects .. " rectangles")
		local key = table.concat(rows, "|")
		check(def.Name .. ": differs from every other icon", seen[key] == nil, "same as " .. tostring(seen[key]))
		seen[key] = def.Name
	end
end
-- no icon for an unknown name, and drawing into a frame makes one Frame per rectangle
check("an unknown ability has no icon", Icons.Draw(Instance.new("Frame"), "Nonsense", Color3.new(1, 1, 1)) == nil)
local box = Instance.new("Frame")
local drawn = Icons.Draw(box, "Crown Surge", Color3.new(1, 1, 1))
check("Draw makes one Frame per rectangle", #box:GetChildren() == #Icons.Rects(Icons.Rows["Crown Surge"]), #box:GetChildren() .. " frames")
drawn.SetColor(Color3.new(1, 0, 0))
local allRed = true
for _, f in ipairs(box:GetChildren()) do
	if f.BackgroundColor3 ~= Color3.new(1, 0, 0) then allRed = false end
end
check("SetColor recolours every Frame", allRed and #box:GetChildren() > 1)
box:Destroy()
return table.concat(out, "\n") .. "\n" .. fails .. " failure(s)"
