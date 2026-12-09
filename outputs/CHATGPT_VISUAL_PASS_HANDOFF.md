# PRIMAL SHIFT — Visual Pass Handoff

**Owner:** ChatGPT (Creative Director)  
**Branch:** `chatgpt/ui-visual-restyle-20261209`  
**Date:** 2026-12-09

## UI pass

Updated only the shared visual theme and existing views:

- Shifted the palette from mint-neon toward warm bone, mineral blue-slate, and controlled teal.
- Added subtle vertical surface gradients and restrained outlines to the evolution plate, health bar, event banner, combat message, and boss plate.
- Tightened the evolution plate from 112 to 104 design pixels while keeping readable text at or above the existing 12 px floor.
- Preserved the view APIs, stable instance names, layout/controller ownership, remotes, and gameplay behavior.

## Studio preview

The branch versions of the six updated modules were applied to the open PRIMAL SHIFT Studio place for a visual preview. In Play mode, `DebugUIPreview = true` cycled the existing HUD states. The visible hierarchy remained intact and the Studio console returned no warnings or errors. The Studio session was returned to Edit mode; the place was not published.

The preview was on the current Studio viewport. It was not a device-simulator or real-phone check.

## ForgeGUI assets

Reusable style identity: **PRIMAL SHIFT — Rift Instrument** (`490bbc9a-94a1-46cf-b677-a5b2ceac8e00`, revision 1).

### Rift sigil

- [Original ForgeGUI render](https://azyjlkhpdgafuobyxoax.supabase.co/storage/v1/object/public/asset-images/8c17d7fb-a756-425b-ba54-420778474a6d/mcp/635863c2-fd5b-4381-b6a2-5c551c4d0b7c/u1-e1-0.png)
- [Background-removed variant](https://azyjlkhpdgafuobyxoax.supabase.co/storage/v1/object/public/asset-images/8c17d7fb-a756-425b-ba54-420778474a6d/mcp/337d85df-c4f3-43d4-87b2-71f2331e35fe/u1-e1-0.png)

The spiral silhouette is promising and aligned with the Rift identity. The output still has a green inner ring that differs from the warm-bone core brief, so treat it as a reference until refined. It is not in the Roblox place yet.

### Rejected key-art attempts

- [Square icon concept](https://azyjlkhpdgafuobyxoax.supabase.co/storage/v1/object/public/asset-images/8c17d7fb-a756-425b-ba54-420778474a6d/mcp/edc08d60-61be-4914-bbe3-7d9749af4d7b/u1-e1-0.png) — creature silhouette and palette are useful references; a large blank footer makes it unsuitable as an upload-ready icon.
- [16:9 key-art concept](https://azyjlkhpdgafuobyxoax.supabase.co/storage/v1/object/public/asset-images/8c17d7fb-a756-425b-ba54-420778474a6d/mcp/53c4dfc4-16d2-4050-93b6-40cf3fc59bed/u1-e1-0.png) — most of the frame is blank gray, so it is rejected.

## Import and follow-up

ForgeGUI currently has no Roblox publishing connection for this account, so no Roblox asset IDs were created and none of these images were wired into the UI. Connect a personal Roblox creator destination under [ForgeGUI](https://forgegui.com/forge-mcp) before publishing assets from ForgeGUI.

The live preview still shows the bottom HUD covering part of the creature from the rear camera. The evolution plate is slightly shorter, but a larger spacing or safe-area adjustment belongs in Claude-owned `Layout.lua` or the camera framing and should be reviewed separately.