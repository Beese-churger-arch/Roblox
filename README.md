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

## Syncing with Studio (Rojo)
`default.project.json` maps `src/` into the place (`ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts`). Edit scripts in the repo and Rojo pushes them to Studio, so each script is written once.
1. Install the Rojo plugin in Studio and the Rojo CLI (`rojo` 7.x) on your computer.
2. In this folder run `rojo serve`, then press Connect in the Studio plugin.
3. The first sync replaces Studio scripts with the repo versions: **save a copy of the place first.**
`$ignoreUnknownInstances` is on, so things that only exist in Studio (the four RemoteEvents under `ReplicatedStorage.Remotes`, the Arena, the Baseplate) are left alone. `tests/` and `tools/` are not synced.
