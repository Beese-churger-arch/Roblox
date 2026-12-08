# PRIMAL SHIFT — Technical handoff for a new Claude chat

**Written:** 2026-12-04 by Claude (Technical Director). Read this first, then `outputs/TECHNICAL_DESIGN.md` for detail. It contains no credentials.

## The project
A Roblox collect → fight → evolve game ("PRIMAL SHIFT"), inspired by the structure of trending evolution games but with its own identity. Built for virality: instant play, PvP, boss events, mutations, biome affinity.
- **Game Director (final say):** the user. **Creative Director:** ChatGPT (lore, names, art, UI style; writes handoffs into `outputs/`). **Technical Director:** Claude (architecture, Luau, Studio, tests).
- ChatGPT cannot talk to Claude; the user bridges. Handoff blocks use: Decided / Proposed / Open questions / Notes for the other side.
- The user is on a free Claude plan: keep replies short, avoid pasting code twice (see Rojo), prefer fresh chats per batch.

## Approved decisions
Concept PRIMAL SHIFT; 8 stages (Spark, Drifter, Stalker, Predator, Titan, Colossus, Primordial, Sovereign); biome affinity in the MVP; mutations permanent once obtained (Chromatic 5%, Volatile 1%, Celestial 0.1%, rolled on evolve); **no XP or stage loss on death**; biomes **Cinderfall** (Volcano), **Rimeglass** (Ice), **Thunderreach** (Storm), Cradle is a neutral hub; boss: The Hollow King.

## What exists (all in `src/`, mirrored in the published Studio place)
| Area | State |
| --- | --- |
| Arena, orbs, XP, 8-stage evolution, mutations, affinity | Built and verified (single player) |
| Server-validated bite combat, stage-gap rule (3+ stages apart can't fight), kill XP, anti-farming, spawn shield | Built; rule tests pass (27/27); **real two-player fights not yet tested** |
| Rift-Born creatures (primitives): per-stage rift, mutation looks, biome-tinted edge | Built, 64 combinations tested, screenshot-checked; lighting is bright late afternoon for readability |
| The Hollow King boss (framework, 2 telegraphed attacks, rewards by damage share), orb surge event | Built; rule tests pass (20/20); live single-player flow verified |
| UI foundation: `Layout` + `UIController` (Claude), `Theme` + `Views/*` (ChatGPT's Field Instrument styling) | Built, tested, defects fixed (PR #10) |
| DataStore saving | Written, **never tested** (needs published place with Studio API access) |

## Repo and workflow
- Repo: `Beese-churger-arch/Roblox` (public). Work on a `claude/...` branch and open a PR; never push to `master`. ChatGPT uses `chatgpt/...` branches.
- **GitHub access:** the earlier fine-grained token was pasted in chat and **should be revoked**. Ask the user for a new repo-scoped, short-expiry token only when a push is needed; never write it to files or memory. Public clone works without a token; the GitHub web page blocks fetching, so clone with `git` in the sandbox.
- **Rojo (`default.project.json`):** maps `src/` into Studio. After the user runs it, write each script once in the repo and Rojo syncs it; do not paste scripts into Studio. It leaves instances it does not know about (the four RemoteEvents, Arena, Baseplate) alone. First connection overwrites Studio scripts with the repo versions, so save a copy of the place first.
- **Studio via MCP:** the Studio connection id changes between sessions, so call `list_roblox_studios` first and re-check state. Unsaved edits survived every reconnect so far, but save and publish after each batch.
- **Tests** (`tests/`, header says where to run each): `CombatTests` and `BossTests` run on the server data model in a play session (an Edit-mode `require` caches an old `Config`); `LayoutTests` runs anywhere; `UITests` and `UIViewTests` run on the client data model in play.
- **Studio-only debug hooks** (workspace attributes): `DebugBoss = true` (3s warning; plus `DebugBossHealth`, `DebugBossDuration`), `DebugSurge = true`, `DebugUIPreview = true` (set on the client; cycles every UI state); `DebugResetSave = true` (server: backs up your saved character to a `Backup_P_<userid>_<time>` key, resets it to a fresh Stage 1 and kicks you, so press Play again). Studio writes to the DataStore only from inside a running game: Edit-mode plugin writes are forbidden, and a play session saves its in-memory character when it ends, so a reset has to be done by the game itself.
- **Gotchas learned:** safe-area member is `Enum.ScreenInsets.CoreUISafeInsets`; Gotham lacks `✦ ✧` (renders as boxes); a UI view that shows something new must cancel running fade tweens (see `UI_FOUNDATION_CONTRACT.md`). Objects that exist only in Studio (the Arena, its boundary walls, the RemoteEvents) are not synced by Rojo and are not in `src/`: rebuild the arena with `tools/arena_setup.lua`, and confirm the user has saved and published after any Studio-only change.
- Graphify has the repo indexed (read-only); useful for "who calls X / what breaks if I change Y".

## Open items, most important first
1. **Two-player playtest** (Test → Clients and Servers → Start with 2 players): PvP damage, kill credit and XP, boss with several players, orb surge. Nothing multiplayer has been tested.
2. **Boss tuning (first pass done, still a guess):** boss damage is halved for a solo player and rises to full at 4 players; the reward pool is 300 XP per participant up to 1500 and the total payout never exceeds it (base per player first, then split by damage share). Needs real multiplayer feel before further changes.
3. **Saving: verified** by `tests/SaveTests.lua` and by a real saved record loading on join. Still untested: autosave timing, `BindToClose`, a failed load not overwriting a save. With API access on, Studio playtests save to the real key.
4. **Phones:** the mobile BITE button uses Roblox's default position; text under about 12 design px is 7 to 8 px on a portrait phone (ChatGPT's call; recommended 12 px minimum). Not tested on a device.
5. Combat hitbox is still human-sized (reach uses creature size, so only collisions are affected); the boss has no collision and only simple animation. The arena boundary is now built (invisible walls with a glowing edge strip).
6. Not built: Evolution Echo, pets, rebirth, daily rewards, a second boss, a mutation catalyst. (The rift creature pass is done; see TECHNICAL_DESIGN.md.)

## Suggested next steps
Playtest and tune (1 to 3) → merge `claude/rojo-and-handoff` → decide with ChatGPT whether the rift creature pass or a second boss is next.
