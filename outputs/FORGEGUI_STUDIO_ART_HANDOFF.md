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
- PR #25 has been merged (merge commit `78b8cab5d6a4d8926220c1ac0d456b362003f2c5`), so both Rift sigil image references and this handoff update are now on master.
- The ForgeGUI Studio plugin remains paired with the right place and shows “Connected. Waiting for a reviewed plan.” The existing in-game art remains Roblox image `75914878694376` in Team Create version 44; no live publish was made.
- The Reconnect flow succeeded; ForgeGUI now reports “Publishing enabled,” and the ForgeGUI MCP API confirms an active Roblox image-publishing connection for the account.
- The completed Rift image job (`635863c2-fd5b-4381-b6a2-5c551c4d0b7c`, artifact `mcp-artifact:635863c2-fd5b-4381-b6a2-5c551c4d0b7c:0`) was visually reviewed and matches the approved broken teal spiral / bone-white core direction. It was submitted once as Roblox Image publication `8a0cec1a-2fcd-49f1-a843-93f674f6aa33`; Roblox is still processing it and has not returned an asset ID yet. Do not repeat the publication request or replace the current in-game asset until this job completes. No new generation was started.

## Current outcome

The ForgeGUI Roblox Studio plugin is paired with the open PRIMAL SHIFT place. Earlier screenshots showed ForgeGUI's connection as “Connected,” and the publishing page showed Place1 / Place ID `113811058380500`, which matches the Studio place. The user has now signed in to ForgeGUI and confirmed “done.”

I used Studio to upload the existing transparent Rift sigil artwork and replace two placeholder text glyphs in the UI with the actual image. I saved the place as Team Create version **44** and did a quick Play check. The Rift mark rendered in the HUD beside the mutation label; Play stopped cleanly.

**This work is saved in the Studio Team Create place, but it has not been published to players.** The UI source changes were merged to GitHub master in PR #25. Studio and repository now contain the Rift sigil image references.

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

PR #25 merged the UI source sync to master in commit `78b8cab5d6a4d8926220c1ac0d456b362003f2c5`. Relevant repo files are:
- `src/ReplicatedStorage/UI/Views/EvolutionPlate.lua`
- `src/ReplicatedStorage/UI/Views/BossBar.lua`

The Studio edits were compared with current upstream files and merged through `codex/rift-sigil-ui` / PR #25. `EvolutionPlate.lua` and `BossBar.lua` now use `rbxassetid://75914878694376` for their Rift marks.

Recommended sequence for the next session:
1. Wait for publication `8a0cec1a-2fcd-49f1-a843-93f674f6aa33` to finish and read its Roblox asset ID from ForgeGUI; do not retry while status is publishing.
2. Import the approved image into Studio, update both view references to the new ID, save a Team Create version, and visually verify the HUD plus boss bar. The current saved game continues using `75914878694376` until this swap is verified.
3. In Studio, verify the boss bar sigil during a boss encounter and review the HUD on the intended phone and desktop sizes.
4. Save the Studio place after any new changes. Publish to players only when the owner explicitly requests it.

## Continuity for Claude and the new Codex account

Claude should treat this as a small view/art change, not a request to rework UIController, Layout, remotes, combat, or game progression. The image labels remain presentational. Please keep the architecture contract intact and avoid duplicate event listeners.

The user plans to continue from a separate Codex account. The next session should open this handoff first, then verify which GitHub, Roblox Studio, and ForgeGUI connections are available in that account. Account/tool access may need to be connected again; the Studio Team Create version and GitHub branch are persistent project state. The next Codex should continue with the repository comparison and code PR rather than repeating the already completed Studio upload.

## Notes for the user

- The ForgeGUI/Studio pairing shown earlier was for the right PRIMAL SHIFT place; “Place1” is its Studio display name.
- Studio changes are saved as version 44.
- No public publish was performed.
- The existing sigil now renders in the evolution HUD; the boss-bar substitution was made in source but was not separately verified in the live HUD during the brief smoke check.
- The ForgeGUI generation is complete but still needs visual review. Current game art uses the original uploaded asset.
