# PRIMAL SHIFT — Technical handoff for a new Claude chat

**Written:** 2026-12-05 by Claude (Technical Director), after PR #19. Read this first, then `outputs/TECHNICAL_DESIGN.md` (detail) and `outputs/UI_FOUNDATION_CONTRACT.md` (UI ownership). It contains no credentials.

## Start-of-chat checklist
1. Clone the public repo with `git` in the sandbox (the GitHub web page blocks fetching): `https://github.com/Beese-churger-arch/Roblox.git`.
2. Call `list_roblox_studios` (the Studio connection id changes between sessions), then check the Studio state: `ReplicatedStorage.UI` exists, `ServerScriptService.Modules` has `CreatureVisual` (rift version: contains `RIFT_CORE`), `BossService`, `CombatService`, and `workspace.Arena.Boundary` exists.
3. Keep replies short and ask one multiple-choice question when a request is ambiguous. The user is on a free Claude plan and wants low token use.
4. Do not ask for a GitHub token until something needs pushing (see Repo and workflow).

## The project
A Roblox collect → fight → evolve game ("PRIMAL SHIFT"), built for virality: instant play, PvP, boss events, mutations, biome affinity, with its own identity (the "Rift-Born").
- **Game Director (final say):** the user (Abiral). **Creative Director:** ChatGPT (lore, names, art, UI style; writes handoffs into `outputs/`). **Technical Director:** Claude (architecture, Luau, Studio, tests).
- ChatGPT cannot talk to Claude; the user bridges. Handoff blocks use: Decided / Proposed / Open questions / Notes for the other side. Never treat a proposal as approved without the Game Director's explicit decision.

## Approved decisions
Concept PRIMAL SHIFT; 8 stages (Spark, Drifter, Stalker, Predator, Titan, Colossus, Primordial, Sovereign); biome affinity in the MVP; mutations permanent once obtained (Chromatic 5%, Volatile 1%, Celestial 0.1%, rolled on evolve); **no XP or stage loss on death**; biomes **Cinderfall** (Volcano), **Rimeglass** (Ice), **Thunderreach** (Storm), the Cradle is a neutral hub; boss The Hollow King; landscape is the supported phone orientation, with a 12 design-px minimum text size (portrait is a known limitation).

