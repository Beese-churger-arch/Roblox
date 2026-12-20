-- Live UI checks. Run in a Studio PLAY session on the CLIENT data model (MCP execute_luau with datamodel_type = Client).
-- Preview every state first by setting workspace attribute DebugUIPreview = true on the client.
local player = game.Players.LocalPlayer
local gui = player.PlayerGui:WaitForChild("PrimalUI", 10)
local out, fails = {}, 0
local function check(name, cond) if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name) end

check("PrimalUI exists", gui ~= nil)
if not gui then return table.concat(out, "\n") end

local function visible(region)
	local list = {}
	for _, c in ipairs(region:GetChildren()) do
		if c:IsA("GuiObject") and c.Visible then table.insert(list, c) end
	end
	table.sort(list, function(a, b) return a.AbsolutePosition.Y < b.AbsolutePosition.Y end)
	return list
end
local function noOverlap(region, label)
	local list, ok = visible(region), true
	for i = 1, #list - 1 do
		if list[i].AbsolutePosition.Y + list[i].AbsoluteSize.Y > list[i + 1].AbsolutePosition.Y + 1 then ok = false end
	end
	check(label .. " children don't overlap", ok)
end
local function insideArea(region, label)
	local p, s, gp, gs = region.AbsolutePosition, region.AbsoluteSize, gui.AbsolutePosition, gui.AbsoluteSize
	check(label .. " inside the safe area", p.X >= gp.X - 1 and p.Y >= gp.Y - 1 and p.X + s.X <= gp.X + gs.X + 1 and p.Y + s.Y <= gp.Y + gs.Y + 1)
end

for _, n in ipairs({"EvolutionPlate", "Vitals", "CombatMessage"}) do check("Bottom has " .. n, gui.Bottom:FindFirstChild(n) ~= nil) end
local vitals = gui.Bottom:FindFirstChild("Vitals")
local healthBar = vitals and vitals:FindFirstChild("HealthBar")
local abilityChip = vitals and vitals:FindFirstChild("AbilityChip")
check("Vitals has HealthBar and AbilityChip", healthBar ~= nil and abilityChip ~= nil)
if abilityChip and abilityChip.Visible then
	local iconBox = abilityChip:FindFirstChild("Icon")
	local current = player:GetAttribute("AbilityName")
	-- the controller refreshes the chip 10 times a second, so after an ability change give the icon up to 0.6 s to catch up
	local waited = os.clock()
	while iconBox and iconBox:GetAttribute("Ability") ~= current and os.clock() - waited < 0.6 do task.wait(0.05) end
	check("AbilityChip icon is the one for the current ability", iconBox ~= nil and iconBox:GetAttribute("Ability") == current and #iconBox:GetChildren() > 0,
		"ability " .. tostring(current) .. ", icon for " .. tostring(iconBox and iconBox:GetAttribute("Ability")))
	-- the whole icon is tinted like the text (bright when ready, dim while cooling), not just one pixel
	local tint, same = abilityChip.AbilityText.TextColor3, true
	for _, f in ipairs(iconBox and iconBox:GetChildren() or {}) do
		if f.BackgroundColor3 ~= tint then same = false end
	end
	check("every pixel of the AbilityChip icon has the text tint", same)
end
if healthBar and abilityChip then
	check("HealthBar and AbilityChip sit side by side without overlapping", healthBar.AbsolutePosition.X + healthBar.AbsoluteSize.X <= abilityChip.AbsolutePosition.X + 1)
	check("HealthBar and AbilityChip are on the same row", math.abs(healthBar.AbsolutePosition.Y - abilityChip.AbsolutePosition.Y) < 2)
end
local plate = gui.Bottom:FindFirstChild("EvolutionPlate")
if plate and vitals then
	-- the whole HUD (without a message) must stay within its share of the screen: this is the stack that covers the creature
	local top = math.min(plate.AbsolutePosition.Y, vitals.AbsolutePosition.Y)
	local bottom = plate.AbsolutePosition.Y + plate.AbsoluteSize.Y
	check(string.format("bottom HUD (%.0f px) is at most 30%% of the screen height (%.0f px)", bottom - top, gui.AbsoluteSize.Y * 0.3), bottom - top <= gui.AbsoluteSize.Y * 0.3 + 1)
end
for _, n in ipairs({"BossBar", "EventBanner"}) do check("Top has " .. n, gui.Top:FindFirstChild(n) ~= nil) end
noOverlap(gui.Bottom, "Bottom")
noOverlap(gui.Top, "Top")
insideArea(gui.Bottom, "Bottom")
insideArea(gui.Top, "Top")

local hum = player.Character:WaitForChild("Humanoid")
check("plate stage text matches StageName", gui.Bottom.EvolutionPlate.Stage.Text == string.upper(player:GetAttribute("StageName")))
check("health text matches humanoid", gui.Bottom.Vitals.HealthBar.Text.Text == string.format("%d / %d", math.ceil(hum.Health), math.ceil(hum.MaxHealth)))

table.insert(out, string.format("--- %d checks, %d failed ---", #out, fails))
return table.concat(out, "\n")
