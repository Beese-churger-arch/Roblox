# PRIMAL SHIFT — Game Bible

**Status:** Living creative document  
**Owner:** Game Director (final approval); Creative Director maintains creative sections  
**Last updated:** 2026-11-29

## Purpose and collaboration

PRIMAL SHIFT is a Roblox game about a life-form adapting inside a dangerous primordial ecosystem. This document is the creative source of truth for lore, visual identity, creatures, and player-facing design. The technical implementation plan belongs in `TECHNICAL_DESIGN.md`, maintained by Claude as Technical Director. Record disagreements or unapproved proposals as open questions; do not silently treat them as decisions.

### Decision labels

- **Approved:** explicitly accepted by the Game Director.
- **Proposed:** a direction to review; not an implementation requirement.
- **Open:** needs a decision or feasibility assessment.
- **Deferred:** intentionally outside the current MVP.

## High concept

**PRIMAL SHIFT** is a competitive evolution game. Players collect biological energy, fight, gain experience, evolve into stronger forms, adapt to their surroundings, and join boss encounters.

**Creative promise:** Become a distinct organism shaped by the pressure of a living, changing world.

The game should establish its own identity and mechanics rather than reproduce another evolution game.

## MVP scope

The current technical proposal is one arena, 6–8 evolution stages, energy orbs, bite-based PvP, stage-gap combat restrictions, one mutation roll, a leaderboard, saving, and one boss event. Treat this as the working MVP proposal pending technical assessment and Game Director approval. Pets, rebirth, daily rewards, additional maps and bosses, and advanced evolution branches are deferred.

## Core loop

Collect biological energy → fight other players → gain XP → evolve → adapt to the environment → participate in boss encounters.

## Evolution ladder

Names below are **proposed**, not final: Spark → Drifter → Stalker → Predator → Titan → Colossus → Primordial → Sovereign.

Evolution must be apparent at a glance. Each stage should change silhouette, posture, and perceived weight, while retaining enough lineage features that the player recognizes a continuing transformation. Avoid using size alone as the progression signal.

### Proposed eight-stage creature art direction

Maintain a shared biological lineage: a dark smooth core, two forward sensory points, and a luminous energy node that grows and changes through evolution. Affinity can tint accents while the main silhouette remains stage-readable.

| Stage | Shape and posture | Color direction | Signature feature |
| --- | --- | --- | --- |
| Spark | Tiny hovering teardrop; quick turns | Deep teal, lime core | Two short antennae and a pulsing nucleus |
| Drifter | Low floating oval with trailing tail | Blue-green, pale cyan | Ribbon membrane streaming behind it |
| Stalker | Lean quadruped; low shoulders, long rear legs | Moss-dark, amber eyes | Swept-back horns and balancing tail |
| Predator | Broad chest, forward lean, pronounced jaw | Charcoal teal, ember accents | Split jaw and plated brow |
| Titan | Tall biped, heavy arms, grounded stance | Slate, biome-colored seams | Natural shield-like shoulder mantle |
| Colossus | Massive four-limbed form, low center | Dark stone, sparse glow | Crown of asymmetrical dorsal spines |
| Primordial | Towering asymmetrical mass, partial levitation | Near-black, vivid internal energy | Broken halo of floating bone-like plates |
| Sovereign | Elegant upright apex, poised rather than bulky | Deep body tone, controlled multicolor highlights | Crest framing the core; unmistakable outline |

These are concept briefs, not a demand to replace existing blockout models. Keep glowing shapes as placeholders while exploring readable silhouettes.

## Visual identity and art direction

**Proposed direction:** a stylized primordial world with vivid, readable Roblox visuals. The environment carries mystery and age; creatures, combat, and energy carry color and clarity.

- **Keywords:** primal, adaptive, volatile, monumental.
- **Signature motif:** a split spiral combining growth rings and a genetic helix. Potential uses include the logo, landmarks, mutation marks, and UI accents.
- **Logo brief:** bold compact “PRIMAL SHIFT” lettering with a subtle transformation or split through “SHIFT,” paired with a simple spiral emblem that remains legible at small sizes.
- **World foundation palette:** deep forest teal, charcoal stone, muted soil, and restrained fog.
- **Energy accent:** acid-lime for collectible orbs and progression feedback.
- **Biome accents:** verdant jade, ember orange, frost cyan, and storm violet.
- **Form language:** chunky sculpted shapes, exaggerated proportions, clean silhouettes, and selective surface detail.
- **Readability rule:** reserve the brightest glow for mutations, attacks, and objectives. Use fog and darkness sparingly so threats and paths remain visible.

This visual direction remains a proposal until approved by the Game Director.

## Arena and biome identities

The proposed arena brings four distinct regions together around a shared central landmark. Regions should differ through terrain shape, vegetation or hazards, lighting, and ambient particles—not color alone. Paths between them should remain easy to read.

| Biome | Proposed name | Identity and accent |
| --- | --- | --- |
| Nature | Rootwake | Growth and vitality; verdant jade |
| Fire | Cinderfall | Aggression and offense; ember orange |
| Ice | Rimeglass | Endurance and defense; frost cyan |
| Lightning | Thunderreach | Speed and mobility; storm violet |

**Naming note:** the current handoff reports three biome zones. Keep Thunderreach reserved until a fourth zone is confirmed. Proposed short tagline: **“Evolve. Adapt. Dominate.”**

Biome affinity is an **approved direction**. The listed names, bonuses, progression, and implementation details remain proposals. Activity and orb collection may build independent affinity per biome. Milestones may grant titles, cosmetics, and small bonuses. Avoid large combat advantages that force players to stay in one region. Stage appearances may later reflect affinity (for example, Ember Titan versus Frost Titan); advanced variants are future scope.

## Mutations

Permanent mutation rolls are an **approved direction for now**. The persistence boundary—across the entire save or only the current evolutionary life—remains open and must be resolved before implementation.

| Mutation | Proposed rarity | Proposed effect | Proposed visual |
| --- | ---: | --- | --- |
| Chromatic | 5% | 1.25× XP; +5% movement | Iridescent surface sheen |
| Volatile | 1% | 1.75× XP; +8% bite damage | Glowing fissures |
| Celestial | 0.1% | 2.5× XP; +10% bite damage; +5% movement | Restrained cosmic aura |

**XP multipliers apply to all XP a player earns** (orbs, kills and boss rewards; decided 2026-12-10). The world boss reward pool is a budget of base XP: a mutated player is paid the multiplier on top, so the total paid can exceed the pool.

All rates, bonuses, and visuals are proposals. Mutation visuals should evolve with the creature while leaving its stage recognizable.

## Bosses

The Hollow King is the recommended MVP boss concept: an ancient predator using ground slams, frontal bites, and dangerous ground zones. The Void Mother and World Eater are future concepts. The suggested schedule (15-minute interval, 60-second warning, 180-second encounter) and contribution-based rewards are proposals, not approved requirements.

## Future differentiator

**Evolution Echo** is deferred: defeating another player could temporarily grant an adaptation based on their combat profile (damage, speed, or defense), perhaps for 90 seconds. Not part of the MVP.

## Open decisions

1. Approve or revise the stylized primordial visual direction.
2. Finalize the eight stage names and stage-by-stage creature silhouettes.
3. Define the four biome visual motifs and decide whether affinity changes creature appearance in the MVP.
4. Decide whether permanent mutations persist through future rebirths (if rebirth is later added) or only through the current evolutionary life.
5. Confirm MVP scope after Claude’s feasibility review.

## Change log

- **2026-11-29:** Created the living creative source of truth from the project brief. Added the proposed visual identity and preserved approval status for unresolved concepts.