## What exists (all in `src/`; merged through PR #19)
| Area | State |
| --- | --- |
| Arena, orbs, XP, 8-stage evolution, mutations, biome affinity | Built and verified |
| Arena boundary (invisible walls + glowing edge strip) | Built; walls held in live tests. Studio-only object, rebuilt by `tools/arena_setup.lua` |
| Server-validated bite combat, stage-gap rule (3+ stages apart can't fight), kill XP, anti-farming, spawn shield | Built; 27 rule tests pass; **the user's 2-player PvP playtest went well: no bugs, higher level does more damage as expected** |
| Rift-Born creatures (primitives): per-stage rift, mutation looks, biome-tinted edge | Built; 64 stage/mutation/affinity combinations tested; screenshot-checked; not yet judged in the live camera |
| The Hollow King boss (2 telegraphed attacks), orb surge | Built; rule tests pass; single-player live flow verified; **not yet tried with 2 players** |
| Boss tuning for small groups | Damage x0.5 solo, rising to x1 at 4 players; reward pool 300 XP per participant up to 1500; total payout never exceeds the pool |
| UI: `Layout` + `UIController` (Claude), `Theme` + `Views/*` (ChatGPT's Field Instrument styling) | Built, tested; defects fixed; 12 px text floor enforced by `tests/TextScaleTests.lua` |
| DataStore saving | Verified: round trip test, and a real record loaded on join. Not tested: autosave timing, `BindToClose` |

## Repo and workflow
- Work on a `claude/...` branch and open a PR; never push to `master`. ChatGPT uses `chatgpt/...` / `codex/...` branches. Fetch all branches explicitly (`git fetch origin '+refs/heads/*:refs/remotes/origin/*'`); the first clone is shallow.
- **GitHub access:** a fine-grained token was pasted in the previous chat, used for every push, and was still valid on 2026-12-05. It **should be revoked**. Ask for a new repo-scoped, short-expiry token only when a push is needed; push with an `http.extraheader` (basic auth of `x-access-token:<token>`) so it is never stored in the repo config; never write it to files or memory.
- **Rojo (`default.project.json`):** maps `src/` into Studio. The user has not confirmed running it. If they do, write each script once in the repo and let Rojo sync it. Otherwise every script has to be written twice (Studio, then repo); after writing a file to the repo, verify it against the tested Studio source with a length + checksum comparison. It ignores unknown instances (the four RemoteEvents, the Arena, the Baseplate). First connection overwrites Studio scripts, so the user should save a copy first.
- **Studio facts learned:** Studio cannot fetch from GitHub (HTTP allowlist). Edit-mode DataStore access is read-only (writes are forbidden); writes work only inside a running game, and a play session re-saves its in-memory character on exit. Edit-mode `require` caches modules, so run rule tests in a play session (server or client as each test header says). Unsaved Studio edits have survived every reconnect, but ask the user to save and publish after each batch; Studio-only objects (Arena, boundary, RemoteEvents) are not in `src/`.
- **Tests** (`tests/`): `CombatTests`, `BossTests`, `SaveTests`, `CreatureTests` on the server in play; `UITests`, `UIViewTests` on the client in play; `LayoutTests`, `TextScaleTests` run anywhere (TextScaleTests' live scan part needs a client play session).
- **Studio-only debug hooks** (workspace attributes): `DebugBoss = true` (3s warning; plus `DebugBossHealth`, `DebugBossDuration`), `DebugSurge = true`, `DebugUIPreview = true` (set on the client), `DebugResetSave = true` (server: backs up the saved character to `Backup_P_<userid>_<time>`, resets it to a fresh Stage 1 and kicks the player). Studio playtests now save to the real key, so a test character can start at a high stage; the user's old Stage 5 character is backed up as `Backup_P_9836811680_20261205_150800` (there is no restore hook yet).
- **Gotchas:** safe-area member is `Enum.ScreenInsets.CoreUISafeInsets`; Gotham lacks `✦ ✧` (use `★ ☆ ◆ ◇ ✓ ◈`); a UI view that shows something new must cancel running fade tweens (see the contract). Graphify has the repo indexed (read-only) for "who calls X / what breaks if I change Y".

## Open items, most important first
1. **Boss and orb surge with 2 players:** the PvP playtest is done, the boss was not reported. Check the boss fight, reward split by damage, and the surge banner with two players.
2. **Boss tuning** is a first guess: confirm solo survivability if dodging, and fight feel with 2+ players.
3. **Rift creatures in the live camera:** judge each stage's look and rift visibility while playing (your own creature is seen from behind; some rifts face forward). ChatGPT should review the colors and placement against its brief. Sovereign is the heaviest (about 67 parts); trim its crown ring if needed.
4. **Phones:** the mobile BITE button uses Roblox's default position; portrait text is about 8.6 px (known limitation). Nothing tested on a real device.
5. Combat hitbox is human-sized (reach uses creature size); the boss has no collision and simple animation.
6. Not built: Evolution Echo, pets, rebirth, daily rewards, a second boss (Void Mother), a mutation catalyst. Retention features (daily rewards, rebirth) and a second boss need ChatGPT's design brief first.

## Suggested next step
Finish open items 1 to 3 from the user's playtest feedback, then get ChatGPT's brief for either the retention systems (daily rewards, rebirth) or a second boss, and build that.

## Prompt to paste into the new chat
"Read outputs/CLAUDE_HANDOFF.md in github.com/Beese-churger-arch/Roblox (clone it with git), then TECHNICAL_DESIGN.md, and continue as Technical Director. Roblox Studio is connected."
