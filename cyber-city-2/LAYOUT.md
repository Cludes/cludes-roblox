# Cyber City 2 layout

The paper plan the city is built from. The numbers here come from
[src/shared/Layout.luau](src/shared/Layout.luau), which the builder, the map boards, the map screen,
the metro and the waypoint all read, so the doc and the place cannot drift apart.

Axes: **north is -Z, east is +X**, ground top is y = 0. All sizes in studs.

## The grid

A 3 x 3 grid of districts, 400 studs centre to centre, with The Core (the final boss tower) in the
middle and the spawn plaza just south of Downtown. A player meets the districts in a clockwise ring
starting at Downtown, so each new district is next door to the last one.

```
            x = -600      -200   0   200       600
  z = -600  +-------------+------+------+-------------+   North Ring Road
            |  HARBOUR    |  FORENSICS  |  FACTORY    |
     -400   |  (4) teal   |  (5) lime   |  (6) orange |
 SEA        |  16-20, B4  |  21-25, B5  |  26-30, B6  |
     -200   +-------------+------+------+-------------+   Firewall Street
 (west of   |  WEB QUARTER |  THE CORE  |  CRYPTO     |
  x -614)   |  (3) magenta|  APEX TOWER|  HEIGHTS (7)|
        0   |  11-15, B3  |  final boss|  31-35, B7  |
      200   +-------------+------+------+-------------+   Packet Street
            |  OLD TOWN   |  DOWNTOWN  |  VAULT      |
      400   |  (2) amber  |  (1) cyan  |  DISTRICT(8)|
            |  6-10, B2   |  1-5, B1   |  36-40, B8  |
      600   +-------------+------+------+-------------+   South Ring Road
                                 |
                          SPAWN PLAZA + CYBER HQ (z 614..800)
            Seawall Rd  Kernel Ave  Root Blvd  Proxy Ave  East Ring Rd
```

| Measure | Value |
|---|---|
| District centres | x and z in {-400, 0, 400} |
| Arterial roads | 28 wide, centre lines at x and z = -600, -200, 200, 600 |
| District extent | centre +-186 (road edge to road edge) |
| High street (east-west, through each district centre) | 16 wide |
| Cross street (north-south, through each district centre) | 16 wide; 40 wide where it is Root Boulevard |
| Root Boulevard | x = 0, 40 wide, from the South Ring Road (the spawn plaza is pedestrian) to the North Ring Road, split by Apex Square |
| Apex Square | square roundabout round The Core: island +-60, ring road 60 to 80 from the centre |
| Sidewalks | 5 wide on every block edge |
| Heights | road top 0.2, lot top 0.7, sidewalk top 0.8 |
| City edge | ring road outer edge at +-614; sea west of x -614 |

## Districts

| # | District | Theme | Colour | Centre | High street | Cross street | Boss tower |
|---|---|---|---|---|---|---|---|
| 1 | Downtown | Logins and passwords | cyan 0,190,255 | (0, 400) | Login Lane | Root Boulevard | Uplink Tower |
| 2 | Old Town | Classic ciphers and encodings | amber 255,165,50 | (-400, 400) | Scroll Street | Caesar Way | Clock Tower |
| 3 | Web Quarter | What the browser hides | magenta 255,60,190 | (-400, 0) | Cookie Street | Markup Way | Web Spire |
| 4 | Harbour | Networking | teal 30,220,170 | (-400, -400) | Dock Street | Anchor Way | Lighthouse |
| 5 | Forensics Lab | Digital detective work | lime 150,240,60 | (0, -400) | Evidence Street | Root Boulevard | Lens Tower |
| 6 | Factory | Reverse engineering | orange 255,85,30 | (400, -400) | Gear Street | Bolt Way | Smokestack |
| 7 | Crypto Heights | Hashes, keys and cryptography | violet 150,90,255 | (400, 0) | Hash Street | Keyring Way | Cipher Spire |
| 8 | Vault District | Multi-stage chains | gold 255,210,40 | (400, 400) | Chain Street | Lock Way | Strongroom |
| 9 | The Core | Final boss | red 255,40,60 | (0, 0) | Core Street | Root Boulevard | Apex Tower |

Every district has a gateway arch over each of its four entrances (where its high street and
cross street meet an arterial), with the district name, theme and level range on both faces and a
map board beside it.

