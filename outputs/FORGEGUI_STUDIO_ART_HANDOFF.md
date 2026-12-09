# PRIMAL SHIFT — ForgeGUI / Studio Art Handoff

**Prepared:** 2026-12-09  
**For:** Claude (game architecture and implementation) and the next Codex session (visual direction, UI, asset integration)  
**Repository:** [Beese-churger-arch/Roblox](https://github.com/Beese-churger-arch/Roblox)  
**Studio place:** Place ID `113811058380500`, Universe ID `10779779638`  
**Branch:** `codex/forgegui-art-handoff` (this handout only; master was not changed)

## Update from the next Codex session (2026-12-09)

- The saved Studio place remains connected in Edit mode at Place ID `113811058380500`, Universe ID `10779779638`.
- The ForgeGUI Studio plugin is visible and says “Connected. Waiting for a reviewed plan.”
- The Studio scripts still contain the image-based Rift mark and boss sigil using `rbxassetid://75914878694376`.
- PR #25 has been merged (merge commit `78b8cab5d6a4d8926220c1ac0d456b362003f2c5`), and PR #26 carries the refined image references plus this handoff update.
- The ForgeGUI Studio plugin is paired with the correct place. The place is now saved as Team Create version 45; the updated sigil was visible in a Play screenshot beside the mutation label. The place itself has not been published to players.
- The Reconnect flow succeeded; ForgeGUI reports “Publishing enabled,” and the ForgeGUI MCP API confirms an active Roblox image-publishing connection.
- The completed Rift image job (`635863c2-fd5b-4381-b6a2-5c551c4d0b7c`, artifact `mcp-artifact:635863c2-fd5b-4381-b6a2-5c551c4d0b7c:0`) was visually reviewed and matches the approved broken teal spiral / bone-white core direction. Roblox approved publication `8a0cec1a-2fcd-49f1-a843-93f674f6aa33` and assigned image ID `105428525446061`. The evolution HUD shows it; the boss bar references it in source but still needs a boss-encounter visual check.
- I also attempted one additive Riftwell centerpiece model. ForgeGUI's `generation_model_3d` tool refused it with “Generation locked. Upgrade your plan to use this tool.” No model was produced; stop paid 3D generation attempts until the account plan changes. The timed UI preview screenshots did not catch the boss bar on screen, so its image rendering remains unverified.

## Current outcome

The ForgeGUI Roblox Studio plugin is paired with the open PRIMAL SHIFT place. Earlier screenshots showed ForgeGUI's connection as “Connected,” and the publishing page showed Place1 / Place ID `113811058380500`, which matches the Studio place. The user has now signed in to ForgeGUI and confirmed “done.”

I used Studio to upload the existing transparent Rift sigil artwork and replace two placeholder text glyphs in the UI with the actual image. I saved the place as Team Create version **44** and did a quick Play check. The Rift mark rendered in the HUD beside the mutation label; Play stopped cleanly.

**The place is saved in Studio, but it has not been published to players.** PR #25 merged the first Rift sigil implementation. PR #26 now proposes switching both views to the refined approved Roblox image `105428525446061`.

## Studio changes made

Uploaded asset:
- Roblox image asset: `rbxassetid://75914878694376`
- Source image copied from the ForgeGUI account's existing transparent Rift image: `u1-e1-0.png` (1448×1086, about 1.17 MB), temporarily saved at `C:\Users\abira\Downloads\u1-e1-0.png`.
- A temporary local HTTP server was used only to transfer this image into Studio's Asset Server. It was stopped and its temporary workspace directory was removed.

Updated ModuleScripts:
- `ReplicatedStorage.UI.Views.EvolutionPlate`: replaced the text diamond glyph with an `ImageLabel` named `RiftMark`, 38×32, positioned at the upper right, `ScaleType.Fit`, white image tint and transparent background.
- `ReplicatedStorage.UI.Views.BossBar`: replaced the star glyph with an `ImageLabel` named `BossSigil`, 26×24, also using the uploaded asset with Fit scaling and white tint.

Visual check:
- Started a Studio Play session after saving.
- HUD showed the sigil next to “UNMUTATED” while the stage was STALKER.
- No error appeared that prevented the HUD from rendering. Play was stopped cleanly afterward.
- This was a narrow visual smoke check; it was not a full device, multiplayer, combat, or save test.

## ForgeGUI generation status

The original Rift artwork was uploaded to ForgeGUI as a **reference image**. The ForgeGUI Assets page showed it under My Upload, but it was not itself a generated/importable GUI asset. To see whether ForgeGUI could make a more polished emblem, one GUI generation was submitted with this intent: an isolated 64×64-readable dark teal broken spiral, warm bone-white core, fine teal edge, transparent background, closely following the existing sigil and with no panel or lettering.

That render completed after previously appearing stuck at 95%. The account displayed **Free Plan · 20 credits** afterward (it showed 30 before this single generation). The generated result appeared in the ForgeGUI conversation. I opened its “Open generated GUI” details panel, but it was still showing “Loading…” when this handoff was prepared. **The generated result has not been fully inspected, downloaded, or imported to Roblox.** Do not spend credits on another generation until reviewing the completed result and deciding whether it improves the in-game asset. No paid priority/“Skip the line” action was used.

The image currently visible in the game is the **original uploaded Rift sigil**, not the new ForgeGUI generation.

## Repository sync — next engineering step

PR #25 merged the first UI source sync to master in commit `78b8cab5d6a4d8926220c1ac0d456b362003f2c5`. PR #26 updates the same views to image ID `105428525446061`. Relevant repo files are:
- `src/ReplicatedStorage/UI/Views/EvolutionPlate.lua`
- `src/ReplicatedStorage/UI/Views/BossBar.lua`

The initial Studio edits were merged through `codex/rift-sigil-ui` / PR #25. The approved ForgeGUI artwork was then published as image `105428525446061`; the Studio place is saved as version 45 with both view scripts referencing it. PR #26 keeps repo source aligned with Studio.

Recommended sequence for the next session:
1. Review draft PR #26, which syncs both views to the approved image `105428525446061`.
2. In Studio, verify the boss bar sigil during a boss encounter and review the HUD on phone and desktop sizes. The evolution HUD was visually confirmed; the boss bar was not visible during this Play check.
3. The image asset is approved on Roblox, but the place remains unpublished. Publish the experience only when the owner explicitly requests it.

## Continuity for Claude and the new Codex account

Claude should treat this as a small view/art change, not a request to rework UIController, Layout, remotes, combat, or game progression. The image labels remain presentational. Please keep the architecture contract intact and avoid duplicate event listeners.

The user plans to continue from a separate Codex account. The next session should open this handoff first, then verify which GitHub, Roblox Studio, and ForgeGUI connections are available in that account. Account/tool access may need to be connected again; the Studio Team Create version and GitHub branch are persistent project state. The next Codex should continue with the repository comparison and code PR rather than repeating the already completed Studio upload.

## Notes for the user

- The ForgeGUI/Studio pairing shown earlier was for the right PRIMAL SHIFT place; “Place1” is its Studio display name.
- Studio changes are saved as version 44.
- No public publish was performed.
- The existing sigil now renders in the evolution HUD; the boss-bar substitution was made in source but was not separately verified in the live HUD during the brief smoke check.
- The ForgeGUI generation is complete but still needs visual review. Current game art uses the original uploaded asset.
