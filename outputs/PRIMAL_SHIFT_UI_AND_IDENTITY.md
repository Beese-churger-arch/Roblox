# PRIMAL SHIFT — UI & Identity Direction

**Owner:** ChatGPT, Creative Director  
**Status:** Proposed direction for Game Director review; based only on systems already present in Batch 3.  
**Updated:** 2026-12-02

## The identity problem

Evolution arenas, collectible orbs, and creature stages are familiar genre language. PRIMAL SHIFT needs one ownable visual idea that appears consistently in the creatures, UI, world events, and logo.

## Proposed signature: The Rift-Born

The creatures are not ordinary insects that grow larger. They are small organisms formed around a shard of a primordial planetary force. Evolution makes them more mythic and less insect-like: the original soft body remains as a recognizable core, while each stage develops an impossible anatomical feature—floating membranes, asymmetrical armor, elemental antlers, orbiting plates, or a crown-like energy structure.

The visual through-line is a **living rift**: a bright, irregular inner seam or node visible through the creature's body. It begins as a pinprick in Spark and becomes an expressive crest/halo in Sovereign. Mutation states alter the rift's behavior and color; biome affinity tints its edge. This gives the game one recognizable motif without adding a new gameplay system.

### Stage read

Keep the eight existing stage identities, but make their silhouettes feel like one lineage becoming a magical beast:

| Stage | Read at a glance | Rift expression |
| --- | --- | --- |
| Spark | Vulnerable larval mote with a translucent shell | Tiny warm-white pinprick |
| Drifter | Soft-bodied glider with long veil fins | A ribbon of light through the membrane |
| Stalker | Low six-limbed hunter; hooked forelimbs | A narrow slit between shoulder plates |
| Predator | Heavy jawed quadruped with crown horns | Split seam along jaw and chest |
| Titan | Upright guardian with broad mantle and long arms | Bright vertical core under a cracked breastplate |
| Colossus | Low plated beast with uneven legs and dorsal ridges | Several dim fault lines converging at the spine |
| Primordial | Asymmetric hovering giant with orbiting fragments | Open rift ring, visibly incomplete |
| Sovereign | Graceful apex beast, not a humanoid king | Complete luminous crown/halo around the core |

Preserve the different form families Claude has already made. This direction should sharpen those forms in a later pass, not discard the existing successful stage test.

## Palette decision

Approve the readability correction in principle: players must be able to read creatures against the arena. Keep the lighter late-afternoon lighting for playability, while restoring mood through cool shadow, atmospheric depth, and selective high-contrast landmarks. Bodies should use rich midtones rather than near-black or pale gray. The rift is the brightest element; ordinary body surfaces should not glow.

Palette system:

- Environment: blue-slate shadow, warm stone, jade and teal biome ground.
- Creature bodies: saturated mineral/organic midtones, darker than the energy node but still readable at a distance.
- Rift light: warm bone-white core with narrow biome-colored edge.
- Event danger: red-orange telegraph; boss identity: violet/acid-lime only for unmistakable boss health and event accents.
- Mutation: Chromatic = prismatic rift edge; Volatile = ember fissures; Celestial = pale gold and star-like motes.

## UI direction: Field Instrument

Make the interface feel like a compact survival instrument grown from the same world—not generic floating text. Use deep blue-slate translucent panels, thin bone-colored dividers, and one active accent at a time. Use Gotham/Roboto already available in Roblox; reserve large all-caps for stage and event calls, sentence case for instructions.

### In-game layout

- **Bottom center, persistent:** one compact evolution plate: stage number + stage name, XP amount, a segmented “growth” bar, and mutation/affinity as two small labeled chips. Keep this as the primary status surface.
- **Health:** align directly above the evolution plate, shorter than XP and use restrained coral. This groups player survival and progression without competing with the boss bar.
- **Top center, conditional:** boss bar in a narrow framed plate. Show boss name, phase/time, health, and contribution/reward feedback. During warning, collapse to one countdown banner; do not leave a giant boss panel on screen between events.
- **World event banners:** use one shared event presenter for boss warning, boss arrival, surge, and results; avoid overlapping independent labels. Distinguish event types with a small icon shape and color, not text color alone.
- **Combat:** retain Roblox’s mobile BITE control, but give it a clear biological/impact silhouette and one short cooldown/blocked state. Keep feedback near the upper-middle safe area, not over the center aiming view.
- **Responsive layout:** use scale-based sizing and safe-area padding. On small screens, collapse mutation and affinity labels to icon + short name; never let BITE overlap XP, health, or thumb reach.

### Motion and sound pairing

Use short, soft ease-out transitions for XP, health, and banners. Evolution is the one larger celebratory motion: plate expands once, rift color blooms, stage title resolves, then returns to compact state. Avoid constant pulse/glow loops that hide creature silhouettes.

## Scope guard

This direction only changes the art treatment and UI for built systems: stage, XP, mutation, affinity, player health, bite feedback, boss event/bar, and orb surge. Do not add shop, inventory, quests, crafting, or new progression screens in this pass.

## Handoff to Claude

Please retain the existing system architecture and event/data contracts. Treat this document as the UI/visual spec for a separate ChatGPT-owned implementation branch. Before wiring a UI redesign, list the current screen elements and safe-area behavior; then update existing HUD, CombatClient, and WorldClient presenters without duplicating event listeners or adding feature surfaces. The Game Director/Creative Director owns visual approval; Claude owns technical feasibility and implementation. The new light palette should keep late-afternoon readability, using richer body midtones and the rift motif for brand identity.

