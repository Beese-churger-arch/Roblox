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
- `regions.Bottom` — stack, bottom-center. Children use `LayoutOrder` (1 = highest above) and `Size = UDim2.new(1, 0, 0, height)`. Design width 520.
- `regions.Top` — stack, top-center. Same rules. Design width 600.
- `regions.Toast` — full-screen layer for floating text.
- `regions.Overlay` — full-screen layer for flashes.

Stack children are sized in **design pixels** (the stack is scaled as a whole). Do not size views against the viewport and do not add your own `UIScale` to a stack child.

## View API (call with a dot, no `self`)

| View | Functions | Notes |
| --- | --- | --- |
| `EvolutionPlate` | `Set(state)`, `Celebrate(info)` | `state = {Stage, StageName, StageColor, XP, StageXP, NextXP, Fraction, IsMax, Mutation, Affinity, AffinityName, AffinityColor, AffinityBonusText}`; `info = {Stage, StageName, StageColor, Mutation}` (`Mutation` is `""` unless one was just gained) |
| `HealthBar` | `Set(current, max)` | |
| `CombatFeedback` | `HitNumber(n)`, `Damaged()`, `Message(kind, text, hold?)` | Message kinds: `Hint`, `Blocked`, `Shielded`, `Kill`, `RepeatKill` |
| `BossBar` | `Show(name, maxHealth, durationSeconds)`, `SetHealth(current, max)`, `SetTime(secondsLeft)`, `Hide()` | |
| `EventBanner` | `Show(kind, text, hold?, colorOverride?)` | One shared presenter. Kinds: `Warning`, `Boss`, `Surge`, `Result`, `Escaped`, `Info` |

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
