# Cyber City: the owner's guide

How to run the game and help a player through it: one section per level, then the rest of the town, then how it's built. The player-facing page (map, controls, folded walkthroughs) is separate.

**No answers are written here.** Every password, code and PIN is rolled fresh each time a server starts, and the clues around town update to match. This guide says how each answer is made and where its clue is. To see the actual answers on the server you're in, type **`secrets`** at any terminal; it only works for the place owner.

## Contents

- [Running the game](#running-the-game)
- [Levels at a glance](#levels-at-a-glance)
- Levels: [1 Password House](#level-1-password-house) · [2 Cipher Cottage](#level-2-cipher-cottage) · [3 The Mansion](#level-3-the-mansion) · [4 The Web Lab](#level-4-the-web-lab) · [5 The Detective Den](#level-5-the-detective-den) · [6 The Key Fob](#level-6-the-key-fob) · [7 to 16: the course levels](#levels-7-to-16-the-course-levels) · [Final boss: The Tower](#final-boss-the-tower)
- [Around town](#around-town): cars, the rocket car, the taxi, time trials, getaways
- [The terminal](#the-terminal)
- [Progress and saving](#progress-and-saving)
- [Map and coordinates](#map-and-coordinates)
- [How it is built](#how-it-is-built)
- [Maintenance and gotchas](#maintenance-and-gotchas)

## Running the game

- **Place:** "Mentoring" (placeId 98808864342119). The experience is **private**: only you and people you add can join.
- **Players join from the Roblox app**, not Studio: https://www.roblox.com/games/98808864342119. Give a player **Play** permission in Game Settings > Permissions; only people who build with you need **Edit**, and an editor can read every answer the server knows.
- **Publishing:** saving in Studio doesn't reach players. Use **File > Publish to Roblox** after changes.
- **Helping a player:** join their server, type `secrets` at a terminal, and use the clue column in each level below to nudge them before giving an answer away.
- **Flags must be earned:** HQ only accepts a flag the player has actually uncovered in the level (it has to have appeared on their screen; for the mansion, they have to stand by the vault hologram). A copied flag gets "Nice try!". For the mansion the vault has to be open.
- **Steps must be earned in order:** a device behind a locked door (Kevin's laptop, Grandma's PC, every Tower floor) ignores anyone who didn't get through that door themselves in the same session, so teleporting or flying to a later step gets nothing.
- **Nobody wins without everything:** the Tower opens only once every other level (all 15) is handed in.
- **Your batsuit:** the place owner spawns in it (R6 and R15 both fit). Anyone can put it on at the suit display in the mansion's cave.

## Levels at a glance

| # | Level | Teaches | XP | Where | Getaway chase |
|---|---|---|---|---|---|
| 1 | Password House | Password reuse, default logins | 150 | North-west side of the ring | Yes |
| 2 | Cipher Cottage | Encodings and ciphers | 200 | North-east side of the ring | No |
| 3 | The Mansion | Exploring, hidden switches, split secrets | 500 | North, up the road from the hub | No |
| 4 | The Web Lab | Page source, robots.txt, cookies | 250 | East side of the ring | Yes |
| 5 | The Detective Den | Reading logs, spotting brute force | 300 | South-west side of the ring | No |
| 6 | The Key Fob | Radio replay attacks | 200 | Race track pits, west of the mansion plaza | Yes |
| 7 | The Server Farm | Ports and services (W2) | 200 | ByteShop (east shops) | Yes |
| 8 | The Bank | SQL injection (W4) | 300 | North-west side of the ring | Yes |
| 9 | The Post Office | Layers of encoding (W5) | 250 | Corner Store (east shops) | Yes |
| 10 | The Archive | File forensics (W6/W9) | 300 | North side of the ring | Yes |
| 11 | Cafe 404 Wi-Fi | Packet sniffing (W6) | 300 | Cafe 404 (east shops) | Yes |
| 12 | The Arcade | Reverse engineering (W7) | 350 | North-east side of the ring | Yes |
| 13 | Pixel Pizza | Client-side checks (W8) | 250 | Pixel Pizza (east shops) | Yes |
| 14 | The Gallery | Hidden data in images (W9) | 300 | East side, south of the Web Lab | Yes |
| 15 | The Guessing Vault | Binary search (W10) | 250 | South-east side of the ring | Yes |
| 16 | The Library | Vigenere cipher (W11) | 350 | South-west side of the ring | Yes |
| Boss | The Tower | Phishing, hash cracking, traps, a bomb | 1000 | West side of the ring (the skyscraper) | No |

All flags total 5450 XP, which is Cyber Legend. The Tower opens once every other level is handed in. Week numbers (W) refer to the 12-week course.

---

## Level 1: Password House

| | |
|---|---|
| Teaches | People reuse one password everywhere; devices ship with default logins |
| Flag | `FLAG{default_passwords_are_dangerous}` |
| Counts as found | when `flag.txt` is shown on their screen |
| Terminals | front door `pw-door`, Kevin's laptop `pw-laptop`, router `router` (reached from the laptop) |

**Clues (all change each server)**
- Mailbox: **K. SMITH**.
- Kennel plaque: the dog's name and the year she was adopted.
- Crumpled note in the recycling bin: Kevin uses "the dog's name + the year we got her" for every password.
- Router sticker, seen through the glass: the default router login.

**Steps**
1. Front door: `login kevin <DogYear>`, for example a plaque reading "Luna / adopted 2015" gives `Luna2015` (the plaque spells the name exactly as the password does).
2. Dodge the sweeping laser tripwires in the hallway.
3. Laptop: `ls`, `cat notes.txt` (he never changed the router password).
4. `scan`, then `connect router`.
5. `login admin <password from the sticker>`.
6. `ls`, `cat flag.txt`. The getaway drone launches.
7. Bonus: `cat config.txt` shows the Wi-Fi password is Kevin's password again.

**Traps**
- Three wrong logins on the door or router: 20 s lockout, red flashing light, thrown outside.
- A laser hit: thrown back outside.

**If they're stuck:** "Who lives here, and what do they love?" Then: "Read every sign in the yard."

---

## Level 2: Cipher Cottage

| | |
|---|---|
| Teaches | Encoding is not encryption; homemade codes are easy to break |
| Flag | `FLAG{never_roll_your_own_crypto}` (they build it themselves) |
| Counts as found | once all four decoded messages have appeared on their screen |
| Terminals | door lock `cipher-door`, Grandma's PC `cipher-pc` |

**Clues (change each server)**
- Chalkboard by the door: a base64 string, in a clear monospace font.
- Family photo: "Grandma + my N favourite grandkids". N is the Caesar shift, 2 to 9.

**Steps**
1. `decode b64 <chalkboard text>` gives "code is NNNN". A typo shows as `?`.
2. `unlock NNNN`.
3. Grandma's PC: `ls`, `cat readme.txt` (four messages, one word each).
4. `cat msg1.txt`, then `decode rot13` on it: **never**.
5. `cat msg2.txt`, then `decode hex` on it: **roll**.
6. `cat msg3.txt`, then `caesar -N` on it (N from the photo): **your**.
7. `cat msg4.txt`, then `decode b64` on it: **own_crypto**.
8. Join with underscores: `FLAG{never_roll_your_own_crypto}`.

**Traps**
- Three wrong door codes: 15 s in the glass LOCKOUT CELL out front.

**If they're stuck:** "That chalkboard text isn't random: it's base64." For message 3: "How many grandkids?"

---

## Level 3: The Mansion

The smart house (`../smart-house`). Get into the cave, beat the laser corridor, open the vault.

| | |
|---|---|
| Teaches | Exploring for hidden switches; a secret split across clues; layered defences |
| Flag | `FLAG{i_am_the_night}`, on a hologram inside the vault |
| Counts as found | when they stand inside the vault, within 7 studs of the hologram |
| Codes | the vault code is random each server; the alarm code is the `AlarmCode` attribute on ServerStorage (fixed, kept out of the repo) |

**The vault code: four yellow VAULT PIN sticky notes**

| Digit | Where | How to get there |
|---|---|---|
| 1 | desk in the hidden security room | pull the odd red book on the bookcase (it swings open for 20 s) |
| 2 | on the safe by the painting in the main room | walk in |
| 3 | hidden attic server room | inspect the painting: a hatch opens and a ladder drops |
| 4 | the cave's console desk | get into the cave |

**Three ways into the cave**
- The ramp beside the house down to the garage door; press **E** on the outside button.
- The grandfather clock in the kitchen: pull the pendulum for the secret elevator.
- The bust in the rumpus room: tilt its head and the fireplace slides away to the bat-pole.

**Steps**
1. Collect the four digits.
2. In the cave, scan your hand at the scanner by the rock wall: the rock door drops for 15 s.
3. Run the laser corridor: four beams sweep up and down, and there's a safe spot past the last one, by the keypad.
4. At the round vault door, enter the four digits.
5. Walk into the vault: the hologram shows the flag.
6. Out again with the "Open vault door" button inside and the exit scanner.

**Traps**
- The lasers are lethal with Defences on (the default).
- Forcing a locked front door, or motion while the house is armed, sets off the alarm. Every room fills with fire (about 3 s to die) until someone disarms at a keypad with the alarm code.
- Three wrong keypad codes: 30 s lockout, and an alarm if the system is armed.
- A correct code makes that player an "owner" for the session: immune to the fire and the lasers.

**Also in the house:** CCTV (Q/E to switch cameras, X to exit), a panic room behind the library bookshelf (spin the globe), the bat-signal on the control panel, a cinema, gym, pool and roof terrace, and the suit display in the cave.

**If they're stuck:** "Every room has a secret." For the vault: "Four notes, four digits, in order."

---

## Level 4: The Web Lab

| | |
|---|---|
| Teaches | Page source and robots.txt give things away; never trust a cookie to say who you are |
| Flag | `FLAG{never_trust_a_cookie}` |
| Counts as found | when the admin panel is shown on their screen |
| Terminals | kiosk on the desk `web-kiosk` (the door slides open as you walk up) |

**Steps**
1. `curl /`: a hidden comment points to robots.txt.
2. `curl /robots.txt`: `Disallow: /admin-panel`.
3. `curl /admin-panel`: 403, "your browser sent the cookie role=guest".
4. `cookie role=admin`.
5. `curl /admin-panel` again: the flag. The getaway drone launches.

**Traps:** none.

**If they're stuck:** "Websites hide notes in their source." Then: "How does the site decide who you are?"

---

## Level 5: The Detective Den

| | |
|---|---|
| Teaches | Reading logs; many failures then a success means brute force |
| Flag | `FLAG{203_0_113_<n>}`: the attacker's IP with underscores (random each server) |
| Counts as found | when the attacker's "Accepted password" line has appeared on their screen |
| Terminals | the hacked server `detective-pc` (the door slides open as you walk up) |

**Clues:** the corkboard: "SERVER-01 hacked 23:33", the attacker's IP with "??", "who was guessing?", "auth.log", "backdoor.sh".

**Steps**
1. `ls`, `cat readme.txt`.
2. `grep Failed auth.log`: one IP starting 203.0.113. failed 12 times as admin.
3. `grep Accepted auth.log`: the same IP got in at 23:33:05, then downloaded a backdoor.
4. The flag is that IP with underscores instead of dots.

**Traps:** none.

**If they're stuck:** "Who was guessing, and did they get in?"

---

## Level 6: The Key Fob

| | |
|---|---|
| Teaches | A fob that always sends the same code can be recorded and replayed; real cars use rolling codes |
| Flag | `FLAG{replay_attack_unlocked}` |
| Counts as found | when the unlock message is shown on their screen |
| Terminals | the 433 MHz sniffer next to the supercar `car-fob` |
| Prize | the supercar (70 top speed), unlocked for good once the flag is handed in |

**Steps**
1. Get to the pits: up the road to the mansion plaza and west, or `ride track` in the taxi.
2. Try the supercar: it's locked and gives a hint.
3. `sniff`: four packets. Every LOCK is the same code, and every UNLOCK is the same code (both random each server).
4. `replay <the UNLOCK code>` (spaces don't matter).
5. The car unlocks and the flag prints. The drone launches, so drive the supercar to HQ.

**Traps**
- Three wrong replays (the lock code counts as wrong): 20 s lockout and a car alarm.

**If they're stuck:** "Do the codes ever change?"

---

## Levels 7 to 16: the course levels

Each one has a terminal kiosk and a LEVEL sign outside its building. Every answer is random per server (`secrets` shows them).

### Level 7: The Server Farm (ByteShop, `farm-console`)
- **Teaches:** finding open ports and talking to services (week 2).
- **Steps:** `nmap` lists ports 22, 80, 8080 and one random high port. `nc 8080` shows a dev note with the backdoor port and its password. `nc <port> <password>` prints the flag.
- **Hint ladder:** "What doors are open on this machine?" then "Read what each port says."

### Level 8: The Bank (`bank-login`)
- **Teaches:** SQL injection (week 4).
- **Steps:** any login shows the SQL query it runs. `login admin'-- x` (or a password of `' OR '1'='1`) turns the password check into a comment and logs in.
- **Hint ladder:** "Look at the query: where does your typing go?" then "How do you end a piece of text early in SQL, and how do you comment out the rest?"

### Level 9: The Post Office (Corner Store, `post-parcel`)
- **Teaches:** recognising encodings (week 5).
- **Steps:** `cat parcel.txt`, then `peel <type>` three times. ROT13 is always the inner layer; the outer two are a random pair of base64, hex and binary. `peel reset` undoes a wrong guess.
- **Hint ladder:** "What characters does it use?" Binary is 0/1, hex is 0-9 and a-f, base64 mixes cases and may end in =.

### Level 10: The Archive (`archive-pc`)
- **Teaches:** a file's name can lie; its bytes don't (weeks 6 and 9).
- **Steps:** `file` on each file finds the one that's really a zip (random name). `unzip` it, `file inner.zip`, `unzip inner.zip`, `cat flag.txt`.
- **Hint ladder:** "Is every file what its name says?"

### Level 11: Cafe 404 Wi-Fi (`cafe-pcap`, then `cafe-router`)
- **Teaches:** sniffing plain-text logins (week 6).
- **Steps:** `pcap` lists 8 packets; one is `HTTP POST /login`. `follow <n>` shows `user=...&pass=...`. `scan`, `connect cafe-router`, log in with those, `cat flag.txt`.
- **Hint ladder:** "Which packet isn't encrypted and looks like a login?"

### Level 12: The Arcade (`arcade-cabinet`)
- **Teaches:** reading a program to find its secret (week 7).
- **Steps:** `strings arcade.bin` points to check.lua. `cat check.lua` shows three pieces a, b and c, and that the key is `c .. a .. b`. `unlock` that.
- **Hint ladder:** "What order does it join the pieces in?"

### Level 13: Pixel Pizza (`pizza-site`)
- **Teaches:** never check passwords in the browser (week 8).
- **Steps:** `curl /` shows `<script src="/staff.js">`. `curl /staff.js` shows a base64 SECRET. `decode b64` it, then `unlock` the code.
- **Hint ladder:** "What else does the page load?" then "atob means decode base64."

### Level 14: The Gallery (`gallery-pc`)
- **Teaches:** metadata and hidden data in images (week 9).
- **Steps:** `exif` each photo; one has "Comment: the passphrase is my name" and an artist. `steghide <that photo> <artist>` prints the flag (passphrase not case-sensitive).
- **Hint ladder:** "Photos carry hidden details. Check them all."

### Level 15: The Guessing Vault (`guess-vault`)
- **Teaches:** binary search (week 10).
- **Steps:** `guess` a number from 1 to 1000; 10 tries with HIGHER/LOWER. Always guess the middle of what's left. Running out picks a new number.
- **Hint ladder:** "Each guess should cut what's left in half."

### Level 16: The Library (`library-pc`)
- **Teaches:** the Vigenere cipher needs its key (week 11).
- **Clue:** the FEATURED BOOK poster outside the library shows the key (random each server).
- **Steps:** `cat note.txt`, then `vigenere <book> <note text>`.
- **Hint ladder:** "The readme says where the key is." then "Look outside."

---

## Final boss: The Tower

The 230-stud skyscraper. Badge reader at the gate (`tower-gate`): type `access` once every other level is handed in. Each floor's terminal only answers someone who beat the floor below in the same session. Each floor's terminal sends them up in the lift, and dying puts them back on the highest floor they reached.

| | |
|---|---|
| Flag | `FLAG{you_beat_the_tower}` |
| Counts as found | when the root console shows it |
| Master password | one piece per floor: **Never Trust The Client** (fixed; the roof can only be reached by beating floors 1 to 4) |

**Floor 1: Lobby mail (phishing)**
- `ls`, `cat` the three emails. Only email2 really comes from `admin@thetower.local`. Email1 is a fake helpdesk, and email3 is from `thetovver.local`, a lookalike.
- `unlock <code from email2>` (random each server).
- Trap: the codes in the fake emails, or three wrong codes, release poison gas.

**Floor 2: Hash hall (dictionary attack)**
- `cat shadow.txt` shows the admin's password hash. `hash` each word from `cat wordlist.txt` until one matches (the word is random each server).
- `login admin <that word>`.
- Trap: three wrong logins send a laser sweep across the floor.

**Floor 3: Lava**
- Hop the stepping stones; some blink out.
- `cat rules.txt`: the code is the number of stones: `unlock 5`.
- Trap: falling in, or three wrong codes.

**Floor 4: The bomb**
- `cat bomb.txt` starts a 60 s timer.
- Look at the last character of the serial (random each server). A letter means blue (rule 1); an even number means yellow (rule 2); an odd number means rule 3, the beacon's colour: green.
- `cut <colour>`. A wrong wire or running out of time is an explosion.

**Roof**
- Jump the spinning blade.
- `login root NeverTrustTheClient`.
- Win: confetti, the beacon turns gold, and everyone sees "CONQUERED THE TOWER".
- Trap: three wrong logins bring lightning; touching the blade kills. Invisible walls stop anyone falling off the roof.

---

## Around town

### Drivable cars

| Car | Where it parks | Top speed (speedo) |
|---|---|---|
| Audi | hub car park, bay 45 | 45 (90 km/h) |
| Mini | hub car park, bay 120 | 45 (90 km/h) |
| Supercar | pits podium (Level 6 prize) | 70 (140 km/h) |
| Rocket car | its own lot east of the pits, under the ROCKET CAR sign | 120 (240 km/h); about a 17 s lap |

Walk up and press **E** (Drive), steer with WASD, jump to get out (you land beside the door). A car left alone drives itself home after a minute. The rocket car's three engines roar with flames while it's driven.

### The CyberCab

- **Ride:** at its stand by the roundabout, press **E** (Ride), then `stops` and `ride <stop>`.
- **Stops:** `hq`, `password`, `cottage`, `mansion`, `weblab`, `detective`, `tower`, `track`.
- **Behaviour:** it reverses out of garden paths, and with nobody in it drives back to its stand after 20 s.
- **Hack:** `cat service.cfg` shows a technician login (the PIN is random each server). `login tech <PIN>`, then `turbo on`.

### Cyber Circuit time trials

- **Getting there:** the track loops round the whole town. Get there from the mansion plaza, heading west.
- **A lap:** cross the chequered line, pass all seven checkpoints in order, and cross it again.
- **Best laps:** they go on the board in the pits and are saved.
- **Rejected laps:** anything under 12 s is thrown out as a cheat.

### Getaways

- **Trigger:** when a flag the player hasn't handed in shows on a terminal (Levels 1, 4 and 6), a security drone swoops in 8 s later.
- **Bonus:** reach Cyber HQ within 90 s without being caught for +50 XP, once per level.
- **On foot:** the drone is faster than walking, so it's a car chase.

## The terminal

- **Rules:** a terminal only answers someone standing next to it; commands are rate limited; three wrong logins or codes lock that device for 20 s and set off its trap.
- **Mouse:** the wheel scrolls the output, and you can select output and copy it (Ctrl+C).
- **Keyboard:** PageUp/PageDown scroll; Up/Down bring back earlier commands.

| Command | What it does | Where |
|---|---|---|
| `help`, `missions`, `hint`, `whoami`, `clear`, `exit` | the basics | everywhere |
| `ls`, `cat <file>` | list and read files | devices with files |
| `scan`, `connect <device>`, `disconnect` | find and jump to other devices | Kevin's laptop |
| `login <user> <password>`, `unlock <code>` | log in, open a lock | doors, routers, the Tower |
| `access` | badge reader | the Tower gate |
| `decode b64/rot13/hex/bin <text>`, `caesar <shift> <text>`, `hash <text>`, `vigenere <key> <text>` | codebreaking tools | everywhere |
| `nmap`, `nc <port> [password]` | find and talk to services | the Server Farm |
| `peel b64/hex/rot13/bin`, `peel reset` | unwrap a parcel | the Post Office |
| `file`, `strings`, `unzip <file>` | file forensics | the Archive, the Arcade |
| `pcap`, `follow <n>` | read captured traffic | Cafe 404 |
| `exif <image>`, `steghide <image> <passphrase>` | image metadata, hidden messages | the Gallery |
| `guess <number>` | the higher/lower vault | the Guessing Vault |
| `curl <path>`, `cookie <name>=<value>` | browse a website | the Web Lab |
| `grep <word> <file>` | search a file | devices with files |
| `sniff`, `replay <code>` | radio | the Key Fob sniffer |
| `stops`, `ride <stop>`, `turbo on/off` | the taxi | the CyberCab |
| `cut <colour>` | defuse | the Tower bomb |
| `submit FLAG{...}` | hand in a flag | Cyber HQ only |
| `secrets` | this server's answers | owner only |

## Progress and saving

- **Ranks:** Script Kiddie 0, Apprentice 300, Hacker 1200, Elite 2800, Cyber Legend 5450 (every flag).
- **What's saved:** XP, handed-in flags, found flags, getaway bonuses and car keys go in the DataStore `CyberCity_v1` (key `u<userId>`). Best laps go in the OrderedDataStore `CyberCity_laps_v1`.
- **When:** on every hand-in, bonus and key, when leaving, and at shutdown. Failed saves retry, and a 60 s autosave tries again.
- **Safety:** if a player's save can't be loaded, that visit is never saved, so a glitch can't wipe them to zero. They get a message to rejoin.
- **Studio:** with Game Settings > Security > Enable Studio Access to API Services on, Studio playtests read and write the **real** saves.
- **Resetting a player** (server console, or Studio with API access on):

```lua
game:GetService("DataStoreService"):GetDataStore("CyberCity_v1"):RemoveAsync("u" .. USER_ID)
game:GetService("DataStoreService"):GetOrderedDataStore("CyberCity_laps_v1"):RemoveAsync("u" .. USER_ID)
```

## Map and coordinates

The town is a ring centred on **(0, 0, 200)**. Angles are `atan2(z - 200, x)` in degrees: 0 is east, 90 is south (towards HQ), -90 is north (towards the mansion).

| Place | Where |
|---|---|
| Spawn | hub island, (0, 1, 203.5) |
| Cyber HQ | x -22..22, z 304..340 (angle 90) |
| Password House | angle -135, x -113..-65, z 88..134 |
| Cipher Cottage | angle -45, x 63..112, z 89..138 |
| The Web Lab | Modern.House3, angle 0 |
| The Detective Den | Modern.House7, angle 157.5 |
| The Tower | angle 180, x -138.5..-115.5, z 185.5..214.5; roof y 196, spire top 230 |
| The Mansion | workspace.SmartHouse, x -87..90, z -85..31; plaza z 15..30 |
| Race pits | x -232..-160, z -30..17 |
| Rocket car lot | Track.RocketLot, x -152..-116, z -40..17 |
| CyberCab stand | hub bay at angle -75, about (7, 173) |
| Shops / Park | x 164..202, z 136..264 / x -213..-175, z 152..248 |

**Rings:** roundabout r 9.4..20, parking bays r 20..34 (24 bays every 15 degrees), hub path r 34..38, garden lots r 38..150, outer hedge r 150, loop path r 155. **Cyber Circuit:** a rounded rectangle, centreline x -255..255, z -125..455, corner radius 80, 26 wide; start/finish on the west straight at z -10.

## How it is built

**Scripts** (ServerScriptService.CyberCity unless noted):

| Script | Job |
|---|---|
| `Levels` | missions, devices, files, and this server's random secrets (`L.secrets`, `L.secretsText`) |
| `Terminal` | the command interpreter, sessions, lockouts, terminal prompts, the `secrets` command |
| `Progress` | XP, ranks, flags, found flags (`notice`, `earn`), bonuses, keys, DataStore |
| `World` | level doors, traps, Password House lasers, writing the random secrets onto the clues, the vault hologram check |
| `Tower` | lifts, checkpoints, gas, laser sweep, lava, bomb timer, blinking stones, roof blade, victory |
| `Cipher` | base64, ROT13, hex, Caesar, hash |
| `Boards` | the HQ mission board, leaderboard and rank ladder |
| `AutoDoors` | sliding doors on `AutoDoor`-tagged parts |
| `Cars` | drivable car prompts, locks, ownership, return home, exhaust flames |
| `Race` | lap timing and the best laps board |
| `Chase` | the getaway drone |
| `Taxi` | the self-driving cab |
| `Batsuit` | the owner's batsuit and the cave suit display |
| StarterPlayerScripts `CyberCityClient` | HUD, missions panel (M), terminal window, toasts |
| StarterPlayerScripts `CarDriver` | driving, speedo, lap timer |

**Remotes** (ReplicatedStorage.CyberCityRemotes, place only): `Terminal`, `OpenTerminal`, `Progress`, `Toast`, `Race`.

**Tags and attributes:** `Terminal` (`Host`, optional `PromptText`), `AutoDoor` (`SlideX`), `DriveCar` (`TopSpeed`, `Accel`, `Locked`, `KeyFlag`), `Taxi`, `GasVent`, `BlinkStone`. Exhaust flames: ParticleEmitters with `DriveRate`/`IdleRate`, plus Fire and PointLight, in parts named `Exhaust`.

**Grouping:** every building and group in `workspace.CyberCity` and `workspace.SmartHouse` is a Model, so each can be selected and moved as one piece.

**Place-only content:** the buildings, track, cars, trees and the Imports in ServerStorage live only in the place.

### Adding a level

1. Build it as a Model in `workspace.CyberCity` with a `FrontDoor` (attribute `SlideX`), or tag its door `AutoDoor`.
2. Tag each screen `Terminal` and set its `Host`.
3. Add the host(s) and the mission to `Levels`. Put any answers in the `S` table so they're random, and give the mission a `proof` if its flag is never printed.
4. Write the new clue text from `World` if it shows an answer.
5. Add any new trap to `World.trap`.
6. Raise Cyber Legend in `Progress.RANKS` to the new total.
7. Update this guide and the player page.

## Maintenance and gotchas

- **Sync:** paste a changed file into the matching script (or use Rojo). Keep the repo and the place identical.
- **Edits need Edit mode:** stop any playtest first. If Studio won't leave Play mode, press Stop yourself, or restart Studio.
- **Moving welded cars:** disable the WeldConstraints before moving one part, or the whole car moves.
- **ScaleTo** is absolute, not relative.
- **Resizing a rotated part** swaps X and Z; set an unrotated CFrame first.
- **Trees:** oak trunks use precise collision so they don't block paths. Five oaks by the taxi routes were turned or nudged.
- **Taxi:** if it gets stuck, check for new props within about 3 studs of a taxi route. Cars may only park in hub bays 30, 45, 60, 120 and 135; the others are taxi lanes.
- **Imported models:** strip every script (and any GUI or input objects) from Creator Store models.
