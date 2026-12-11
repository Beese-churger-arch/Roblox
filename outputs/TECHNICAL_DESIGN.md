# PRIMAL SHIFT — Technical Design

**Owner:** Claude (Technical Director)
**Last updated:** 2026-12-05 (rift creature pass)
**Scope:** Implementation state of the Roblox place. Creative intent lives in `outputs/GAME_BIBLE.md`.

## Status labels
- **Built:** implemented in Studio. **Verified:** observed working in a playtest. **Deferred:** not implemented.

## Approved decisions applied (Game Director, 2026-11-29)
- Death causes **no XP or stage loss**. `Config.Combat.DeathXPLoss = 0`; the capped-loss mechanism exists but is off.
- Biome names: **Cinderfall** (Volcano), **Rimeglass** (Ice), **Thunderreach** (Storm). The **Cradle** stays a neutral hub. Internal IDs are unchanged.

## Architecture

| Location | Name | Purpose |
| --- | --- | --- |
| ReplicatedStorage | `Config` | All tuning: stages, mutations, biomes, combat, boss, events |
| ReplicatedStorage/Remotes | `EvolveNotice`, `Bite`, `CombatFeedback`, `WorldEvent` | Evolution popup; bite request; combat feedback; world events (boss, banners) |
| ServerScriptService | `Main` | Bootstraps players, autosave, orbs, combat, events, boss |
| ServerScriptService/Modules | `DataService`, `Progression`, `CreatureVisual`, `OrbService`, `CombatService`, `EventService`, `BossService` | See below |
| StarterPlayerScripts | `UIController` | Wires game state and input to the UI views (replaced `HUD`, `CombatClient`, `WorldClient`) |
| ReplicatedStorage/UI | `Theme`, `Components`, `Layout`, `Views/*` | UI foundation: see `outputs/UI_FOUNDATION_CONTRACT.md` |
| `tests/`, `tools/` | `CombatTests`, `BossTests`, `arena_setup` | Rule tests; arena builder |

Design rule: **the server owns progression, combat and bosses.** Clients send only a parameterless bite request.

## Batch 3 changes

### Combat hardening
`CombatService` was refactored so the rules are pure functions the server and the tests share: `ChooseTarget`, `ResolveBite` (Dead / Cooldown / Hit / Blocked / Shielded / Miss), `ConsumesBite`, `FeedbackFor`, `HasKillCredit`, `KillXP`, `RegisterKill`. Behavior is unchanged from batch 2 apart from boss targeting.

### Creature silhouettes
`CreatureVisual` builds a distinct form per stage from primitives, following the `GAME_BIBLE.md` briefs: shared lineage (core, forward sensory points, energy node), affinity tints the glowing accents only (Titan seams use the biome color), mutations attach to the energy node. Parts per creature: 8 to 21.
**Readability change:** the first version used very dark bodies on a night-time arena and the creatures were nearly invisible in a capture. Body colors were lightened (mid-tones; Primordial stays darkest), the floor was lightened, and the lighting is now late-afternoon (`ClockTime 15.5`). This departs from the Game Bible's "dark smooth core" and moody palette and is flagged below for review.

