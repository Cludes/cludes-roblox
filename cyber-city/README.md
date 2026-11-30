# Cyber City (Roblox)

A small town built around the [smart house](../smart-house), turned into a hacking game. Each house in town is a level. You break in with an in-game terminal, survive the traps, grab the flag and hand it in at Cyber HQ for XP and a rank.

## The town

Cyber Court is a round garden town, laid out like Brondby Haveby in Denmark: a ring of hedged, wedge-shaped lots with long gardens running in to a hub roundabout with parking, and one road out to the mansion. Each house sits at the rim facing the hub. The shops sit just outside the ring to the east and the park to the west.

| Lot | What it is |
|---|---|
| **South: Cyber HQ** | The spawn, on a triple lot facing up the road. Mission board, leaderboard, rank ladder, and the terminal where flags are submitted |
| **North-west: Level 1, Password House** | Breaking logins: clues around the yard, a smart lock, a laser hallway, a laptop and a router |
| **North-east: Level 2, Cipher Cottage** | Codebreaking: a base64 door code, then four messages hidden with ROT13, hex, Caesar and base64 |
| **East: Level 4, The Web Lab** | Websites: read the page source, follow robots.txt to a hidden admin panel, and get in by changing a cookie (curl, cookie) |
| **South-west: Level 5, The Detective Den** | Forensics: dig through a hacked server's login log and name the attacker's IP (grep) |
| **North: Level 3, The Mansion** | The smart house, out along the road to the plaza: the cave, the laser corridor and the vault |
| **West: FINAL BOSS, The Tower** | A 230-stud neon skyscraper that looms over the whole town. Five floors: a phishing inbox (poison gas), a hash-cracking hall (laser sweep), a lava run, a timed bomb, and a roof with a spinning blade. Each floor gives a piece of the master password. Needs Levels 1, 2, 4 and 5 |
| **The other lots** | Modern houses with pools, terraces, flower beds, sheds and vegetable patches |

Levels 4 and 5 are walk-in: the front door slides open as you approach (any part tagged `AutoDoor` does this, see `AutoDoors.server.luau`). The Web Lab is a server room with racks and a live dashboard screen; the Detective Den has a corkboard of red-string clues, filing cabinets and the hacked server.

Trees and parked cars are Creator Store models with every script stripped out before use. Two of the cars can be driven: walk up, press **E** (Drive), steer with WASD, and jump to get out. A car left alone drives itself back to its bay after a minute (any model tagged `DriveCar` works, see `Cars.server.luau` and `CarDriver.client.luau`). The place owner spawns in a batsuit; anyone can suit up at the display in the mansion's cave.

## The terminal

Walk up to any screen, keypad or laptop and press **E**. Commands:

```
help, missions, hint, whoami, clear, exit
hash <text>, access, cut <colour>
curl <path>, cookie <name>=<value>, grep <word> <file>
ls, cat <file>
scan, connect <device>, disconnect
login <user> <password>, unlock <code>
decode b64|rot13|hex <text>, caesar <shift> <text>
submit FLAG{...}            (Cyber HQ only)
```

Three wrong logins or codes trigger a lockout and a trap. Press **M** for the missions panel.

## Progress

XP and captured flags save in a DataStore. Ranks: Script Kiddie (0), Apprentice (150), Hacker (600), Elite (1300), Cyber Legend (2400, every flag).

## Security design

The same rules as the smart house: the client only sends a line of text. Every file, password, code and flag lives in a server-only module, every command is rate limited, terminals only answer players standing next to them, and wrong guesses lock you out.

`src/server/Levels.luau` holds every mission, password, code and flag (all invented for the game). It sits in ServerScriptService, so players' clients can never read it in game, but **reading it here spoils the levels**: play first.

## Layout

```
src/server/   ServerScriptService.CyberCity (Cipher, Progress, World, Tower, Levels modules; Terminal, Boards, Batsuit, AutoDoors, Cars scripts)
src/client/   StarterPlayerScripts.CyberCityClient (HUD, missions panel, terminal window, toasts) and CarDriver
```

## Adding a level

1. Build the house in `workspace.CyberCity.<LevelName>` with a `FrontDoor` part (attribute `SlideX` = how far it slides).
2. Tag each screen or keypad `Terminal` and give it a `Host` attribute.
3. Add the hosts and the mission to `Levels`.
4. Add any new trap to `World.trap`.
