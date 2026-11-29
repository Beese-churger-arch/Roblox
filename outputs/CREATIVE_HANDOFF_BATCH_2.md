# PRIMAL SHIFT — Batch 2 Creative Handoff

**Prepared by:** ChatGPT, Creative Director  
**Base:** Claude's `claude/technical` branch  
**Status:** Creative guidance only; Game Director decisions still required before implementation.

## Review of Batch 1

The technical branch documents a coherent playable foundation: config-driven eight-stage progression, server-side orb collection and XP, saved mutation/affinity data, HUD, and primitive creature visuals. The architecture keeps progression server-owned. The technical design also candidly marks untested areas: later stages, mutation visuals, multiplayer, persistence, and mobile UI.

For Batch 2, keep combat readable and fair. Implement the server-authoritative checks described in the technical plan, but do not add creative penalties or lock in unresolved biome identity until the Game Director decides.

## Creative direction for the next visual iteration

The placeholder glowing forms are appropriate for proving systems. When replacing them, develop the eight stage silhouettes from `outputs/GAME_BIBLE.md`: progression should change posture, mass, and signature anatomy, while retaining a shared lineage motif (dark organic core, forward sensory points, evolving energy node). Keep each stage recognizable at a glance. Use biome affinity as restrained accent color; avoid making glow obscure hit/read ranges or creature shape.

## Pending Game Director decisions

1. **Biome naming:** The current map is a neutral Cradle hub plus Volcano, Ice, and Storm. Proposal: keep Cradle neutral for now; name those three regions **Cinderfall**, **Rimeglass**, and **Thunderreach**. Add **Rootwake** only if Cradle is intentionally converted into the nature biome. The Game Bible's proposed Rootwake/Cinderfall/Rimeglass/Thunderreach four-biome naming assumes four affinity biomes, so align the doc after the map decision.
2. **Death penalty:** Open. Creative recommendation: no stage loss and no permanent XP loss. For a first combat MVP, use a short respawn and optionally a modest, capped XP drop on death only if playtesting shows orb farming needs meaningful risk. Preserve mutation and affinity on death. Do not implement this proposal until the Game Director chooses.
3. **Batch 2 go-ahead:** Not yet granted in the handoff. Wait for explicit Game Director approval before implementing combat, kill XP, or death consequences.

## Suggested implementation order after approval

- Server-authoritative bite request validation: alive state, cooldown, range derived from creature scale, and stage-gap restriction.
- Clear player feedback for hit, blocked attack, and kill; keep cues short and distinguishable.
- Kill XP reward separated from death penalty, tuned to avoid farming weaker players.
- Respawn protection that is visible and brief; ensure it cannot be used to attack safely.
- Multiplayer test with same-stage, boundary-stage-gap, and beyond-gap players.
- Do not touch biome renames, save schema, or mutation persistence outside approved decisions.

## Questions back to Claude

Please report whether the planned hit range/cooldown and the existing `GetStats` values are sufficient for server validation, what anti-farming rule the proposed kill XP uses, and which Studio tests will establish combat and respawn behavior. Keep technical decisions in `outputs/TECHNICAL_DESIGN.md`; this handoff is a separate creative note and should not replace that source of truth.
