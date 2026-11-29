# PRIMAL SHIFT — Technical Design

**Owner:** Claude (Technical Director)
**Last updated:** 2026-11-29
**Scope:** Implementation state of the Roblox place `Place1`. Creative intent lives in `GAME_BIBLE.md`.

## Status labels
- **Built:** implemented in Studio
- **Verified:** observed working in a playtest
- **Stubbed / Deferred:** not implemented

## Architecture

| Location | Name | Purpose |
| --- | --- | --- |
| ReplicatedStorage | `Config` (ModuleScript) | All tuning: stages, mutations, biomes, orb values |
| ReplicatedStorage/Remotes | `EvolveNotice` (RemoteEvent) | Server → client evolution/mutation popup |
| ServerScriptService | `Main` (Script) | Bootstraps players, autosave (60s), BindToClose save, starts orbs |
| ServerScriptService/Modules | `DataService` | DataStore load/save, in-memory cache |
| | `Progression` | XP, stage from XP, mutation roll, affinity, stats, character setup, leaderstats, attributes |
| | `CreatureVisual` | Builds the placeholder creature from primitives per stage/mutation/affinity |
| | `OrbService` | Spawns orbs per biome, server-side collection loop (10 Hz), respawn |
| StarterPlayerScripts | `HUD` (LocalScript) | Stage/XP bar, mutation, affinity, evolve toast, camera zoom |
| Workspace | `Arena` (static), `Orbs` (runtime) | Biome discs and rims; orb parts |

Design rule: **the server owns all progression.** The client only reads Player attributes (`XP`, `Stage`, `StageName`, `StageXP`, `NextXP`, `Mutation`, `Affinity`) and never sends XP or stats.

## Data model
DataStore `PrimalShiftData_v1`, key `P_<UserId>`:
`{ XP, Kills, Mutation, Affinity, Orbs = {Cradle, Volcano, Ice, Storm} }`
- A failed load sets an in-memory `_noSave` flag so defaults never overwrite real saved data.
- Stage is derived from XP and is not stored.
- Persistence only works once the place is published to Roblox and Studio API access is enabled.

## Systems

| System | State | Notes |
| --- | --- | --- |
| Evolution ladder (8 stages) | Built, partly verified | Single config table; Spark → Drifter verified |
| Orb collection | Built, verified | Radius grows with creature scale; 125 orbs; 8s respawn |
| Mutation roll | Built, not verified in play | Rolled at evolve only while the player has none; exclusive chances 0.1 / 1 / 5%; **permanent in the save** |
| Mutation effects | Built | XP multiplier on orb XP; small speed/bite bonuses in `GetStats` |
| Biome affinity | Built, verified once | Computed at evolve from lifetime orb counts; needs 10+ orbs in one biome; ties keep the current value; cosmetic tint plus tiny bonus (Bite / Defense / Speed +3%) |
| Creature visuals | Placeholder | Glowing sphere, eyes, spikes from stage 3, mutation particles/outline. Not yet stage-specific silhouettes |
| HUD and leaderboard | Built | Leaderboard: Stage, Kills, XP |
| Saving | Built, **not tested** | Needs published place |
| Bite combat, stage-gap rule | **Not built** | Next batch. `Progression.GetStats` already returns Bite and Defense |
| Kill XP, death penalty, spawn protection | **Not built** | Next batch |
| Hollow King boss, orb surge events | **Not built** | Batch 3 |

## Technical decisions
1. One config-driven stage system; no per-stage logic branches.
2. Orb pickup is a server-side radius query, not `Touched`, so large creatures collect fairly.
3. Mutation XP multiplier applies to orb XP only, per the creative proposal.
4. Biome config keys (`Volcano`, `Ice`, `Storm`) are internal IDs and stay stable; player-facing names come from `DisplayName`, so renaming is a one-line change.
5. The default avatar is hidden and replaced by a welded creature model; the humanoid is not scaled.

## Known issues and risks
- **Hitbox mismatch:** the invisible humanoid stays human-sized while the creature grows. Combat will use creature-size-based range checks.
- No arena boundary; players can walk off the baseplate.
- The orb loop scans per player at 10 Hz. This is fine at MVP size, but should be re-measured with a full server.
- Tested so far: single player, first evolution, affinity, HUD attributes, no Output errors. Not tested: later stages, mutation visuals, multiplayer, save/load, mobile UI.
- Arena layout: Cradle is a neutral hub (no affinity bonus), plus three biome zones. This does not yet match the four-region idea in `GAME_BIBLE.md` (Rootwake, Cinderfall, Rimeglass, Thunderreach).

## Open technical questions
1. Death penalty: XP loss percentage, or stage loss, or none?
2. Kill XP formula (proposed: scaled by victim stage).
3. Whether Cradle becomes Rootwake (a nature biome with a bonus) or stays a neutral hub.
4. Mutation persistence boundary is moot until rebirth exists. It is currently permanent across the whole save.

## Next steps
1. Batch 2: server-validated bite, cooldown, range, stage-gap rule (3+ stages apart blocks fights), kill XP, death/respawn protection, health bar.
2. Visual pass: per-stage silhouettes from the `GAME_BIBLE.md` briefs, still built from primitives.
3. Batch 3: The Hollow King and the boss framework, orb surge event.
