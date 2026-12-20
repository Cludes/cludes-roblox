# Cyber City 2 verification

Nothing counts as done until it passes here. One row per challenge once levels exist; the city
checks below run every round.

## City checks

| Check | Tool | Last passed | Result |
|---|---|---|---|
| Repo and place scripts identical | `tools/checksum.luau` + `tools/checksum.py` | 20 Dec 2026 | 35 of 35 match |
| Roads clear for driving (14 studs) | `tools/geometry_check.luau` | 20 Dec 2026 | 132 road parts, 0 blocked |
| Doorways clear inside and out | `tools/geometry_check.luau` | 20 Dec 2026 | 50 doors, 0 blocked |
| No overlaps between models | `tools/geometry_check.luau` | 20 Dec 2026 | 2723 solid parts, 0 overlaps |
| Sidewalks free of obstacles | `tools/geometry_check.luau` | 20 Dec 2026 | 164 bands, 0 blocked |
| Signs visible from the street | `tools/geometry_check.luau` | 20 Dec 2026 | 140 signs, 0 hidden |
| Unit tests (Rules, Secrets, Net, Progress, Guard, Shell) | `tools/UnitTest` | 20 Dec 2026 | 49 of 49 pass |
| Cheat suite (25 checks) | `tools/cheats.luau` | 20 Dec 2026 | 25 of 25 refused and logged: copied flag, skipped step, flag without proof, far terminal, unopened terminal, 8 kinds of bad input, spam, owner commands by others, teleport, metro abuse, unknown requests, double hand-in, legal metro ride not flagged |
| Client UI | Studio playtest capture | 20 Dec 2026 | terminal window, map screen with status colours, waypoint beam, district tint, HUD |
| Save safety against the real DataStore | Studio playtest | 20 Dec 2026 | Studio API access is off: every load failed, the player got a blank unsaved record and nothing was written |
| Screenshots of districts and entrances | Studio capture | 20 Dec 2026 | spawn, city overview, Downtown street, Level 1 door, Old Town gate, Harbour, Web, Factory, Crypto/Vault, Apex, map board close-up |

## Challenges

| # | Challenge | Solve harness | Cheat suite | Unit tests | Last passed |
|---|---|---|---|---|---|
| HQ | Cyber HQ hand-in | used by every run | 12 HQ checks | Shell, Rules | 20 Dec 2026 |
| 1 | Welcome Desk | pass on 3 fresh servers (flags 5b.., 7c.., b7..) | 4 checks specific to it | Shell | 20 Dec 2026 |
