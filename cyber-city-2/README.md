# Cyber City 2

A neon hacking city for a mentoring game, built in its own Roblox place ("Hacker City"). A player
learns cyber security by breaking into buildings with an in-game terminal: 40 levels in 8 themed
districts, a boss tower per district and Apex Tower as the final boss. It replaces
[Cyber City 1](../cyber-city), which stays in this repo as it was.

Status: round 1 done (city layout, streets, signs, districts, buildings, spawn, cyberpunk look).
The terminal, progress, anti-cheat and levels come next: see [BACKLOG.md](BACKLOG.md).

## Docs

| File | What it is |
|---|---|
| [LAYOUT.md](LAYOUT.md) | The city plan with coordinates: districts, streets, every level's building |
| [BACKLOG.md](BACKLOG.md) | What is built, what is next, and the review findings |
| [VERIFY.md](VERIFY.md) | What was checked and when it last passed |

## How it is built

Everything is code. Nothing is placed by hand, so the city can be rebuilt from this folder.

| Folder | In the place | What it holds |
|---|---|---|
| `src/shared` | `ReplicatedStorage.CC2` | `Layout` (the one source of truth for positions, names and levels) and `MapDraw` (the map, drawn on boards and the map screen) |
| `build` | `ServerStorage.CC2Build` | Edit-time build stages. Each one replaces its own `workspace.City.<Stage>` model |
| `tools` | `ServerStorage.CC2Tests` | Checks: `checksum` (place matches repo) and `geometry_check` (roads, doors, overlaps, walkways, sight lines) |

Build order: `Ground`, `Streets`, `Gates`, `Buildings` (call `.run`), `Towers`, `Plazas`, `Neon`.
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
fresh(SS.CC2Build.Neon)(Kit, L)
print(fresh(SS.CC2Tests.geometry_check))
tmp:Destroy()
```

Studio cannot fetch from GitHub (the Studio assistant's HTTP allowlist), so scripts are copied
into the place and then proved identical: run `ServerStorage.CC2Tests.checksum` in Studio, save
its output to a file and run `python tools/checksum.py that-file.txt`.

## The look

Night-time cyberpunk: purple haze, neon kerbs, lit windows, cyan and magenta street lamps, holo
billboards (every brand is made up), steam vents and a hologram over each district plaza. Signs
ignore scene lighting, so every name and number stays readable at night.
