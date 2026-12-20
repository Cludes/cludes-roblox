# Cyber City 2 owner's guide

For the place owner. It explains how every answer is made and found, never the answer itself:
answers are rolled fresh on every server and are different for every player. To see this
server's answers in game, open any terminal and type `secrets` (owner only).

## How the game works

- Every numbered building is a challenge. A player opens its terminal (walk up, press E), finds
  the flag, then hands it in at Cyber HQ with `submit CC2{...}`.
- The order is fixed: Level 1, 2, 3, 4, 5, then Boss 1, then Level 6 and so on, district by
  district, and finally Apex Tower. A terminal of a challenge that is still locked will not open;
  the player gets a message naming their next mission.
- Flags look like `CC2{slug_1a2b3c4d}`. The eight hex characters come from a per-server secret
  and the player's user id, so every player's flag is different and changes every server.
- Hints: `hint` at a level's terminal gives the next of three hints. Each hint takes 10% off that
  level's XP, never below half.
- XP and ranks: levels pay 100 to 250 XP (more in later districts), bosses 450 to 800, Apex
  3000. Ranks: Script Kiddie 0, Packet Pusher 600, Code Breaker 1800, Shell Runner 3600, Root
  Hunter 6000, Zero Day 9000, Apex Legend 12500.

## Getting around

- M (or the MAP button) opens the city map: green handed in, white found, bright available,
  grey locked. Click a mission to point the waypoint beam at it.
- The beam points at the player's next mission automatically until they pick another one or
  press HIDE BEAM.
- A beacon of light stands over every building the player can do now.
- Metro: a kiosk at Central (spawn plaza) and at every district plaza. Press E on the kiosk and
  pick a stop.

## Owner commands (any terminal)

| Command | What it shows |
|---|---|
| `secrets` | This server's answers for you |
| `secrets <player>` | This server's answers for that player |
| `cheatlog` | The last 40 cheat log entries on this server |
| `cheatlog all` | The saved cheat log from earlier servers |
| `progress <player>` | Their XP, rank, what they handed in, what they found, their next mission |

Anyone else typing these gets "permission denied" and a cheat log entry.

## Anti-cheat

- The server decides everything. The client only sends a line of text for the terminal it has
  open, or a small request (close, metro stop, refresh). Every remote call is checked for type,
  length, allowed characters and rate (4 lines a second, bursts of 10), and the player must stand
  within 14 studs of the terminal.
- Steps must be earned by that player in that session. A terminal step that needs an earlier one
  refuses ("ACCESS DENIED") and logs a skipped step.
- HQ only accepts a flag the player uncovered themselves in this session. Another player's flag
  is refused and logged as copied; a correct flag without proof (for example read from
  `secrets`) is refused and logged.
- Movement: the server samples every player 4 times a second and logs impossible speed, flying
  and teleports. It never punishes. Server moves (metro, respawn) are allowed in advance.
- Saves: DataStore `CyberCity2_v1`, key `User_<userId>`, written with the user id for
  right-to-be-forgotten. If a load fails the player can still play but nothing is saved, so a
  real save is never overwritten. Saves retry, autosave every 60 seconds and on shutdown.
- Studio uses `CyberCity2_test` and `CyberCity2_cheatlog_test`, never the live stores. Studio API
  access is currently off for this place, so in Studio every load fails safely and nothing saves.

## Cyber HQ

- Where: the spawn plaza, south of the South Ring Road. Door faces the spawn.
- Terminal: `hq.desk` on the desk facing the door. Commands: `submit <flag>`, `missions`
  (next job, where it is, its course week and briefing), `rank`, and the files `readme.txt` and
  `ranks.txt`.

## Level 1: Welcome Desk

| | |
|---|---|
| District and building | Downtown, 1 Login Lane (north side of the high street, west end) |
| Course week | 1, First Flags |
| Objective | Look around a computer with `ls`, `cd` and `cat` |
| Terminal | `1.desk`, the desk at the back of the ground floor |
| Clues | Door sign; the "NEW AGENTS START HERE" notice on the back wall says press E and type help; the terminal banner says type `ls` |

Solution method:

1. Press E on the terminal and type `help`: it lists `ls`, `cd`, `cat`.
2. `ls` shows `welcome.txt`, `rules.txt` and the folder `staff/`.
3. `cat welcome.txt` says the badge is in the staff folder in `badge.txt`. Reading it is the step
   that unlocks the badge.
4. `cd staff`, `ls`, `cat badge.txt`: the flag appears.
5. Hand it in at HQ.

Hints: 1. use ls then cat welcome.txt; 2. cd into the folder it names; 3. the exact commands.

Trap: reading `staff/badge.txt` before `welcome.txt` says ACCESS DENIED (it is explained, and
reading welcome.txt then works). That attempt is logged as a skipped step.

Anti-cheat: the flag is per player and per server; the badge needs the welcome step from the
same player in the same session.

Lesson shown on hand-in: files and folders, and the three commands every hacker learns first.
