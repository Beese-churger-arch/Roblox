-- Text size policy checks (UI_FOUNDATION_CONTRACT.md, rule 5).
-- Part 1 is pure and runs anywhere in Studio (command bar, Edit mode). It uses Layout.ComputeScale.
-- Part 2 scans the live UI and needs a PLAY session on the CLIENT data model (MCP execute_luau, datamodel_type = Client).
local Layout = require(game.ReplicatedStorage.UI.Layout)
local out, fails, checks = {}, 0, 0 -- checks counts assertions only; INFO lines are not checks
local function check(name, cond) checks += 1 if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name) end
local function report(text) table.insert(out, "INFO " .. text) end

local FLOOR = 12 -- design px: minimum for any text a player must read

-- ===== Part 1: effective text size at the reference screens =====
-- effective size = design size x the stack's scale. Landscape is the supported phone orientation for this pass.
local screens = {
	{name = "844x390 landscape", w = 844, h = 390, supported = true, scale = 1.064, effective = 12.76},
	{name = "667x375 landscape", w = 667, h = 375, supported = true, scale = 1.023, effective = 12.27},
	{name = "390x844 portrait", w = 390, h = 844, supported = false, scale = 0.72, effective = 8.6},
}
for _, s in ipairs(screens) do
	local bottom = Layout.ComputeScale(s.w, s.h, Layout.Bottom.Width, Layout.Bottom.Height, Layout.Bottom.HeightShare)
	local top = Layout.ComputeScale(s.w, s.h, Layout.Top.Width, Layout.Top.Height, Layout.Top.HeightShare)
	local effective = FLOOR * bottom
	if s.supported then
		check(string.format("%s: bottom scale %.3f (expected %.3f)", s.name, bottom, s.scale), math.abs(bottom - s.scale) < 0.01)
		check(string.format("%s: %d design px renders at %.2f px (expected about %.2f)", s.name, FLOOR, effective, s.effective), math.abs(effective - s.effective) < 0.1)
		check(string.format("%s: top stack text also readable (%.2f px)", s.name, FLOOR * top), FLOOR * top >= 10)
	else
		-- Known limitation, reported not asserted: a narrower portrait layout is deferred until device or player evidence warrants it.
		report(string.format("KNOWN LIMITATION %s: bottom scale %.2f, %d design px renders at %.1f px (about %.1f expected)", s.name, bottom, FLOOR, effective, s.effective))
	end
end

-- ===== Part 2: every readable label in the live UI is at or above the floor =====
local RunService = game:GetService("RunService")
local gui = RunService:IsClient() and RunService:IsRunning() and game.Players.LocalPlayer
	and game.Players.LocalPlayer.PlayerGui:FindFirstChild("PrimalUI")
if gui then
	-- Icon-only labels (single symbols) are exempt; add new icon labels here.
	local ICON_ONLY = {RiftMark = true, EventIcon = true, BossSigil = true}
	local offenders, smallest = {}, math.huge
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") and not ICON_ONLY[d.Name] then
			smallest = math.min(smallest, d.TextSize)
			if d.TextSize < FLOOR then
				table.insert(offenders, string.format("%s=%d", d.Name, d.TextSize))
			end
		end
	end
	check(string.format("all readable labels >= %d design px (smallest %d)%s", FLOOR, smallest, #offenders > 0 and (": " .. table.concat(offenders, ", ")) or ""), #offenders == 0)
else
	report("live label scan skipped (needs a play session on the client with PrimalUI)")
end

table.insert(out, string.format("--- %d checks, %d failed ---", checks, fails))
return table.concat(out, "\n")
