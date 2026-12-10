-- UI layout tests (pure; run anywhere in Studio, e.g. the command bar in Edit mode).
local Layout = require(game.ReplicatedStorage.UI.Layout)
local results, fails = {}, 0
local function check(name, cond) if not cond then fails += 1 end table.insert(results, (cond and "PASS " or "FAIL ") .. name) end

local screens = {
	{"phone portrait 360x740", 360, 740}, {"phone portrait small 320x568", 320, 568},
	{"phone landscape 800x360", 800, 360}, {"phone landscape small 640x300", 640, 300},
	{"tablet 1024x768", 1024, 768}, {"laptop 1366x768", 1366, 768}, {"desktop 1920x1080", 1920, 1080},
}
for _, s in ipairs(screens) do
	local name, w, h = s[1], s[2], s[3]
	for _, region in ipairs({{"bottom", Layout.Bottom}, {"top", Layout.Top}}) do
		local scale = Layout.ComputeScale(w, h, region[2].Width, region[2].Height, region[2].HeightShare)
		check(string.format("%s %s: scale %.2f fits (width, and at most %d%% of the height)", name, region[1], scale, region[2].HeightShare * 100),
			region[2].Width * scale <= w and region[2].Height * scale <= h * region[2].HeightShare + 0.001)
	end
end
check("the bottom stack is held to 30% of the screen height", Layout.Bottom.HeightShare == 0.3)
check("never above max scale", Layout.ComputeScale(5000, 5000, 520, 200) == Layout.MaxScale)
check("never below min scale", Layout.ComputeScale(100, 100, 520, 200) == Layout.MinScale)
table.insert(results, string.format("--- %d checks, %d failed ---", #results, fails))
return table.concat(results, "\n")
