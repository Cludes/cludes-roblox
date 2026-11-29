# Cyber City (Roblox)

A small town built around the [smart house](../smart-house), turned into a hacking game. Each house in town is a level. You break in with an in-game terminal, survive the traps, grab the flag and hand it in at Cyber HQ for XP and a rank.

## The town

| Place | What it is |
|---|---|
| **Cyber HQ** | The spawn. Mission board, leaderboard, rank ladder, and the terminal where flags are submitted |
| **Level 1: Password House** | Breaking logins: clues around the yard, a smart lock, a laser hallway, a laptop and a router |
| **Level 2: Cipher Cottage** | Codebreaking: a base64 door code, then four messages hidden with ROT13, hex, Caesar and base64 |
| **Final Boss: The Mansion** | The smart house: get into the cave, beat the laser corridor and open the vault |
| **Main Street** | Shops (Byte Shop, Corner Store, Cafe 404, Pixel Pizza), a town park with a fountain and a playground, houses, trees, a bus stop |
| **Coming soon** | Two fenced plots for the next levels |

## The terminal

Walk up to any screen, keypad or laptop and press **E**. Commands:

```
help, missions, hint, whoami, clear, exit
ls, cat <file>
scan, connect <device>, disconnect
login <user> <password>, unlock <code>
decode b64|rot13|hex <text>, caesar <shift> <text>
submit FLAG{...}            (Cyber HQ only)
```

Three wrong logins or codes trigger a lockout and a trap. Press **M** for the missions panel.

## Progress

XP and captured flags save in a DataStore. Ranks: Script Kiddie (0), Apprentice (150), Hacker (350), Elite (600), Cyber Legend (850).

## Security design

The same rules as the smart house: the client only sends a line of text. Every file, password, code and flag lives in a server-only module, every command is rate limited, terminals only answer players standing next to them, and wrong guesses lock you out.

**The answers are not in this repo.** `src/server/Levels.luau` holds every password and flag, so it is git-ignored and lives only in the place. `Levels.example.luau` shows its shape. If you sync with Rojo, keep your own `Levels.luau` in `src/server`, or Rojo will remove the module from the place.

## Layout

```
src/server/   ServerScriptService.CyberCity (Cipher, Progress, World modules; Terminal and Boards scripts)
src/client/   StarterPlayerScripts.CyberCityClient (HUD, missions panel, terminal window, toasts)
```

## Adding a level

1. Build the house in `workspace.CyberCity.<LevelName>` with a `FrontDoor` part (attribute `SlideX` = how far it slides).
2. Tag each screen or keypad `Terminal` and give it a `Host` attribute.
3. Add the hosts and the mission to `Levels`.
4. Add any new trap to `World.trap`.
