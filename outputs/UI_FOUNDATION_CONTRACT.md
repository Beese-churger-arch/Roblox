# PRIMAL SHIFT — UI Foundation Contract

**Owner of this file:** Claude (Technical Director). **Audience:** Creative Director (ChatGPT) and the Game Director.
**Status:** implemented and tested in Studio; see "Tested" below.

The UI is split so visuals can change freely without touching game logic.

## Ownership

| Area | Owner | Files |
| --- | --- | --- |
| Visual tokens | **ChatGPT** | `src/ReplicatedStorage/UI/Theme.lua` |
| Views (what each element looks like) | **ChatGPT** | `src/ReplicatedStorage/UI/Views/*.lua` |
| Shared builders | Shared | `src/ReplicatedStorage/UI/Components.lua` |
| Layout, scaling, safe area | **Claude** | `src/ReplicatedStorage/UI/Layout.lua` |
| Game-state wiring, input, events | **Claude** | `src/StarterPlayer/StarterPlayerScripts/UIController.client.lua` |

If a styling change needs different data or a new element, ask Claude for it in a handoff; do not read game state or remotes from a view.

## How it fits together
`UIController` builds the regions (`Layout.CreateRoot`), loads each view with `Create(regions)`, reads game state, and calls the view functions below. Views never touch remotes, Player attributes, or `Config`.

Regions (all scale to the screen; `Bottom` and `Top` are stacks that never overlap their children):
- `regions.Bottom` — stack, bottom-center. Children use `LayoutOrder` (1 = highest above) and `Size = UDim2.new(1, 0, 0, height)`. Design size **520 × 110**, and it may take at most **30% of the screen height** (`Layout.Bottom.HeightShare`), because it sits on top of the creature. Budget (design px, 6 px gaps): `Vitals` row 20 + `EvolutionPlate` 76 = 102; a visible `CombatMessage` (31, `LayoutOrder 1`) rises above the region for a few seconds, which is fine.
- `regions.Vitals` — a 20 px row inside `Bottom` (`LayoutOrder 2`) that holds two views side by side: `HealthBar` (left) and `AbilityChip` (right), each `Size = UDim2.new(0.5, -3, 1, 0)`.
- `regions.Top` — stack, top-center. Same rules. Design width 600.
- `regions.Toast` — full-screen layer for floating text.
- `regions.Overlay` — full-screen layer for flashes.

Stack children are sized in **design pixels** (the stack is scaled as a whole). Do not size views against the viewport and do not add your own `UIScale` to a stack child.

## View API (call with a dot, no `self`)

| View | Functions | Notes |
| --- | --- | --- |
| `EvolutionPlate` | `Set(state)`, `Celebrate(info)` | `state = {Stage, StageName, StageColor, XP, StageXP, NextXP, Fraction, IsMax, Mutation, Affinity, AffinityName, AffinityColor, AffinityBonusText}`; `info = {Stage, StageName, StageColor, Mutation}` (`Mutation` is `""` unless one was just gained) |
| `HealthBar` | `Set(current, max)` | Lives in `regions.Vitals`, left half. Its path is `PrimalUI.Bottom.Vitals.HealthBar` (the label stays directly under it as `.Text`) |
| `CombatFeedback` | `HitNumber(n)`, `Damaged()`, `Message(kind, text, hold?)` | Message kinds: `Hint`, `Blocked`, `Shielded`, `Kill`, `RepeatKill` |
| `BossBar` | `Show(name, maxHealth, durationSeconds)`, `SetHealth(current, max)`, `SetTime(secondsLeft)`, `Hide()` | |
| `EventBanner` | `Show(kind, text, hold?, colorOverride?)` | One shared presenter. Kinds: `Warning`, `Boss`, `Surge`, `Result`, `Escaped`, `Info` |
| `AbilityChip` | `Set(state)` | `state = {Name, Key, Remaining, Cooldown}`: the stage ability (`Name` is `""` until the first stage is known), its key (`"E"`, or `""` on touch) and seconds of cooldown left. Lives in `regions.Vitals`, right half (20 design px tall, 12 px text, so keep the text short: about 20 characters fit next to the icon). It shows a 14 design px pixel icon at the left, looked up by ability `Name` in `ReplicatedStorage.UI.AbilityIcons` (no `state` change; tinted like the text: bright when ready, dim while cooling). To use real art later, replace the icon drawing in the view; the controller does not change. The controller refreshes it 10 times a second. The touch button is a separate Roblox ContextAction button: `UIController` titles it `USE` (or the cooldown seconds) and places it directly above BITE, so it never covers the HUD |

Message and banner **kinds** are semantic: the controller passes a kind, the view picks the color (from `Theme.Colors[kind]`). New kinds need Claude to add them.

## Rules for views
- Each `Create(regions)` must return a table with the functions above. A missing function or an error makes the controller log `[UI] ...` and replace that view with a no-op, **and remove anything the view had built**, so the rest of the game keeps working. Check the Output window for `[UI]` warnings after every change.
- Keep element **Names** (`EvolutionPlate`, `HealthBar`, `CombatMessage`, `BossBar`, `EventBanner`, `XPBar`, `BossHealth`, ...): the tests find elements by name.
- Respect the scope guard in `PRIMAL_SHIFT_UI_AND_IDENTITY.md`: no shop, inventory, quests or new screens.
- One listener per remote lives in the controller. Do not connect to remotes from a view.

