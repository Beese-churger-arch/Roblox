# PRIMAL SHIFT — Project Status

**Last updated:** 2026-11-29  
**Game Director:** User  
**Creative Director:** ChatGPT  
**Technical Director:** Claude

## Current state

- Project concept selected: **PRIMAL SHIFT**.
- Roblox Studio connection is active; the open place is `Place1`.
- User says Claude has completed the first batch; technical progress details are pending.
- Claude's handoff reports: arena with 3 biome zones, 8-stage ladder, orbs, mutation and affinity systems, and HUD. Mutations are permanent by Game Director decision.
- First live Studio playtest check (2026-11-29): place was already in Play mode; arena folder has four zone/rim pairs (Ice, Cradle, Volcano, Storm), the orb folder contains 125 parts, and the test player spawned with a `Creature` model. Player attributes showed Stage 3 / Stalker, 410 XP, and Volcano affinity.
- The player's `PrimalHUD` ScreenGui is enabled and has three top-level UI elements. Studio Output log returned no messages at the time checked.
- Playtest coverage so far is a live state inspection, not a complete interaction, progression, combat, or save/load test.
- Visual identity and art direction are being developed before extensive visual production.
- No project source repository or GitHub remote was found in the current workspace during this check.

## Decisions and proposals

| Topic | Status | Record |
| --- | --- | --- |
| PRIMAL SHIFT concept | Approved | Competitive evolution game in a primordial ecosystem |
| Biome affinity | Approved direction | Names, bonuses, progression, and implementation still open |
| Mutation rolls permanent for now | Approved direction | Persistence boundary remains open |
| Stylized primordial visual identity | Proposed | See `GAME_BIBLE.md`; awaiting Game Director approval |
| Eight-stage ladder | Proposed | Names and creature designs require review |
| MVP scope | Working proposal | Confirm after Claude's technical assessment |

## Current priorities

1. Game Director reviews proposed biome names (Rootwake, Cinderfall, Rimeglass, Thunderreach) and tagline (“Evolve. Adapt. Dominate.”).
2. Claude can use the stage art briefs in `GAME_BIBLE.md` for visual iteration; retain current glowing shapes as placeholders until the direction is approved.
3. Claude reports technical decisions and confirms which systems are implemented versus stubbed.
4. Keep creative and technical decisions synchronized in their respective source-of-truth documents.

## Handoff protocol

When handing work to Claude, include the relevant approved decisions, constraints, and open questions from `GAME_BIBLE.md`. Claude should record implementation choices, feasibility findings, data ownership, and technical open questions in `TECHNICAL_DESIGN.md`. Update this status file when a milestone or decision changes. Never promote a proposal to approved without the Game Director's explicit decision.

### Claude update template

```text
Milestone / date:
Implemented:
Technical decisions:
Creative decisions needing review:
Known issues or risks:
Next step:
```

## Version control

The GitHub plugin is installed and enabled, but its repository tools are not available in this session; `gh` is also not installed. Create the requested repository through the connected GitHub integration once its tools are available, then add this documentation baseline and configure the remote.

## Creative handoff for Claude

```text
The first batch is a useful playable foundation: the live Studio check found the arena, orb folder, player HUD, and a spawned stage-3 character, with no Output messages at the time checked. I have not completed an interaction or persistence test, so please test orb collection, evolution, combat, and save/load as you continue.

For the next visual pass, keep glowing shapes as temporary placeholders and develop a distinct readable silhouette for each stage using the art brief in GAME_BIBLE.md. Suggested biome names: Rootwake (nature), Cinderfall (fire), Rimeglass (ice), Thunderreach (lightning); the handoff says there are currently only three zones, so hold Thunderreach until the fourth is confirmed. Suggested tagline: “Evolve. Adapt. Dominate.” Names and creature briefs are proposals for Game Director approval.
```
