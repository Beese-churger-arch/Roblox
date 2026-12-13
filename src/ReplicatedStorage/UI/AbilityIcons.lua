-- AbilityIcons: 14x14 monochrome pixel icons for the eight stage abilities, drawn from Frames (no uploaded art).
-- Keyed by ability name (Config.Abilities.ByStage[n].Name). "#" is a lit pixel. Used by the AbilityChip view.
-- Drawn as a few merged rectangles per icon (scale-based, so they fit any container size); the colour is set by the caller.
local AbilityIcons = {}

AbilityIcons.Size = 14

AbilityIcons.Rows = {
	["Flicker Dash"] = {
		"..............",
		"..............",
		".......#......",
		".......##.....",
		".......###....",
		"#.#....####...",
		"..#.#########.",
		"#.#.#########.",
		".......####...",
		".......###....",
		".......##.....",
		".......#......",
		"..............",
		"..............",
	},
	["Veil Glide"] = {
		"..............",
		"..............",
		"..###...##....",
		".#...#.#..#...",
		"......##......",
		"..............",
		".####...###...",
		"#....#.#...#..",
		".....##.......",
		"..............",
		"..###...##....",
		".#...#.#..#...",
		"......##......",
		"..............",
	},
	["Pounce"] = {
		"..............",
		"..............",
		"....####......",
		"..##....##....",
		".#........#...",
		".#.........#..",
		"#..........#..",
		"...........##.",
		"..........####",
		".........#####",
		"..........###.",
		"...........#..",
		"..............",
		"..............",
	},
	["Frenzy"] = {
		"..............",
		".############.",
		".############.",
		".############.",
		".###.####.###.",
		".###.####.###.",
		"..##..###..##.",
		"..##..###..##.",
		"...#...##...#.",
		"...#...##...#.",
		"..............",
		"..............",
		"..............",
		"..............",
	},
	["Bulwark"] = {
		"..............",
		"..###########.",
		".#############",
		".##.........##",
		".##.........##",
		".##.........##",
		".##.........##",
		"..##.......##.",
		"..##.......##.",
		"...##.....##..",
		"....##...##...",
		".....##.##....",
		"......###.....",
		".......#......",
	},
	["Tremor Stomp"] = {
		"..............",
		".....####.....",
		".....####.....",
		".....####.....",
		"..#..####..#..",
		"..###.##.###..",
		"....########..",
		".....######...",
		"..............",
		"##############",
		"##############",
		"..#...##...#..",
		".#....##....#.",
		"..............",
	},
	["Rift Step"] = {
		"..............",
		"....######....",
		"..###....###..",
		".##........##.",
		".#...####...#.",
		"##..######..##",
		"##..######..##",
		"##..######..##",
		".#...####...#.",
		".##........##.",
		"..###....###..",
		"....######....",
		"..............",
		"..............",
	},
	["Crown Surge"] = {
		"..............",
		"..............",
		"#.....#.....#.",
		"##....##....##",
		"###..####..###",
		"###.######.###",
		"##############",
		"##############",
		"##############",
		"##############",
		"..............",
		".############.",
		"..............",
		"..............",
	},
}

-- Pure: the lit pixels of `rows` merged into rectangles {x, y, w, h} (0-based, in pixels): horizontal runs, then identical runs in
-- consecutive rows are joined. Fewer Frames and no seams between rows.
function AbilityIcons.Rects(rows)
	local rects, open = {}, {} -- open["x:w"] = the rectangle still growing downward
	for y, row in ipairs(rows) do
		local seen = {}
		local x = 1
		while x <= #row do
			if row:sub(x, x) == "#" then
				local x2 = x
				while x2 < #row and row:sub(x2 + 1, x2 + 1) == "#" do x2 += 1 end
				local key = x .. ":" .. (x2 - x + 1)
				local r = open[key]
				if r and r.y + r.h == y - 1 then
					r.h += 1
				else
					r = {x = x - 1, y = y - 1, w = x2 - x + 1, h = 1}
					table.insert(rects, r)
				end
				open[key] = r
				seen[key] = true
				x = x2 + 1
			else
				x += 1
			end
		end
		for key in pairs(open) do
			if not seen[key] then open[key] = nil end
		end
	end
	return rects
end

-- Draws the icon for `name` into `parent` (any size: it scales to fill it). Returns {SetColor = fn(Color3)}, or nil if there is no icon.
function AbilityIcons.Draw(parent, name, color)
	local rows = AbilityIcons.Rows[name]
	if not rows then return nil end
	local n = AbilityIcons.Size
	local frames = {}
	for _, r in ipairs(AbilityIcons.Rects(rows)) do
		local f = Instance.new("Frame")
		f.Name = "Px"
		f.BorderSizePixel = 0
		f.BackgroundColor3 = color
		f.Position = UDim2.new(r.x / n, 0, r.y / n, 0)
		f.Size = UDim2.new(r.w / n, 0, r.h / n, 0)
		f.Parent = parent
		table.insert(frames, f)
	end
	return {SetColor = function(c) for _, f in ipairs(frames) do f.BackgroundColor3 = c end end}
end

return AbilityIcons