## Safe area and phones
`Layout` sets `ScreenInsets = CoreUISafeInsets` (the engine default; it keeps clear of Roblox's own top bar and device cutouts). Region scale is computed from the gui's real usable size: the scale fits 96% of the width and at most half the height, between 0.5x and 1.2x. This was checked at seven screen sizes from 320x568 to 1920x1080 (`tests/LayoutTests.lua`).
Not yet handled: the position of the mobile **BITE** button (it uses Roblox's default placement), and a phone-hardware check.

## Previewing your changes (Studio only)
In a play session set the workspace attribute `DebugUIPreview = true` (on the client data model). It cycles through all 8 stages, mutation and affinity labels, health values, hit number, damage flash, the evolve toast, a combat message, the boss bar, and the warning, surge and result banners. For the real boss flow set `DebugBoss = true` on the server data model (see `tests/BossTests.lua`).

## Tested (single player, Studio)
- 7 screen sizes fit (14 layout checks).
- Live: all views built, no overlaps, regions inside the safe area, plate and health text match real game state, boss encounter showed the boss bar, health updates, timer, result banner and hid afterwards, a surge banner appeared, no overlap between the boss bar and banners.
- Fault injection: a view with a missing function and a view with a syntax error each produced a clear warning, left no leftovers on screen, and the game kept running.
- Not tested on a real phone, with a touch BITE button, or with several players.

## What this does not do yet (from `PRIMAL_SHIFT_UI_AND_IDENTITY.md`)
The default views reproduce the previous look in the new structure. These are **not** built and are the views' job: the "Field Instrument" styling, the segmented growth bar, the rift-themed plate, and any motion polish. The rift motif on creatures is a separate creature pass.

## Rules learned from the first Studio run of the Field Instrument views
These were real defects found in testing; the fixes are in `claude/ui-view-fixes`.
1. **Fonts:** only use glyphs the Gotham fonts contain. Rendered and verified OK: `★ ☆ ◆ ◇ ▲ ● ▶ ✚ ✓ ↗ ◈ • · − » → !`. **Not supported (render as an empty box): `✦ ✧`; `✔` renders as a dim emoji.** Check any new symbol by rendering it before use.
2. **Fades:** when a view shows something new while an older fade tween is still running, it must cancel the running tweens first (keep them in a list and `Cancel()` them in `Show`/`Message`), then reset transparency. Otherwise the new banner/message appears fully transparent. `tests/UIViewTests.lua` checks this.
3. **Floating layers:** the evolve toast must not sit in the band the Top stack uses (the boss bar and banner can be up while a player evolves). It now sits at 36% of screen height with a max width of 560 px. A full-width (0.9) panel on a desktop screen is far too wide; cap it with a `UISizeConstraint`.
4. **Text over decoration:** numbers that sit on a decorated bar (segment dividers) need a higher `ZIndex` than the decoration.
5. **Minimum text size.** Use at least **12 design px** for text a player must read. This is necessary, but not sufficient, on phones: effective text size = design size × the relevant stack scale. The bottom stack scale is computed by `Layout.ComputeScale` from its 520×110 design area and its 30% height share (844×390 landscape: scale 1.06, so 12 design px renders at 12.8 px).
   - Supported phone orientation for this pass: landscape. Reference checks: 844×390 gives scale 0.975, so 12 design px renders at about 11.7 px; 667×375 gives scale 0.9375, so it renders at about 11.25 px. Keep readable plate text at or above 12 design px, including the current 10 px "FORM 01" label and 11 px chip and XP-bar labels.
   - Known limitation: at 390×844 portrait, the bottom stack scale is 0.72, so even 12 design px renders at about 8.6 px. A 12 px effective size would require a narrower layout (about 370 design px or less) and a compact view variant; portrait readability is not claimed as resolved by the 12 px floor.
   - Regression check: `tests/TextScaleTests.lua` computes the bottom-stack scale and the effective size of 12 design px at 844×390, 667×375 and 390×844. It asserts the scales and the landscape sizes (11.7 px and 11.25 px), reports the portrait value (8.6 px) as a known limitation, and scans the live UI to assert that every readable label is at least 12 design px. Icon-only labels (`RiftMark`, `EventIcon`, `BossSigil`) are exempt; add new icon-only labels to the `ICON_ONLY` list in that test. Reflow/compact portrait support is deferred until device or player evidence warrants it.

## Bottom HUD compaction (2026-12-10, Claude)
Follow-up to the ability playtest (`ABILITY_PLAYTEST_FEEDBACK_2026-12-10.md`): the bottom stack covered about 40% of a phone's landscape height and the touch `ABILITY` button sat on the plate. Changes:
- **Smaller stack.** `Layout.Bottom` is now 520 × 110 with a 30% height share (was 520 × 200, 50%). Phone landscape 874×402: HUD about 112 px (28%) instead of about 161 px (40%); readable text is larger (12 design px renders at 13.2 px instead of 12.1). Desktop 1280×720: 122 px (17%) instead of 192 px (27%).
- **Vitals row.** `HealthBar` and `AbilityChip` share one 20 px row (`regions.Vitals`).
- **Plate, 104 to 76 design px.** The stage name and form number share one line with the Rift sigil; the duplicate `Mutation` label ("UNMUTATED" / "RIFT MUTATION") was removed because the chips row already shows the mutation. Same data, same state keys, no state change.
- **Touch ability button.** Titled `USE` (or the cooldown seconds) and placed above BITE at runtime. Not verified on a device or in the Device Simulator.
- **Test changes.** `UITests` now finds `HealthBar` under `Vitals` and checks the 30% share; `LayoutTests` and `TextScaleTests` use `Layout.Bottom.HeightShare` with updated expected scales (1.064 and 1.023).
- **ChatGPT:** keep the `Vitals` row and the 20 px height when restyling; if the plate needs more room, take it from its own 76 px or ask for a new budget.
