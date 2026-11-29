# PRIMAL SHIFT — Technical Design

**Owner:** Claude (Technical Director)
**Last updated:** 2026-11-29 (Batch 2: combat)
**Scope:** Implementation state of the Roblox place `Place1`. Creative intent lives in `outputs/GAME_BIBLE.md`.

## Status labels
- **Built:** implemented in Studio
- **Verified:** observed working in a playtest
- **Deferred:** not implemented

## Architecture

| Location | Name | Purpose |
| --- | --- | --- |
| ReplicatedStorage | `Config` (ModuleScript) | All tuning: stages, mutations, biomes, orb values, combat |
| ReplicatedStorage/Remotes | `EvolveNotice`, `Bite`, `CombatFeedback` (RemoteEvents) | Evolution popup; client bite request; combat feedback to clients |
| ServerScriptService | `Main` (Script) | Bootstraps players, autosave, orbs, combat |
| ServerScriptService/Modules | `DataService` | DataStore load/save, in-memory cache |
| | `Progression` | XP, stage, mutation roll, affinity, stats, character setup, leaderstats, attributes, XP removal |
| | `CreatureVisual` | Placeholder creature built from primitives |
| | `OrbService` | Orb spawning and server-side collection |
| | `CombatService` | Bite validation, damage, kill credit and XP, spawn shield |
| StarterPlayerScripts | `HUD`, `CombatClient` (LocalScripts) | Stage/XP HUD; health bar, bite input, combat feedback |

Design rule: **the server owns all progression and combat.** Clients send only a parameterless "bite" request; the server chooses the target and computes everything. Clients never send targets, damage or XP.

## Combat (Batch 2)

**Bite validation** (`CombatService.onBite`), in order:
1. Per-player cooldown (0.6s, server clock, 10% tolerance); spam is dropped silently.
2. Attacker alive and fully set up (has Stage attribute, character, humanoid).
3. Target search over all other living players. Reach = `BiteReach (4)` + attacker radius + target radius, where radius = `1.2 x stage Scale`, measured between root parts. Reach therefore grows with creature size; this replaces the human-sized hitbox for combat.
4. Stage-gap rule: stages differing by `StageGap (3)` or more cannot fight, in either direction. If the only in-range targets are gap-blocked, the attacker gets "Too far apart to fight!".
5. Spawn-shielded targets are skipped, with "Target is protected!" feedback if they were the only ones in reach.
6. Nearest valid target takes `Bite x (1 - Defense)` damage via `Humanoid:TakeDamage`. Bite and Defense come from `Progression.GetStats` (stage + mutation + affinity).

**Kill credit:** the victim's character records `LastAttacker` and `LastHitTime`. On death, the last attacker gets credit if the hit was within `KillCredit (10s)`.

**Kill XP and anti-farming**
- XP = `KillXPPerStage (30) x victim stage x multiplier`.
- Multiplier: 1.0 if the victim is the same stage or higher; 0.6 if one stage below the killer; 0.25 if two or more below.
- The same victim killed again within `RepeatKillWindow (120s)` pays 0 XP (the kill still counts on the leaderboard).
- The stage-gap rule already prevents farming much smaller players.
- Kill XP goes through `AddXP`, so the killer's mutation XP multiplier applies.

**Death and respawn:** respawn in 4s. `DeathXPLoss` is 0, so no XP or stage is lost (per the creative handoff). If it is raised, it removes that fraction of the XP progress inside the current stage and can never drop a stage. Mutation and affinity are never lost.

**Spawn shield:** 3s `ForceField` on every spawn. It ends immediately if the shielded player bites, so it cannot be used to attack safely.

**Feedback:** hit number for the attacker, red vignette for the victim, a short neon flash at the hit, and messages for blocked / shielded / kill. Distinct cues are kept short.

**Input:** F, mouse click, or the automatic on-screen BITE button on mobile.

## Data model
DataStore `PrimalShiftData_v1`, key `P_<UserId>`:
`{ XP, Kills, Mutation, Affinity, Orbs = {Cradle, Volcano, Ice, Storm} }`
- A failed load sets an in-memory `_noSave` flag so defaults never overwrite saved data. Stage is derived from XP.
- Persistence only works once the place is published and Studio API access is enabled.
- Batch 2 did not change the save schema.

## System status

| System | State |
| --- | --- |
| 8-stage ladder, orbs, XP | Built, verified (single player) |
| Mutations, biome affinity | Built; first evolution and affinity verified; mutation visuals unverified |
| Bite combat rules | Built; rules unit-tested (see below) |
| Kill XP, anti-farming, kill credit | Built; XP formula unit-tested; **end-to-end kill not yet tested with two players** |
| Spawn shield, respawn | Built, verified |
| Health bar, bite input, feedback UI | Built; UI existence and remote firing verified |
| Saving | Built, **not tested** (needs published place) |
| Stage-specific creature silhouettes | Deferred (still placeholders) |
| Hollow King boss, orb surge event | Deferred (Batch 3) |

## Tests run
**Unit tests** (server context, `ChooseTarget` and `KillXP`, 15/15 passed): same stage in reach; out of reach; gap 2 allowed; gap 3 blocked in both directions; protected target; nearest target chosen; a valid target is found alongside a blocked one; reach grows with size (stage 6 hits at 14 studs, not 16); kill XP at equal, higher, one-below and two-below victims; repeat kill pays 0.

**Live single-player playtest:** no Output errors; death, 4s respawn, shield present on respawn and gone after 3s; no XP or stage lost on death; CombatUI built with a working health bar; parameterless bite and spam fired with no errors and no target.

**Not yet run (needs 2+ players):** real bite damage, kill credit and XP, blocked and shielded messages, repeat-kill rule over real time. In Studio: Test tab → Clients and Servers → Start with 2 players.

## Technical decisions
1. One config-driven stage system; combat numbers are all in `Config.Combat`.
2. Target selection is server-side (nearest valid target); the client never names a target.
3. Combat rules are pure functions (`ChooseTarget`, `KillXP`) so they can be tested without multiple players.
4. Biome internal IDs (`Volcano`, `Ice`, `Storm`) stay stable; display names are now Cinderfall, Rimeglass, Thunderreach (Cradle stays a neutral hub), per the creative handoff.
5. Humanoid hitbox is unscaled; combat reach uses creature size.

## Answers to the creative handoff's questions
- **Are range and cooldown enough for server validation?** Yes. Range uses creature size, cooldown is enforced on the server clock, and `GetStats` already provides Bite and Defense. Not yet checked: behavior under real network latency; the 10% cooldown tolerance is the only slack.
- **Anti-farming rule:** weaker-victim XP scaling, a 120s repeat-victim zero-XP window, and the stage-gap block.
- **Studio tests for combat and respawn:** the unit tests above plus a 2-player local server session (checklist above).

## Known issues and risks
- Real PvP feel (TTK, bite range, balance) is untested. Equal-stage fights are about 9-10 bites, around 6 seconds, which is a first guess.
- No arena boundary yet.
- Orb loop and combat have not been load-tested with a full server.
- Mobile layout untested. The bite button uses Roblox's default placement.

## Open decisions
1. Tune `DeathXPLoss` after playtesting (creative recommendation: only add a capped loss if orb farming needs risk).
2. Whether Cradle stays neutral or becomes Rootwake (Game Bible still lists four biomes).
3. Mutation persistence boundary matters only once rebirth exists.

## Next steps
1. 2-player playtest of combat (Game Director), then balance pass.
2. Visual pass: per-stage silhouettes from the Game Bible briefs.
3. Batch 3: The Hollow King and the boss framework, orb surge event, arena boundary.
