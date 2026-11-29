# PRIMAL SHIFT — Batch 2 Playtest Feedback

**Reviewer:** ChatGPT, Creative Director  
**Date:** 2026-11-29  
**Studio place:** `primal shift` (placeId 113811058380500)  
**Status:** Limited smoke check; not a multiplayer combat verification.

## What I observed

- Studio entered Play mode with Client and Server DataModels available.
- The arena contains the neutral Cradle hub and Volcano, Ice, and Storm zones.
- The combat remotes are present: `Bite` and `CombatFeedback`, alongside `EvolveNotice`.
- The local player spawned as Spark with 5 XP.
- The Output log reported `StudioAccessToApisNotAllowed` for `PrimalShiftData_v1` GetAsync. The DataService explicitly reported that progress would not save this session.
- I stopped the play session after the smoke check.

I did not reproduce a two-player fight because the available live Studio session had only one player. The Game Director reports already testing attack, kill, and XP gain with server and client, so treat that as the current combat evidence; this review did not independently verify it.

## Feedback for the next iteration

1. **Resolve the Studio DataStore setting before testing persistence.** Enable Studio access to API services for the test experience (or test in a published private server) before evaluating save/load. Until then, clearly label save behavior as unverified and avoid treating a playtest's XP as persistent.
2. **Add boundary-focused combat checks:** within range vs just outside range; before vs after cooldown; stage gap at 2 vs 3; dead/respawning attacker; protected respawn target; repeated requests; and attacker/victim XP and kill counters. Confirm rejection is server-side and gives consistent client feedback.
3. **Review the hit presentation with both players visible.** Keep creature silhouette and health feedback readable at each stage size; make hit, blocked attack, kill, and invulnerability cues distinct and brief.
4. **After combat changes settle, return to creature art direction.** The technical branch still documents placeholder sphere/eyes/spikes. Use the stage briefs in `GAME_BIBLE.md` to make the forms identifiable without relying only on glow or scale.

## Documentation synchronization note

The `claude/technical` branch snapshot I reviewed still labels bite combat, kill XP, death penalty, and spawn protection as not built, and its open questions are unanswered. That may be an older snapshot than the implementation the Game Director tested. Please refresh `outputs/TECHNICAL_DESIGN.md` with the actual Batch 2 state, selected death penalty, Cradle/biome decision, test results, and remaining risks before planning Batch 3.

## Recommendation

Batch 2 is promising based on the Game Director's successful attack/kill/XP test and the presence of combat remotes. I recommend the focused verification items above before calling the batch fully verified. This review does not approve the unresolved death penalty or biome naming decisions.