### The Hollow King (boss framework)
`BossService` runs a state machine: Idle → Warning (60s, countdown synced to clients) → Active (up to 180s) → resolve → Idle. The first spawn is 240s after server start, then every 900s.
- **Health:** `1500 + 1000 x players` (counted up to 15) at spawn.
- **Attacks (alternating, every 3.5s):** Ground Slam (1.5s red telegraph on a random player's position, 30% of max health, then a purple hazard zone for 6s at 6%/s) and Frontal Bite (1.0s telegraph, 26 x 14 box, 45%). Damage is a percentage of each player's max health, so it scales across stages. Spawn-shielded players are immune.
- **Bites on the boss:** `CombatService` adds the boss as a candidate. It ignores the stage-gap and shield rules, has a 10-stud radius, and only exists after the 3s rise.
- **Rewards:** the pool grows with participants (300 XP each, up to 1500). Everyone who dealt damage gets a base first, the rest is split by damage share, and the total never exceeds the pool; 25% of the payout if the boss escapes. Last-hit gets no bonus. (See the readiness pass and reward fix sections below.)
- **Reusable:** boss stats and attack tuning live in `Config.Boss`; adding the Void Mother or World Eater means a new config entry plus attack functions. A generic attack registry is not built yet.

### Orb surge
`EventService` runs every 300s (first at 90s): 40 gold orbs in a random biome, worth 2x XP, gone after 30s, with a banner. Surge orbs do not respawn.

### Studio debug hooks (Studio only)
Workspace attributes: `DebugBoss = true` (3s warning), `DebugBossHealth`, `DebugBossDuration`, `DebugSurge = true`. These do nothing outside Studio.

## Tests run

**Rule tests, server context, play mode**
- Combat: **27 of 27 passed** (after replacing one test that used an exact floating-point boundary with 6.39 / 6.41). Covers range, cooldown boundary, stage gap both directions, dead attacker, shields, defense, boss reach, spam sequence, feedback mapping, kill-credit window, repeat-kill window.
- Boss: **20 of 20 passed** (health scaling and cap, circle and frontal-box hit areas including rotation, reward math).

**Live single-player encounters**
- Boss spawn, 3s rise, health bar and countdown UI present, bites damage the boss, boss damages the player, defeat pays XP, escape pays the reduced reward, hazard and telegraph parts clean up, orb surge spawns 40 orbs at 2x and removes them on time.
- Creatures: all 8 stages x 4 mutation states (32 combinations) built with no errors; screenshots confirm the stage silhouettes read as distinct shapes.
- Output log: only the expected DataStore message (see below).

**Not tested (needs more than one player or a published place)**
- Player-versus-player fights and kill credit, multi-player boss scaling and contribution split, many-player performance.
- Saving and loading. Studio blocked DataStore access ("Studio access to APIs is not allowed"). Enable it in Game Settings → Security and publish the place.

## Findings from testing
1. **The boss is lethal to a standing target.** A solo player who does not dodge dies in roughly 8 to 10 seconds. The telegraphs allow dodging, but only a human can dodge, so this needs a real playtest before tuning. First candidates: lower damage percentages, or a longer attack interval at low player counts.
2. **Solo rewards are too generous at full contribution.** Defeating the boss alone pays 1500 XP, enough to jump a Spark three stages (this happened with the shrunken test boss). A full-health boss makes this unlikely, but the pool should probably scale down for small groups or be capped as a fraction of the player's current stage.
3. **Small XP leaks into the multi-stage evolve path** are handled: a jump over several stages rolls the mutation once per stage crossed while the player has none.

## Known issues and risks
- Real PvP and boss feel (fight length, damage, balance) is untested.
- No arena boundary.
- Boss and attacks use simple parts; the boss has no animation beyond rising, sinking and turning.
- The boss ignores collisions (players can stand inside it).
- Mobile layout untested. Studio Output also shows nothing about performance with a full server.
- Studio instance IDs changed several times during this batch; no work was lost, but the place should be saved and published after each batch.

## Open decisions for the Game Director / Creative Director
1. Approve or reject the lighting and palette readability change (bright late-afternoon, lighter bodies).
2. Boss tuning after a real playtest (damage, reward pool for small groups).
3. Whether the Hollow King may later gain a mutation-catalyst reward (not built; mutation re-rolls are not a current system).
4. Mutation persistence boundary only matters once rebirth exists.
5. **Mutation XP multiplier scope (found by the two-player test, 2026-12-10).** `Config.Mutations` says `XPMult` applies to orb XP, but `Progression.AddXP` applies it to every award: orbs, kill XP and boss rewards. A Chromatic (1.25x) boss participant was paid 553 instead of 442, and two players together got 715 against the 600 pool, although `BossService.RewardFor` says the total can never exceed the pool. The Game Bible says only "1.25x XP". Decide one of: (a) orb XP only, which matches the Config comment and keeps the pool a hard cap (a one-line change in `AddXP`: apply `m.XPMult` only when `biomeKey` is passed, as `OrbService` does; kill XP for mutated players then drops by the multiplier); or (b) all XP, in which case the pool is a base-XP budget and the Config comment, `BossService` comment and Game Bible should say so. Until decided, `tests/MultiplayerAbilityTests.lua` case 4 judges the boss payout as base x the player's multiplier and the pool cap on base XP (constant `BOSS_REWARD_USES_MUTATION_MULT`), and notes when the total paid exceeds the pool.

## Next steps
1. Two-player Studio playtest of PvP, the boss and the orb surge (Test → Clients and Servers → Start with 2 players).
2. Balance pass from that playtest.
3. Arena boundary, boss collision, and a second boss only if the first lands well.

## UI foundation (added after Batch 3)
The three client scripts were replaced by a split structure so ChatGPT can restyle the UI without touching game logic: `Layout` (Claude) builds scaled, safe-area-aware regions; `UIController` (Claude) wires state, input and events; `Theme` and `Views/*` (ChatGPT) own every visual. Full contract in `outputs/UI_FOUNDATION_CONTRACT.md`.
- A view that errors or lacks a required function is replaced by a no-op, its leftovers are removed, and a `[UI]` warning is logged (fault-injection tested).
- Layout fixes the overflow of the old fixed-pixel UI (460 to 800 px wide elements): stacks are scaled as a whole, 0.5x to 1.2x, from the real usable area.
- Enum note: the safe-area member is `Enum.ScreenInsets.CoreUISafeInsets`. A first attempt with the wrong name left the UI off-screen in testing, so the code now uses the exact name and keeps the engine default if it is ever missing.
- Behavior is unchanged; the default views reproduce the previous look. The identity/restyle work in `PRIMAL_SHIFT_UI_AND_IDENTITY.md` is not built yet.

## Readiness pass (before the first multiplayer playtest)
- **Arena boundary:** four invisible walls (80 studs high) just outside the three biome discs, x +-175 and z -195..140, with a faint glowing edge strip. Tested live: walking into each wall and jumping at the east wall all held. The boundary is built by `tools/arena_setup.lua` and exists in the Studio session; whether the published place has it depends on the user saving and publishing from Studio, which has not been confirmed. Arena objects live only in Studio (Rojo does not sync them), so re-run the tool if they are missing.
- **Boss damage scales with server size:** `Config.Boss.SmallGroupDamageMult = 0.5` at one player, rising linearly to 1.0 at `FullDamagePlayers = 4`. Measured live with one player: slam 15.0% of max health (was 30%), bite 22.5% (was 45%), zone ticks 1.5% (was 3%). This is a first guess; it needs a real playtest.
- **Boss reward pool scales with participants:** the pool is `RewardPoolPerPlayerXP = 300` per player who dealt damage, capped at `RewardPoolXP = 1500`. A solo win now pays 300 (was 1500); five or more participants split the full 1500. Payout rule: everyone who dealt damage gets a base first (100 XP, or pool / participants when more than 15 players), then the rest of the pool is split by damage share, so the total can never exceed the pool (an earlier version applied the 100 minimum on top of the shares and could overpay: a 96% dealer plus four 1% dealers paid 1,840 of a 1,500 pool). Escape multiplier 0.25 unchanged.
- **Saving verified:** `tests/SaveTests.lua` does a real DataStore round trip with a fake player id (XP, Kills, Mutation, Affinity and orb counts survive save and reload; no internal flags stored; the test record is removed). Separately, the test character's real record (Stage 5, 7,527 XP, Chromatic, Storm affinity) had been saved by earlier playtests and loaded correctly on join. Not tested: autosave timing, `BindToClose`, and a failed-load being protected from overwriting.
- **Tests:** `BossTests.lua` now has 36 checks (reward pool, reward, damage multiplier added); `SaveTests.lua` is new. In a live play session I ran the reward-pool, reward and damage-multiplier checks (23 checks in total with a few of the older helper checks) and the save round trip: all passed. I did not re-run the complete edited `BossTests.lua` file.
- **Note:** with Studio API access on, every Studio playtest now saves its character to the real key for that user. A test character can therefore start at a high stage.

## Reward fix (review follow-up)
`BossService.RewardFor` was changed so the total payout can never exceed the pool. `tests/BossTests.lua` has the cases from the review plus a property test (6,000 random uneven splits for 1 to 30 participants, zero violations). Ran live in a play session: 14 of 14 passed.

## Studio save reset hook
`workspace` attribute `DebugResetSave = true` (Studio only, set on the server) calls `DataService.Reset` for every player: the in-memory record is first copied to a `Backup_P_<userid>_<UTC time>` key (aborts if the backup fails), the cache is replaced by fresh defaults, and the player is kicked so their defaults are saved on leave. Needed because a reset written from outside the game is overwritten when the play session ends. Used on 2026-12-05 to reset the test character from Stage 5 (7,565 XP, Chromatic, Storm affinity) to a fresh Stage 1 before the two-player playtest; the old character is in the backup key. Verified: the live record reads XP 0, no mutation, zero orb counts; the backup holds the old values. A matching restore hook does not exist yet.

## Rift creature pass
`CreatureVisual` was rebuilt to ChatGPT's Rift-Born brief (`PRIMAL_SHIFT_UI_AND_IDENTITY.md`): rich non-glowing midtone bodies, and the rift as the brightest element, a warm bone-white core inside a narrow edge that biome affinity tints (default teal; Volcano, Ice and Storm tint it orange, cyan and yellow). Each stage has its own rift: a pinprick inside a translucent shell (Spark), a ribbon of light through veil fins (Drifter), a slit between shoulder plates on a six-limbed hunter with hooked forelimbs (Stalker), a split seam along the jaw and exposed chest on a crowned quadruped (Predator), a vertical core under a cracked breastplate (Titan), fault lines converging at the spine on a low plated beast with uneven legs (Colossus), an open ring with visible gaps and orbiting fragments (Primordial), and a complete crown ring and prongs on a graceful four-legged beast, no longer humanoid (Sovereign).
- **Mutations now change the rift:** Chromatic = prismatic edge, Volatile = ember fissures and an orange edge, Celestial = pale gold edge with star-like motes. The full-body outline highlights were removed (they were a constant glow, and a client can only draw about 31 of them). At most one particle emitter per creature, at lower rates than before.
- **Tested:** all 64 stage x mutation x affinity combinations build with no errors and no highlights; no stage's main body is Neon; part counts are 15 (Spark) to 67 (Sovereign). Screenshot-checked all 8 stages, the mutation looks and the affinity edge tints. Fixed after the first screenshots: Spark's pinprick was buried inside its body, Predator's chest seam was hidden behind its head, and Stalker's slit was too small. The repo file is byte-identical to the tested Studio version (matching length and checksums).
- **Known:** Sovereign is the heaviest creature (about 67 parts); lower the crown ring from 16 segments if many players reach it. Rifts are placed per the brief, so some are mostly visible from the front (Predator, Titan, Primordial, Sovereign) and others from above or behind (Stalker, Colossus, Drifter). Creature looks are not yet checked in the live game camera at each stage; only in screenshots.

## Active abilities (approved by the Game Director, 2026-12-09)
One active ability per stage, **tied to the current form** (a new stage replaces it, ready at once; no unlock screen or loadout). Key **E**, or the on-screen button on touch. Values live in `Config.Abilities.ByStage` and are first guesses to tune in playtests.

| Stage | Ability | Effect | Duration | Cooldown |
| --- | --- | --- | --- | --- |
| 1 Spark | Flicker Dash | 14-stud dash forward | 0.2s | 6s |
| 2 Drifter | Veil Glide | +40% move speed | 3s | 12s |
| 3 Stalker | Pounce | 18-stud leap; next bite within 1.5s after landing deals +50% (consumed on a hit) | 0.35s | 10s |
| 4 Predator | Frenzy | bite cooldown x0.75 (0.6s to 0.45s) | 4s | 16s |
| 5 Titan | Bulwark | take 40% less damage, move 20% slower | 3s | 18s |
| 6 Colossus | Tremor Stomp | 14-stud shockwave: 40% of bite damage, 6-stud knockback, 30% slow for 1s (bosses take damage, no knockback or slow) | instant | 20s |
| 7 Primordial | Rift Step | blink 30 studs forward | instant | 14s |
| 8 Sovereign | Crown Surge | +25% bite damage, +15% move speed | 6s | 30s |

Only Pounce and Tremor Stomp deal damage. The cooldown starts when the ability fires.

**How it works.** `AbilityService` (new server module, started from `Main`) owns everything. The client sends a parameterless `Ability` RemoteEvent (created by `AbilityService.Start` if it does not exist). The server checks the player is alive and the cooldown (`CanUse`; a request may arrive up to `Config.Abilities.CooldownSlack` = 0.15s early), then runs the kind: `Dash`, `Leap`, `Blink`, `Stomp` or `Buff`. Active effects are Player attributes read by existing code: `AbSpeedMult` and `AbSlowMult` (`Progression.GetStats`, applied with the new `Progression.RefreshSpeed`), `AbBiteMult`, `AbBiteCooldownMult` and `AbNextBiteMult`/`AbNextBiteUntil` (`CombatService.onBite`), and `AbTakenMult` (bite damage in `CombatService.ResolveBite`, boss damage in `BossService.damagePlayers`). The client reads `AbilityName`, `AbilityCooldown` and `AbilityReadyAt` (server time, read with `workspace:GetServerTimeNow()`).
- **Fair-fight rules apply.** Tremor Stomp uses the same stage-gap and spawn-shield rules as a bite (new shared `CombatService.CanHurt`), counts for kill credit and anti-farming through the new shared `CombatService.DealDamage`, and ends the user's own spawn shield. Movement and defensive abilities do not.
- **Movement.** Dash, leap and knockback move the character from the server over 0.2 to 0.35s, taking network ownership for the move and handing it back; blink is an instant pivot. Every move is clamped by a ray from the character (stops one body radius before a wall or another creature; `RespectCanCollide`, so orbs and the boss are ignored). Verified: a dash at the east wall stopped at x=173.8 (wall at 175), a blink at the west wall at x=-167.8.
- **Cleanup.** Effects clear on death, respawn, stage change and when their timer ends. A stage change also resets the cooldown (the new form's ability is ready at once).
- **Refactor in `CombatService`.** `onBite` was split into `Candidates`, `DealDamage`, `CanHurt` and `PendingBonus` so bites and abilities share one set of rules. Behavior of bites is unchanged (covered by the existing `CombatTests`).

**Tested (Studio play session, 2026-12-09).** `tests/AbilityTests.lua`: 33 pure checks (cooldown boundaries including the 0.15s slack, distance clamping, arc maths, stage gap and shield rules for stomps, Frenzy and Bulwark through `ResolveBite`, the Pounce window) all pass. Live, pressing the real remote on the one-player server: every ability fires and has its effect (dash 14 studs, Veil Glide x1.4 and back after 3s, Pounce 18 studs and a x1.5 bonus that expires, Frenzy, Bulwark, Crown Surge, Rift Step 30 studs), a second press is rejected, a new stage resets the cooldown, wall clamps work, death clears effects. Tremor Stomp on the debug boss dealt 12 (40% of the stage-4 bite of 30). The HUD chip showed `[E] FRENZY · READY`. ChatGPT's follow-up playtest (2026-12-10, `ABILITY_PLAYTEST_FEEDBACK_2026-12-10.md`) then ran `CombatTests` 27/27, `BossTests` 36/36, `UITests` and `TextScaleTests`: all pass.

**Live ability test notes (2026-12-10).** The live part of `tests/AbilityTests.lua` failed at random for ChatGPT and for me on a first run after pressing Play. Cause: the world boss encounter starts 240 s after the server starts (60 s warning, then the Hollow King for 180 s); its body blocks dashes and blinks (a blink stopped 1.04 studs in, exactly where a ray meets the boss) and its attacks can kill the test character. The test now (1) refuses to run the live part while an encounter is running or starts within 90 s, with a message saying how long to wait, (2) fails with an explanation if an encounter overlaps the run, (3) prints measurements with every FAIL, (4) waits on state (polling) instead of fixed delays, and (5) re-targets the new character if it respawned. With those guards the live suite passed 28/28. Run it in the first 150 s of a Play session or after the encounter ends (about 520 s).

**Not tested yet.**
- Two real players: knockback, slow and the player branch of Tremor Stomp; Bulwark against a real bite; a Pounce bonus on a real hit; the boss reward split when a Stomp contributes damage. These four are scripted in `tests/MultiplayerAbilityTests.lua` (run on the server of Studio's local `Server and Clients` test with 2 players; see the header for how). Damage is checked as a ratio to a control bite, so stats do not matter. Case 4 pays XP and refuses to run unless both players have negative UserIds (local test players). The script presses bites and abilities through two **Studio-only** server hooks: bump the player attribute `TestBite` (`CombatService`) or `TestAbility` (`AbilityService`); they exist only when `RunService:IsStudio()`. Smoke-tested with one player: `TestAbility` dash moved 14.01 studs, `TestBite` dealt 30 to the boss, and Tremor Stomp dealt 12 (exactly 0.400 of the bite) at 9, 20 and 23 studs from the boss. The four cases themselves have not been run with two players yet. The harness has its own self-test (`CASE = "selftest"`, no players needed): it injects an error into case 4 right after the heal loop and the `DebugBoss*` workspace attributes are set, and checks both are cleaned up and the error still reaches the caller. Before the fix (cleanup only on the happy path) it fails 4 checks (`DebugBossHealth` left at 40, `DebugBossDuration` left at 60, the heal loop still running, the cleanup unit check); with `withCleanup` it passes all 10.
- A phone: the on-screen button's position and stacking next to BITE and jump, and the cooldown number in its title. The button uses Roblox's default placement.
- Server-driven movement feel (latency, rubber-banding) with real clients; `lunge` takes network ownership for 0.2 to 0.35s.
- Bottom HUD: the first version of `AbilityChip` added a 24px row and made the HUD cover more of the creature. Fixed in the HUD compaction pass (2026-12-10): the chip now shares a 20px row with the health bar, and the whole bottom HUD is about 28% of the screen height on a phone in landscape (was about 40%).

**For ChatGPT (visual pass).** `AbilityChip` is a plain placeholder in the Field Instrument style: a panel with a cooldown fill and one line of text. Restyle it freely under the rules in `UI_FOUNDATION_CONTRACT.md`. It has no ability icons yet.
