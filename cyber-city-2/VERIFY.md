# Cyber City 2 verification

Nothing counts as done until it passes here. One row per challenge once levels exist; the city
checks below run every round.

## City checks

| Check | Tool | Last passed | Result |
|---|---|---|---|
| Repo and place scripts identical | `tools/checksum.luau` + `tools/checksum.py` | 20 Dec 2026 | 12 of 12 match |
| Roads clear for driving (14 studs) | `tools/geometry_check.luau` | 20 Dec 2026 | 132 road parts, 0 blocked |
| Doorways clear inside and out | `tools/geometry_check.luau` | 20 Dec 2026 | 50 doors, 0 blocked |
| No overlaps between models | `tools/geometry_check.luau` | 20 Dec 2026 | 2709 solid parts, 0 overlaps |
| Sidewalks free of obstacles | `tools/geometry_check.luau` | 20 Dec 2026 | 164 bands, 0 blocked |
| Signs visible from the street | `tools/geometry_check.luau` | 20 Dec 2026 | 140 signs, 0 hidden |
| Screenshots of districts and entrances | Studio capture | 20 Dec 2026 | spawn, city overview, Downtown street, Level 1 door, Old Town gate, Harbour, Web, Factory, Crypto/Vault, Apex, map board close-up |

## Challenges

| # | Challenge | Solve harness | Cheat suite | Unit tests | Last passed |
|---|---|---|---|---|---|
| | (none built yet) | | | | |
