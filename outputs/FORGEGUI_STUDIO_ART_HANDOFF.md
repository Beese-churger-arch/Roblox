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
- The GitHub repository is now refreshed locally to current upstream master (`2299690`, which includes merged PR #24). The two Studio view changes were copied onto branch `codex/rift-sigil-ui` and committed as `c235b96` (`ui: use Rift sigil in evolution and boss bars`). This branch has not yet been pushed because the new Codex account does not currently have the GitHub plugin installed/connected. A GitHub plugin suggestion was surfaced to the user; after connecting it, push this branch and open a draft PR to master.
- The active ForgeGUI MCP account can read a completed Rift sigil image job (`635863c2-fd5b-4381-b6a2-5c551c4d0b7c`, artifact `mcp-artifact:635863c2-fd5b-4381-b6a2-5c551c4d0b7c:0`). It was not visually reviewed or imported. Its publication connection list is empty, so do not assume this MCP account can publish directly to Roblox. The tested in-game asset remains Roblox image `75914878694376`.
- No additional ForgeGUI generation was started in this session, no new Studio edit was made, and the place was not published.

## Current outcome

The ForgeGUI Roblox Studio plugin is paired with the open PRIMAL SHIFT place. Earlier screenshots showed ForgeGUI's connection as “Connected,” and the publishing page showed Place1 / Place ID `113811058380500`, which matches the Studio place. The user has now signed in to ForgeGUI and confirmed “done.”

I used Studio to upload the existing transparent Rift sigil artwork and replace two placeholder text glyphs in the UI with the actual image. I saved the place as Team Create version **44** and did a quick Play check. The Rift mark rendered in the HUD beside the mutation label; Play stopped cleanly.

**This work is saved in the Studio Team Create place, but it has not been published to players.** The UI source changes have not yet been copied into GitHub. Do not assume the repository matches Studio.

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

Master's current commit when checked was `8baa496be3f31370c3732c5a4bf71a6bcdd1f313`. Relevant repo files are:
- `src/ReplicatedStorage/UI/Views/EvolutionPlate.lua`
- `src/ReplicatedStorage/UI/Views/BossBar.lua`

There is an existing branch `codex/ui-text-scale-policy`; do not reuse or overwrite it. The Studio edits were compared to the current upstream files and copied into `codex/rift-sigil-ui`. Commit `c235b96` changes only `EvolutionPlate.lua` and `BossBar.lua`, replacing their placeholder glyphs with image labels. The code branch is local and still needs to be pushed after the GitHub connector is installed and connected in this Codex account. Then open a draft PR to master.

Recommended sequence for the next Codex session:
1. Confirm the connected Studio place is still Place ID `113811058380500`, then read the two live ModuleScripts and fetch their current master versions.
2. Compare carefully. Keep any upstream changes from Claude/master; make only the image-label substitution in the views. Do not overwrite either entire file from an old snapshot.
3. Once GitHub is connected in this Codex account, push `codex/rift-sigil-ui` and open a **draft PR** to master. Make clear the source is already saved as Team Create version 44.
4. Review the finished ForgeGUI render in its asset details/conversation. If it is a better fit, import it as a Roblox image and update the same asset references; otherwise keep the tested sigil `75914878694376`.
5. Re-test the UI in Studio after repository synchronization. The current check only verified that the sigil appeared in the HUD; verify the boss bar too and inspect the image on relevant screen sizes.
6. Only publish the place after the owner has reviewed the changes and explicitly wants the live Roblox experience updated. The place is currently saved, not published.

## Continuity for Claude and the new Codex account

Claude should treat this as a small view/art change, not a request to rework UIController, Layout, remotes, combat, or game progression. The image labels remain presentational. Please keep the architecture contract intact and avoid duplicate event listeners.

The user plans to continue from a separate Codex account. The next session should open this handoff first, then verify which GitHub, Roblox Studio, and ForgeGUI connections are available in that account. Account/tool access may need to be connected again; the Studio Team Create version and GitHub branch are persistent project state. The next Codex should continue with the repository comparison and code PR rather than repeating the already completed Studio upload.

## Notes for the user

- The ForgeGUI/Studio pairing shown earlier was for the right PRIMAL SHIFT place; “Place1” is its Studio display name.
- Studio changes are saved as version 44.
- No public publish was performed.
- The existing sigil now renders in the evolution HUD; the boss-bar substitution was made in source but was not separately verified in the live HUD during the brief smoke check.
- The ForgeGUI generation is complete but still needs visual review. Current game art uses the original uploaded asset.