## Lots

Each district has 8 lots along its high street. Slots 1-4 are on the north side (west to east,
doors face south); slots 5-8 are on the south side (east to west, doors face north), so walking the
high street out and back passes them in number order.

- Slots 1-5: the district's five levels.
- Slot 6: the boss tower, which is also the district's landmark and skyline tower.
- Slot 7: the district plaza: metro stop and map board.
- Slot 8: decor (secret rooms and extras later).

Level buildings have a 52 x 52 footprint with a walk-in ground floor, the facade 6 studs back from
the sidewalk. Behind each lot, deeper in the block (z = district centre +-130), sits a skyline filler
building.

| # | Level | District | Week | Building centre (x, z) | Door faces | Address |
|---|---|---|---|---|---|---|
| 1 | Welcome Desk | Downtown | 1 | (-145.75, 355) | S | 1 Login Lane |
| 2 | Sticky Note Office | Downtown | 1 | (-65.25, 355) | S | 2 Login Lane |
| 3 | Default Login Depot | Downtown | 4 | (65.25, 355) | S | 3 Login Lane |
| 4 | Lockout Gym | Downtown | 4 | (145.75, 355) | S | 4 Login Lane |
| 5 | Reset Desk | Downtown | 4 | (145.75, 445) | N | 5 Login Lane |
| 6 | Caesar's Bakery | Old Town | 5 | (-542.75, 355) | S | 6 Scroll Street |
| 7 | Number Bookshop | Old Town | 5 | (-456.25, 355) | S | 7 Scroll Street |
| 8 | Base64 Post Office | Old Town | 5 | (-343.75, 355) | S | 8 Scroll Street |
| 9 | Nesting Doll Toyshop | Old Town | 5 | (-257.25, 355) | S | 9 Scroll Street |
| 10 | Telegraph Office | Old Town | 5 | (-257.25, 445) | N | 10 Scroll Street |
| 11 | View Source Cafe | Web Quarter | 3 | (-542.75, -45) | S | 11 Cookie Street |
| 12 | Robots Records | Web Quarter | 3 | (-456.25, -45) | S | 12 Cookie Street |
| 13 | Cookie Jar | Web Quarter | 3 | (-343.75, -45) | S | 13 Cookie Street |
| 14 | Client-Side Club | Web Quarter | 8 | (-257.25, -45) | S | 14 Cookie Street |
| 15 | SQL Saloon | Web Quarter | 4 | (-257.25, 45) | N | 15 Cookie Street |
| 16 | Port Authority | Harbour | 2 | (-542.75, -445) | S | 16 Dock Street |
| 17 | Scan Shack | Harbour | 2 | (-456.25, -445) | S | 17 Dock Street |
| 18 | Packet Pier | Harbour | 6 | (-343.75, -445) | S | 18 Dock Street |
| 19 | Wi-Fi Ferry | Harbour | 6 | (-257.25, -445) | S | 19 Dock Street |
| 20 | DNS Dockyard | Harbour | 2 | (-257.25, -355) | N | 20 Dock Street |
| 21 | Log Office | Forensics Lab | 6 | (-145.75, -445) | S | 21 Evidence Street |
| 22 | File Type Lab | Forensics Lab | 9 | (-65.25, -445) | S | 22 Evidence Street |
| 23 | Metadata Gallery | Forensics Lab | 6 | (65.25, -445) | S | 23 Evidence Street |
| 24 | Stego Studio | Forensics Lab | 9 | (145.75, -445) | S | 24 Evidence Street |
| 25 | Disk Lab | Forensics Lab | 9 | (145.75, -355) | N | 25 Evidence Street |
| 26 | Strings Mill | Factory | 7 | (257.25, -445) | S | 26 Gear Street |
| 27 | Code Reading Room | Factory | 7 | (343.75, -445) | S | 27 Gear Street |
| 28 | Patch Works | Factory | 7 | (456.25, -445) | S | 28 Gear Street |
| 29 | Transformation Plant | Factory | 10 | (542.75, -445) | S | 29 Gear Street |
| 30 | Keygen Foundry | Factory | 12 | (542.75, -355) | N | 30 Gear Street |
| 31 | Hash House | Crypto Heights | 5 | (257.25, -45) | S | 31 Hash Street |
| 32 | Substitution Salon | Crypto Heights | 11 | (343.75, -45) | S | 32 Hash Street |
| 33 | Vigenere Villa | Crypto Heights | 11 | (456.25, -45) | S | 33 Hash Street |
| 34 | XOR Exchange | Crypto Heights | 11 | (542.75, -45) | S | 34 Hash Street |
| 35 | RSA Rooftop | Crypto Heights | 11 | (542.75, 45) | N | 35 Hash Street |
| 36 | Recon Row | Vault District | 12 | (257.25, 355) | S | 36 Chain Street |
| 37 | Sniffer's Alley | Vault District | 12 | (343.75, 355) | S | 37 Chain Street |
| 38 | Config Cellar | Vault District | 12 | (456.25, 355) | S | 38 Chain Street |
| 39 | Binary Search Bank | Vault District | 10 | (542.75, 355) | S | 39 Chain Street |
| 40 | Mansion Heist | Vault District | 10 | (542.75, 445) | N | 40 Chain Street |

