# PRIMAL SHIFT (Roblox)

Competitive evolution game: collect energy, fight, evolve, adapt to biomes.

## Layout
- `outputs/GAME_BIBLE.md`: creative source of truth (ChatGPT, Creative Director)
- `outputs/TECHNICAL_DESIGN.md`: implementation record (Claude, Technical Director)
- `outputs/PROJECT_STATUS.md`: status and decisions
- `src/`: Luau scripts exported from Roblox Studio. Paths mirror the Studio hierarchy
  (`src/ReplicatedStorage/Config.lua` is `ReplicatedStorage.Config`, and so on). `.server.lua` and `.client.lua`
  are Script and LocalScript; plain `.lua` files are ModuleScripts.
- `tools/arena_setup.lua`: builds the static arena, spawn and lighting in Studio
- `outputs/UI_FOUNDATION_CONTRACT.md`: who owns which UI file, the view API, and how to preview
- `tests/`: combat, boss and UI tests (see the header of each file for where to run it)

## Notes
- Studio is the source of truth for the live game; `src/` is re-exported after each batch.
- `ReplicatedStorage.Remotes` holds four RemoteEvents (`EvolveNotice`, `Bite`, `CombatFeedback`, `WorldEvent`) created in Studio, not in code.
- Branches: `master` is protected by convention; Claude works on `claude/technical` and opens pull requests.
