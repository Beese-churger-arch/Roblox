-- View regression tests. Run in a Studio PLAY session on the CLIENT data model (MCP execute_luau, datamodel_type = Client).
-- Covers the bugs found when the Field Instrument views were first run: overlapping fades hid the newer message,
-- and glyphs missing from the font rendered as empty boxes.
local player = game.Players.LocalPlayer
local ui = game.ReplicatedStorage.UI
local Layout = require(ui.Layout)
local regions = Layout.CreateRoot(player)
regions.Gui.Name = "ViewTestUI"
local banner = require(ui.Views.EventBanner).Create(regions)
local combat = require(ui.Views.CombatFeedback).Create(regions)
local out, fails = {}, 0
local function check(name, cond) if not cond then fails += 1 end table.insert(out, (cond and "PASS " or "FAIL ") .. name) end

-- A newer banner arriving while an older one fades out must stay fully visible
banner.Show("Warning", "BANNER A", 0.1)
task.wait(0.3)
banner.Show("Boss", "BANNER B", 0.5)
task.wait(0.2)
local root = regions.Top.EventBanner
check("banner B stays fully visible", root.Visible and root.EventText.TextTransparency == 0 and root.EventIcon.TextTransparency == 0 and root.BackgroundTransparency < 0.1)
task.wait(1.6)
check("banner hides after its own hold", not root.Visible)
banner.Show("Info", "SHOWN AGAIN", 5)
task.wait(0.1)
check("a banner shown after a hide displays fully", root.Visible and root.EventText.TextTransparency == 0 and root.EventIcon.TextTransparency == 0)

-- Same for combat messages, including rapid spam (a Blocked message per bite)
combat.Message("Blocked", "MESSAGE A", 0.1)
task.wait(0.15)
combat.Message("Kill", "MESSAGE B", 0.6)
task.wait(0.3)
local msg = regions.Bottom.CombatMessage
check("message B stays fully visible", msg.Visible and msg.MessageText.TextTransparency == 0 and msg.BackgroundTransparency < 0.1)
for i = 1, 20 do combat.Message("Blocked", "SPAM " .. i, 1) task.wait(0.05) end
check("after rapid spam the last message is shown and visible", msg.Visible and msg.MessageText.Text == "SPAM 20" and msg.MessageText.TextTransparency == 0)

-- Glyphs: only characters the Gotham fonts contain (verified by rendering). U+2726 / U+2727 are NOT supported.
local unsupported = {"✦", "✧", "✔"}
local clean = true
for _, d in ipairs(player.PlayerGui:GetDescendants()) do
	if d:IsA("TextLabel") then
		for _, g in ipairs(unsupported) do
			if d.Text:find(g, 1, true) then clean = false end
		end
	end
end
check("no unsupported glyphs in any visible label", clean)
for _, kind in ipairs({"Warning", "Boss", "Surge", "Result", "Escaped", "Info"}) do
	banner.Show(kind, "x", 5)
	for _, g in ipairs(unsupported) do
		if root.EventIcon.Text:find(g, 1, true) then clean = false end
	end
end
check("no banner kind uses an unsupported icon glyph", clean)

regions.Gui:Destroy()
table.insert(out, string.format("--- %d checks, %d failed ---", #out, fails))
return table.concat(out, "\n")