| Boss | Tower | District | Centre (x, z) | Plaza and metro (slot 7) | Decor (slot 8) |
|---|---|---|---|---|---|
| B1 | Uplink Tower | Downtown | (65.25, 445) | (-65.25, 445) | (-145.75, 445) |
| B2 | Clock Tower | Old Town | (-343.75, 445) | (-456.25, 445) | (-542.75, 445) |
| B3 | Web Spire | Web Quarter | (-343.75, 45) | (-456.25, 45) | (-542.75, 45) |
| B4 | Lighthouse | Harbour | (-343.75, -355) | (-456.25, -355) | (-542.75, -355) |
| B5 | Lens Tower | Forensics Lab | (65.25, -355) | (-65.25, -355) | (-145.75, -355) |
| B6 | Smokestack | Factory | (456.25, -355) | (343.75, -355) | (257.25, -355) |
| B7 | Cipher Spire | Crypto Heights | (456.25, 45) | (343.75, 45) | (257.25, 45) |
| B8 | Strongroom | Vault District | (456.25, 445) | (343.75, 445) | (257.25, 445) |
| F | Apex Tower | The Core | (0, 0) | Apex Square | |

Heights: level buildings 34 to 58, boss towers 110 to 170 (each a different silhouette), Apex Tower
about 420, so the final boss dominates the skyline from anywhere in the city.

## Streets and signs

| Street | Runs | Line | Width |
|---|---|---|---|
| North Ring Road | east-west | z = -600 | 28 |
| Firewall Street | east-west | z = -200 | 28 |
| Packet Street | east-west | z = 200 | 28 |
| South Ring Road | east-west | z = 600 | 28 |
| Seawall Road | north-south | x = -600 | 28 |
| Kernel Avenue | north-south | x = -200 | 28 |
| Proxy Avenue | north-south | x = 200 | 28 |
| East Ring Road | north-south | x = 600 | 28 |
| Root Boulevard | north-south | x = 0 | 40 |
| District high streets | east-west | z = -400, 0, 400 | 16 (name changes at each district line) |
| District cross streets | north-south | x = -400, 400 | 16 (name changes at each district line) |

Every crossing of an east-west line and a north-south line has a sign post on its north-east
corner with two blades. Where a street's name changes at the crossing, the blade shows both
(`< Scroll Street | Login Lane >`). 48 crossings plus Apex Square.

## Spawn plaza and HQ

- Plaza x -110..110, z 614..800, south of the South Ring Road.
- Spawn at (0, 0.8, 690), facing north up Root Boulevard with Apex Tower at the far end.
- Cyber HQ at (0, 755), door facing north: flag hand-in, missions, leaderboard.
- City map board and the Central metro stop (-80, 690) on the plaza.

## Getting around

- Metro: one stop in every district plaza (slot 7) plus Central at the spawn plaza.
- Waypoint: pick a mission and a beam plus an arrow lead to its door.
- Map screen (M): every level, its district and its status (locked, available, found, handed in).
- Beacons: a tall light over each level that is unlocked and not yet finished (shown per player).

## Outside the grid (planned)

- Sea: west of x -614, with Harbour piers at z -400.
- Cyber Circuit race track: east of the Vault District, x 660..1100, z 200..900.
- The cave: under a ridge north of the North Ring Road.
- The mansion (smart house): in the Vault District as Level 40 Mansion Heist.
