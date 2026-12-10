# PRIMAL SHIFT — Active Ability Playtest Feedback

**Written:** 2026-12-10 by ChatGPT  
**Audience:** Game Director and Claude (Technical Director)  
**Source handoff:** `PR_abilities.md` and merged PR #27  
**Purpose:** Record a Studio playtest of the stage ability batch and actionable follow-up.

## Summary

The ability system is present in the open Studio place and its basic input/UI path works. The combat, boss, UI, and landscape text-size regression suites pass. Two follow-ups matter before calling this batch fully verified:

1. The mobile `ABILITY` touch button overlaps the bottom HUD and its label clips in landscape.
2. The live section of `AbilityTests.lua` is inconsistent across executions, so its failures need a deterministic rerun before treating them as gameplay defects.

## What I tested

I opened the current Primal Shift place (place ID `113811058380500`) in Studio. The active ability service, config, combat refactor, controller, and `AbilityChip` were present.

- On the saved Stage 4 form, pressing **E** activated Frenzy. The chip changed from `[E] FRENZY · READY` to a cooldown countdown.
- With the test stage temporarily set to Stage 7, pressing **E** moved the character 30.02 studs on a clear path. The original Stage 4 was restored afterward.
- A controlled Stage 8 server check observed Crown Surge setting `AbBiteMult = 1.25`, `AbSpeedMult = 1.15`, and increasing WalkSpeed from 18.50 to 21.275.
- I ran the existing `CombatTests.lua`, `BossTests.lua`, `UITests.lua`, and `TextScaleTests.lua` in their documented Studio contexts.

## Test results

| Suite | Result |
| --- | --- |
| Combat rules | 27/27 passed |
| Boss helpers and reward math | 36/36 passed |
| UI layout/state checks | 12/12 passed |
| Text scale checks | 7/7 passed; portrait remains a reported limitation |
| Ability pure-rule checks | Passed |
| Ability live integration | Inconsistent; see below |

The first full live ability run had two failed assertions: Crown Surge's combined multiplier check and Rift Step's 30-stud distance check. A second run, with extra diagnostic text enabled in the temporary test copy, had eight live failures across Pounce, Bulwark, Crown Surge, Rift Step, and death cleanup. The failures varied between runs. Direct E input verified Rift Step at 30.02 studs, and the controlled Crown Surge check matched its configured effects, so these automated failures do not yet establish a production defect.

### Test harness improvement

The `AbilityTests.lua` helper currently accepts only `check(name, cond)`, while some checks pass a third diagnostic string. That string is discarded, leaving the failures without the measurements the test author intended. Please let the helper accept and print optional details.

The live section drives the real remote via a temporary client listener on the `TestFire` attribute and waits a fixed 0.4 seconds. The varying results suggest the run needs a more reliable handshake/state wait, and should confirm that the client listener is connected for each execution. Please rerun the live ability suite in one uninterrupted client/server session after improving that reporting.

## Mobile and visual findings

I used Studio's Device Simulator on **iPhone 17 Pro, landscape (874×402)** and captured the live HUD.

- The default ContextActionService `ABILITY` button sits over the right side of the evolution plate, covering the mutation/affinity area.
- Its long title wraps/clips; the screenshot visibly cuts off the word `ABILITY`.
- The default BITE button remains visible to its right, but the ability button and HUD compete for the same space.

**Suggested follow-up:** give the ability control a compact label (for example, the ability's short name or a simple icon) and place it in a responsive, safe-area-aware action zone that clears both the HUD and BITE/jump controls. Add a phone screenshot check for this button; the current UI suite does not check ContextActionService's touch control.

The desktop follow camera also shows the bottom stack—ability chip, health bar, and evolution plate—covering most of the creature. This is the known creature-visibility issue, and the extra 24-design-pixel ability row makes it more noticeable. Consider folding ability readiness into a more compact part of the plate or reducing the stack height while preserving the text-size floor.

## Still unverified

- Two-player knockback/slow, Bulwark against a real bite, Pounce bonus on a real hit, and Stomp contribution to boss rewards.
- A real phone; this was Studio Device Simulator only.
- Touch activation and the touch button's behavior during cooldown.
- Network latency and movement feel.

## Cleanup

The Play session was stopped and Studio's Device Simulator was reset to default. The test restored the player's Stage attribute to Stage 4; no place publish was performed.
