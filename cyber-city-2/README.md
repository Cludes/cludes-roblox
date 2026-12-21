# Cyber City 2

A neon hacking city for a mentoring game, built in its own Roblox place ("Hacker City"). A player
learns cyber security by breaking into buildings with an in-game terminal: 40 levels in 8 themed
districts, a boss tower per district and Apex Tower as the final boss. It replaces
[Cyber City 1](../cyber-city), which stays in this repo as it was.

Status: round 3 done. The city is built (round 1), the core systems work (round 2) and Downtown is
playable end to end (round 3: Levels 1-5 and Boss 1). Old Town and the other districts come next:
see [BACKLOG.md](BACKLOG.md).

## Docs

| File | What it is |
|---|---|
| [LAYOUT.md](LAYOUT.md) | The city plan with coordinates: districts, streets, every level's building |
| [BACKLOG.md](BACKLOG.md) | What is built, what is next, and the review findings |
| [VERIFY.md](VERIFY.md) | What was checked and when it last passed |
| [GUIDE.md](GUIDE.md) | Owner's guide: systems, owner commands, anti-cheat, every challenge's method |

## How it is built

Everything is code. Nothing is placed by hand, so the city can be rebuilt from this folder.

| Folder | In the place | What it holds |
|---|---|---|
| `src/shared` | `ReplicatedStorage.CC2` | `Layout` (the one source of truth for positions, names and levels) and `MapDraw` (the map, drawn on boards and the map screen) |
| `build` | `ServerStorage.CC2Build` | Edit-time build stages. Each one replaces its own `workspace.City.<Stage>` model |
| `src/server` | `ServerScriptService.CC2` | The game: `Main` (wiring), `Shell` (terminal engine), `Terminals`, `Levels/*` (one module per challenge), `Progress`, `Secrets`, `Rules`, `Net`, `Guard`, `CheatLog`, `Metro` |
| `src/client` | `StarterPlayerScripts.CC2Client` | `Main`: HUD, terminal window, map screen, beacons, waypoint, metro menu, district tint |
| `tools` | `ServerStorage.CC2Tests` | Checks: `checksum`, `geometry_check`, `harness` (solves every challenge from clues), `cheats` (tries every shortcut), `UnitTest` |

Build order: `Ground`, `Streets`, `Gates`, `Buildings` (call `.run`), `Towers`, `Plazas`, `Stations`, `Interiors`, `Circuit`, `Hideouts`, `Rail`, `Neon`.
Run them from Studio's command bar or the MCP `execute_luau` tool. Clone each module before
requiring it, so an edited module is not served from the require cache:

```lua
local SS, RS = game.ServerStorage, game.ReplicatedStorage
local tmp = Instance.new("Folder", SS)
local function fresh(m) local c = m:Clone(); c.Parent = tmp; return require(c) end
local Kit, L, MapDraw = fresh(SS.CC2Build.Kit), fresh(RS.CC2.Layout), fresh(RS.CC2.MapDraw)
local B = fresh(SS.CC2Build.Buildings)
fresh(SS.CC2Build.Ground)(Kit, L)
fresh(SS.CC2Build.Streets)(Kit, L)
fresh(SS.CC2Build.Gates)(Kit, L, MapDraw)
B.run(Kit, L)
fresh(SS.CC2Build.Towers)(Kit, L, B)
fresh(SS.CC2Build.Plazas)(Kit, L, B, MapDraw)
fresh(SS.CC2Build.Stations)(Kit, L)
fresh(SS.CC2Build.Interiors)(Kit, L)
fresh(SS.CC2Build.Circuit)(Kit, L)
fresh(SS.CC2Build.Neon)(Kit, L)
print(fresh(SS.CC2Tests.geometry_check))
print(require(SS.CC2Tests.zfight_check:Clone())())
tmp:Destroy()
```

Studio cannot fetch from GitHub (the Studio assistant's HTTP allowlist), so scripts are copied
into the place and then proved identical: run `ServerStorage.CC2Tests.checksum` in Studio, save
its output to a file and run `python tools/checksum.py that-file.txt`.

## Player field guide

`docs/player/index.html` is the guide for players: map, controls, commands and what each job
teaches, never answers. Rebuild it after any title, week or objective change with
`python tools/build_player_page.py` (it reads Layout.luau and the level modules).

## The look

Night-time cyberpunk: purple haze, neon kerbs, lit windows, cyan and magenta street lamps, holo
billboards (every brand is made up), steam vents and a hologram over each district plaza. Signs
ignore scene lighting, so every name and number stays readable at night.

## Tests

In a Studio playtest (Play), run on the Server with the MCP `execute_luau` tool:

```lua
require(game.ServerStorage.CC2Tests.UnitTest.RunUnitTest)()        -- unit tests
game.ServerStorage.CC2TestHook:Invoke("harness")                    -- solve every challenge
game.ServerStorage.CC2TestHook:Invoke("cheats")                     -- try every shortcut
```

`CC2TestHook` only exists in Studio. The harness gets a player-level API (use a terminal, type,
walk to a station, read in-world text, ride the metro) and cannot reach the secrets.
