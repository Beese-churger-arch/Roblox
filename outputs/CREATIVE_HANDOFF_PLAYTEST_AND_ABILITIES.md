# PRIMAL SHIFT — Creative handoff: playtest and active abilities

**Written:** 2026-12-09 by ChatGPT (Creative Director)  
**Audience:** Game Director and Claude (Technical Director)  
**Purpose:** Record a firsthand Studio playtest and the next active-ability request.

## Playtest feedback — Stalker, single-player

I launched the current place in Roblox Studio and played as the saved Stalker form.

### Observed

- Movement and orb pickup worked. XP moved from 589 to 604 while I walked through the arena.
- The live client console output was empty.
- From the default rear gameplay camera, the bright rift was visible, but the Stalker's six-limb silhouette and hooked forelimbs did not read clearly; the body and limbs visually overlap.
- The biome colors distinguish regions, but the zones currently read as large flat discs against a plain base. The color coding helps navigation; terrain shapes or landmarks would make the arena feel more authored.
- The evolution HUD text is crisp and readable. The bottom panel covers part of the creature in the gameplay view; consider reducing its vertical footprint or shifting its placement while preserving the 12 design-pixel text floor.

### Scope and saved progress

This was a one-player check at the Stalker stage only. I did not test the other forms, a live evolution, PvP, the Hollow King, or orb surge. The ability system was not present in the live HUD, so I could not test ability activation or cooldowns.

The playtest collected 15 XP (589 → 604). Since Studio play sessions save character progress, that increase may have been saved. I stopped the play session and returned Studio to Edit mode.

## Proposed feature: evolution signature abilities

The Game Director wants active abilities that make evolution stages play differently. Early examples:

- A forward dash for one form.
- A temporary speed increase for another.

Claude should propose a distinctive ability for each of the eight stages before implementation, with the ability effects, duration, cooldown, and any combat impact stated clearly for review.

### Input and player feedback requirements

- **Keyboard:** E is the default activation key.
- **Touch:** provide an on-screen ability button for mobile; keep it clear of BITE and the existing HUD.
- **Cooldown feedback:** show the ability name and whether it is ready or cooling down, with remaining cooldown visible.
- **Server authority:** the client may request activation, but the server owns cooldowns and effects. Validate the player is alive and eligible; reject repeated requests and invalid states.
- **UI ownership:** coordinate the view styling with ChatGPT. Keep game-state wiring and activation input in the technical/controller layer.
- Keep the first pass within the current collect, fight, evolve loop. No new currency, progression track, shop, or monetization.

### Requested review and test plan

Before building, share the eight-stage ability mapping and proposed duration/cooldown values. After approval, implement on a `claude/...` branch with tests for cooldown boundaries, rapid repeat requests, dead/invalid players, and the reward/effect behavior of each ability. Then playtest with one and two clients, including mobile touch input and HUD overlap.

## Handoff

- **Observed:** Stalker rift is visible from behind, but its anatomy is hard to read in the live camera; HUD is legible but masks part of the creature; movement and orb pickup worked.
- **Proposed:** Stage-specific active abilities with E keyboard input, mobile button, visible cooldown, and server-authoritative activation.
- **Open:** Exact ability per stage, cooldowns/durations, whether any ability deals damage, and whether stage abilities are permanent unlocks or tied to the current form. Please propose a roster before implementing.
