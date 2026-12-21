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

## The terminal window

- Scroll with the mouse wheel, the scrollbar, a touch drag, PageUp/PageDown, or Ctrl+Home and
  Ctrl+End. New output only scrolls the window if you are already at the bottom.
- Copy: click and drag over a line to select text, or click a line and press Ctrl+A, then Ctrl+C.
  COPY ALL shows the whole session in one box with everything selected: press Ctrl+C, then DONE.
- Paste into the command line with Ctrl+V. Up/Down recall earlier commands, Tab completes a
  command name, Esc closes the terminal.
- Output lines cannot be edited: any change snaps back.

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
- Studio uses `CyberCity2_test`, `CyberCity2_cheatlog_test` and `CyberCity2_xp_test`, never the
  live stores. Studio API access is on (File > Experience Settings > Security).
- All-time scores: ordered store `CyberCity2_xp_v1` (live), key = the UserId, value = XP. The
  owner's entry is kept one above the highest other entry. Register it in Creator Hub >
  Leaderboard to get the player list's Friends and Global tabs.

## Daily mission

`daily` at any terminal shows one decoding puzzle per player per day (UTC): Caesar shift, Base64,
hex, binary or reversed text, with a tip. The answer is an invented word plus two digits.
`daily <answer>` pays 100 XP plus 25 per day of streak (top reward from day 7); a missed day resets
the streak. The puzzle is the same on every server all day. Saved fields: `daily` (day number),
`streak`.

## Cyber HQ

- Where: the spawn plaza, south of the South Ring Road. Door faces the spawn.
- Terminal: `hq.desk` on the desk facing the door. Commands: `submit <flag>`, `missions`
  (next job, where it is, its course week and briefing), `rank`, and the files `readme.txt` and
  `ranks.txt`.
- TOP HACKERS board on the right-hand wall: this server and all time, the owner always first.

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

## Level 2: Sticky Note Office

| | |
|---|---|
| District and building | Downtown, 2 Login Lane |
| Course week | 1, First Flags |
| Objective | Work out a weak password from things its owner left on show |
| Terminal | `2.pc` |
| Clues (per server) | Nameplate on the desk (first name and surname), photo frame on the desk (pet name and year), IT POLICY on the left wall (username format), the PC banner (password hint) |

Solution method:

1. Username: first letter of the first name plus the surname, lower case (the IT policy).
2. Password: the pet's name plus the year from the photo, lower case, no spaces (the PC's hint).
3. `login <username> <password>`, then `ls` and `cat flag.txt`.

Hints: look around for a username and a password; the policy and the PC hint say how they are made;
the exact recipe.

Trap: 3 wrong passwords lock the PC for 30 seconds, with a message that says why. A wrong
username says the user does not exist and points at the policy. The lockout survives leaving and
rejoining the server.

Anti-cheat: `flag.txt` only exists after this player logged in this session; the flag is per player.

## Level 3: Default Login Depot

| | |
|---|---|
| District and building | Downtown, 3 Login Lane |
| Course week | 4, Break the Login |
| Objective | Log in to a device still on its factory default password |
| Terminal | `3.router` |
| Clues (per server) | Label on the front of the router on the desk (model XR-nnn), quick-start manual on the left wall (factory login for six models) |

Solution method: read the model on the router label, find that row in the manual, then
`login admin <password from that row>`, `ls`, `cat config.txt`.

Trap: 3 failed logins lock the console for 30 seconds.

Anti-cheat: `config.txt` (which holds the flag) only appears after this player's login.

## Level 4: Lockout Gym

| | |
|---|---|
| District and building | Downtown, 4 Login Lane |
| Course week | 4, Break the Login |
| Objective | See why lockouts stop brute force, then narrow the guesses with a clue |
| Terminal | `4.locker` |
| Clues (per server) | `pins.txt` in the terminal (30 possible PINs), the whiteboard on the right wall (house rule: four different digits that add up to a number between 14 and 24) |

Solution method: `cat pins.txt`; exactly one PIN has four different digits adding up to the
whiteboard's number; `unlock <pin>`, then `cat locker/trophy.txt`.

Trap: 5 wrong PINs jam the locker for 60 seconds, and every further jam doubles (120, 240 ...
up to 15 minutes). `bruteforce pins.txt` tries the list in order and runs straight into the jam,
which is the lesson. Brute forcing all 30 would take about half an hour.

Anti-cheat: the locker folder only exists after this player's unlock.

## Level 5: Reset Desk

| | |
|---|---|
| District and building | Downtown, 5 Login Lane (south side, east end) |
| Course week | 4, Break the Login |
| Objective | Take over an account through its security questions, answered from public posts |
| Terminal | `5.desk` |
| Clues (per server) | The FriendFeed screen on the left wall: the handle (`@firstnamesurname`) and posts naming a primary school, a favourite band and a home town |

Solution method: `reset <handle>`; `answer <school>`; `answer <band>`; `answer <city>` (case
does not matter); `newpass <any 8+ characters>`; `cat account/flag.txt`.

Trap: a wrong answer cancels the reset and blocks it for 20 seconds; the questions start again.

Anti-cheat: `answer` before `reset` is refused and logged; `newpass` needs all three answers from
this session.

## Boss 1: Uplink Tower

| | |
|---|---|
| District and building | Downtown, the boss tower on Login Lane (south side, next to Root Boulevard) |
| Course week | 4, Break the Login |
| Needs | Levels 1 to 5 handed in |
| Terminals | `B1.lobby` (lobby kiosk near the door), `B1.admin` (admin desk at the back) |
| Clues (per server) | Staff directory and README in the lobby kiosk; founding poster on the left wall ("since YEAR"); sticky note on the admin desk ("team motto"); the admin's phone on the desk shows a 6-digit code that changes every 30 seconds |

Solution method:

1. Lobby kiosk: `cat staff/directory.txt` (the sysadmin's name) and `cat staff/README.txt`
   (username = first initial plus surname, lower case).
2. Admin terminal: `login <username> <motto><year>` (the hint on screen says motto then year).
3. Read the phone and `verify <code>` within 30 seconds (the previous code also works).
4. `cat uplink/flag.txt`.

Hints: start at the lobby; motto on the sticky note, year on the poster; read the phone and verify.

Traps: 3 failed logins or 3 wrong codes lock the admin terminal for 30 seconds.

Anti-cheat: admin login is refused (and logged) unless this player read the directory this session;
`verify` needs the password step; expired codes are refused; the terminal will not open until Level 5
is handed in.

## Old Town (Levels 6-10, Boss 2)

Every Old Town terminal has the decoding tools it teaches. They work like this:
`caesar <shift> <text>` shifts letters back, `caesar all <text>` tries all 25 shifts,
`rot13 <text>`, and `base64`, `hex`, `bin`, `a1z26`, `morse` each take `-d <text>` to decode
or `-e <text>` to encode. Every level's answer command refuses (and logs a skipped step) until
the player has read the level's clue file this session; 3 wrong answers lock the station for
30 seconds.

### Level 6: Caesar's Bakery (6 Scroll Street, week 5)

Objective: break a Caesar cipher with an unknown shift. Terminal `6.oven`.
Clues (per server): `order.txt` holds `SECRET INGREDIENT IS <SPICE>` shifted by 1 to 25; the
chalkboard says to try every shift.
Method: `cat order.txt`, `caesar all <scrambled line>`, find the English line, `bake <spice>`,
`cat oven/cake.txt`. Trap: 3 wrong ingredients burn the cake (30 s).

### Level 7: Number Bookshop (7 Scroll Street, week 5)

Objective: read binary, hex and A=1 numbers. Terminal `7.till`.
Clues (per server): three shelf labels on the right wall, A in binary, B in hex, C in A=1
numbers, each a three-letter word; `catalogue.txt` says join them A, B, C in lower case.
Method: `cat catalogue.txt`, `bin -d <A>`, `hex -d <B>`, `a1z26 -d <C>`,
`checkout <abc>`, `cat till/receipt.txt`.

### Level 8: Base64 Post Office (8 Scroll Street, week 5)

Objective: recognise and decode base64. Terminal `8.counter`.
Clues (per server): `inbox/parcel.txt` is `PO BOX <n> | collection code <word>` in base64; the
poster on the left wall shows how base64 looks.
Method: `cat inbox/parcel.txt`, `base64 -d <text>`, `collect <n> <word>`,
`cat parcel/contents.txt`.

### Level 9: Nesting Doll Toyshop (9 Scroll Street, week 5)

Objective: peel layered encodings by recognising each layer. Terminal `9.doll`.
Clues (per server): `doll.txt` is `the password is <word>`, ROT13'd, then hex, then base64.
Method: `cat doll.txt`, `base64 -d` (gives hex), `hex -d` (gives scrambled words), `rot13`,
`open <word>`, `cat doll/core.txt`.

### Level 10: Telegraph Office (10 Scroll Street, week 5)

Objective: decode Morse from a tape and a blinking lamp. Terminal `10.key`.
Clues (per server): the ticker tape on the desk shows the word in Morse; the lamp on the desk
blinks it (dot 0.3 s, dash 0.9 s); a Morse chart is on the left wall.
Method: read the tape, `cat log.txt`, `morse -d <code>`, `send <word>`, `cat desk/telegram.txt`.

### Boss 2: Clock Tower (Old Town boss tower, week 5)

Objective: chain hex, base64 and a Caesar shift whose key is a clue in the world.
Terminal `B2.belfry`. Needs Levels 6-10.
Clues (per server): the TOWER TIME display on the left wall (the hour is the shift);
`note.txt` says the keeper shifts by the hour; `bell.txt` is
`RING THE BELL WITH CODE <WORD>` Caesar-shifted by the hour, then base64, then hex.
Method: `cat note.txt`, `cat bell.txt`, `hex -d`, `base64 -d`, `caesar <hour> <text>`,
`ring <word>`, `cat belfry/flag.txt`. Trap: 3 wrong codes (30 s).

## Web Quarter (Levels 11-15, Boss 3)

Each terminal browses a small simulated website. Tools: `view <path>` (what a browser shows),
`curl <path>` (the raw source), `curl -i <path>` (with response headers), `cookies` and
`setcookie <name> <value>` (the player's own cookie jar). Paths with spaces need double quotes.
The answer command refuses (and logs) until the player has visited the page that holds the
clue this session; 3 wrong answers lock for 30 seconds (6 for the SQL Saloon).

| # | Challenge | Week | Terminal | How the answer is made | Method |
|---|---|---|---|---|---|
| 11 | View Source Cafe | 3 | `11.pos` | wifi password = word in an HTML comment + word in a CSS comment + 2-digit number in a JS comment | `curl /`, `curl /style.css`, `curl /menu.js`, `wifi <a><b><nn>` |
| 12 | Robots Records | 3 | `12.booth` | `/robots.txt` disallows `/backstage-<hex>/`, which shows the band pass code | `curl /robots.txt`, `curl /backstage-xxxx/`, `pass <code>` |
| 13 | Cookie Jar | 3 | `13.counter` | `/` sets `admin=false`; `/admin` shows the recipe code when the cookie says true | `curl /`, `setcookie admin true`, `curl /admin`, `recipe <code>` |
| 14 | Client-Side Club | 8 | `14.door` | `/login.js` checks `second + first + number` in the browser | `curl /login.js`, `door <second><first><number>` |
| 15 | SQL Saloon | 4 | `15.bar` | the login runs `SELECT * FROM users WHERE name='u' AND pass='p'` on a real (tiny) SQL evaluator | `cat notice.txt`, `login "admin' --" x` (or `login admin "x' OR name='admin"`) |
| B3 | Web Spire | 8 | `B3.console` | robots.txt lists `/old-sessions/`, which leaks an admin session token that never expires; `curl -i /` names the cookie `spire_session`; the admin search is injectable | `setcookie spire_session <token>`, `curl /admin`, `curl "/admin/search?q=x' OR '1'='1' --"`, `claim <code>` |

The prize file each time is in a new folder that appears after the answer (`ls`), for example
`cat wifi/welcome.txt`. Note for Boss 3: `x' OR '1'='1` alone does not show the hidden row,
because the query continues with `AND public='1'` and AND binds tighter than OR; the `--`
comment removes that check. That is how real SQL behaves.

## Harbour (Levels 16-20, Boss 4)

Network tools: `nmap <ip>` or `nmap <a.b.c.0/24>` (open ports and services), `nc <ip> <port>
[message]` (talk to a service), `dig <name> [A|TXT|CNAME]` (DNS), `tcpdump <capture>` (packet
list with stream numbers), `follow <capture> <stream>` (a whole conversation), `aircrack
<handshake> <wordlist or one guess>` (offline Wi-Fi key test, no lockout). Answer commands refuse
(and log) until the clue step is done this session; 3 wrong answers lock for 30 seconds.

| # | Challenge | Week | Terminal | How the answer is made | Method |
|---|---|---|---|---|---|
| 16 | Port Authority | 2 | `16.dock` | customs runs on 10.0.16.5 at a random port 2000-9999 shown on the right-wall sign | `nc 10.0.16.5 <port>`, `clear <code>` |
| 17 | Scan Shack | 2 | `17.shack` | a vault service on a random port 10000-60000 next to ssh and http | `nmap 10.0.17.9`, `nc 10.0.17.9 <odd port>`, `unlock <code>` |
| 18 | Packet Pier | 6 | `18.pier` | stream 2 of `pier.pcap` is a telnet login with the harbourmaster's password | `tcpdump captures/pier.pcap`, `follow captures/pier.pcap 2`, `login harbourmaster <pw>` |
| 19 | Wi-Fi Ferry | 6 | `19.ferry` | key = ship name + build year (right-wall sign), lower case; the common wordlist fails on purpose | `aircrack captures/ferry.cap <name><year>`, `join <key>` |
| 20 | DNS Dockyard | 2 | `20.yard` | dockyard.cc TXT points to cranes.dockyard.cc, a CNAME to sched-<hex>.dockyard.cc, whose TXT holds crane-key | `dig dockyard.cc TXT`, `dig cranes.dockyard.cc`, `dig <target> TXT`, `crane <key>` |
| B4 | Lighthouse | 2 | `B4.lamp` | lampd on 10.0.4.7 (random port) wants `PASS <pw>`; the keeper's earlier session in `keeper.pcap` shows it | `nmap 10.0.4.0/24`, `follow captures/keeper.pcap 2`, `nc 10.0.4.7 <port> PASS <pw>`, `beam <code>` |

## Forensics Lab (Levels 21-25, Boss 5)

Evidence tools: `grep <text> <file>`, `count <text> <file>`, `file <path>` (real type from the
magic bytes), `xxd <path>` (first bytes), `unzip <path>`, `exif <photo>`, `strings <file>`,
`steghide extract <image> <passphrase>`, `fls <disk image>` (all files, * = deleted) and
`icat <disk image> <inode>`. Answer commands refuse (and log) until the key evidence step is done
this session; 3 wrong answers lock for 30 seconds.

| # | Challenge | Week | Terminal | How the answer is made | Method |
|---|---|---|---|---|---|
| 21 | Log Office | 6 | `21.desk` | `logs/auth.log`: one of six random addresses fails 34 times as root, then is Accepted as root | `grep Accepted logs/auth.log`, `count <ip> logs/auth.log`, `report <ip>` |
| 22 | File Type Lab | 9 | `22.bench` | `evidence/holiday.jpg` is really a zip (magic PK) holding note.txt with the case code | `file evidence/*` one by one, `unzip evidence/holiday.jpg`, `case <code>` |
| 23 | Metadata Gallery | 6 | `23.plinth` | `gallery/sunset.jpg` EXIF Comment holds the code in hex | `exif gallery/sunset.jpg`, `hex -d <hex>`, `buy <code>` |
| 24 | Stego Studio | 9 | `24.easel` | `studio/canvas.jpg` hides a steghide payload; strings says the passphrase is the painting's title (right-wall sign, lower case) | `strings studio/canvas.jpg`, `steghide extract studio/canvas.jpg <title>`, `sign <code>` |
| 25 | Disk Lab | 9 | `25.rig` | `disks/suspect.img` has a deleted secret.txt (inode 13) with the code | `fls disks/suspect.img`, `icat disks/suspect.img 13`, `recover <code>` |
| B5 | Lens Tower | 9 | `B5.lab` | access.log names an uploaded drop-<hex>.dat; it is a PNG; its EXIF Comment gives a steghide passphrase; the payload is the lens code | `grep upload logs/access.log`, `file`, `exif`, `steghide extract`, `focus <code>` |

## Factory (Levels 26-30, Boss 6)

Reverse-engineering tools: `strings <file>`, `run <program> [args]`, `patch <program> <line>
<new code>` (changes the player's own copy), `chars <text>` (character codes), `fromcodes <n ...>`
and `calc <expression>` (safe arithmetic). Answer commands refuse (and log) until the key step is
done this session; 3 wrong answers lock for 30 seconds.

| # | Challenge | Week | Terminal | How the answer is made | Method |
|---|---|---|---|---|---|
| 26 | Strings Mill | 7 | `26.wheel` | `bin/mill.bin` contains `MILL_KEY=<word><3 digits>` among its strings | `strings bin/mill.bin`, `start <key>` |
| 27 | Code Reading Room | 7 | `27.door` | `check.py`: password = parts[2] + parts[0] + (n * 2) | `cat check.py`, `calc <n> * 2`, `unlock <password>` |
| 28 | Patch Works | 7 | `28.bench` | `gate.py` compares a hash nobody can reverse; patching line 3 to an always-true condition prints the code | `patch gate.py 3 if True:`, `run gate.py x`, `open <code>` |
| 29 | Transformation Plant | 10 | `29.line` | each character of a word was raised by its position (0, 1, 2 ...); the stored codes are in scramble.py | subtract positions, `fromcodes <n ...>`, `unlock <word>` |
| 30 | Keygen Foundry | 12 | `30.furnace` | key = FOUNDRY- + the player's own name reversed in capitals + - + (sum of the name's character codes % 997); different for every player | `cat licence.txt`, `chars <name>`, `calc <sum> % 997`, `activate <key>` |
| B6 | Smokestack | 7 | `B6.control` | strings names a hidden `opt/maint/vent.py`; its line 3 check can never pass; patched, it prints the code scrambled like level 29 | `strings`, `patch opt/maint/vent.py 3 if True:`, `run`, unscramble, `vent <code>` |

The owner's `secrets` cannot list the Level 30 key, because it is made from each player's name at
the moment they type it; the formula above gives it.

## Crypto Heights (Levels 31-35, Boss 7)

Cryptography tools: `hash <text>` (FNV-1a, fast and unsalted on purpose), `hashcrack <hash>
<wordlist>`, `freq <text>` (letter counts), `subst <CIPHER>=<plain> <text>` (fills in known
letters), `vigenere -d|-e <key> <text>`, `xor <hex> <key text>` (repeating key, shows text and
hex), `factor <n>`, `modinv <a> <m>`, `powmod <base> <exp> <mod>`, plus `calc` at the rooftop.
Answer commands refuse (and log) until the reading step is done this session; 3 wrong answers lock
for 30 seconds.

| # | Challenge | Week | Terminal | How the answer is made | Method |
|---|---|---|---|---|---|
| 31 | Hash House | 5 | `31.server` | admin's password is one of the 40 words in `wordlists/top40.txt`, stored as its unsalted hash in `leak/users.db` | `cat leak/users.db`, `hashcrack <hash> wordlists/top40.txt`, `login admin <password>` |
| 32 | Substitution Salon | 11 | `32.chair` | the memo is a per-server random letter swap of "GREETINGS AGENT THE SECRET WORD IS <word>"; every letter of the word appears in that opening | line the memo up with the opening from the poster, `subst <MEMOLETTERS>=<plain> <memo>`, `style <word>` |
| 33 | Vigenere Villa | 11 | `33.study` | the letter is Vigenere with the founder's name as key; the name is on the portrait on the wall (per server) | read the portrait, `vigenere -d <name> <letter>`, `enter <code>` |
| 34 | XOR Exchange | 11 | `34.ticker` | the message "TRADE CODE <word> CONFIRMED" is XORed with a short repeating key | `xor <hex> TRADE`, read the key from the first five characters, `xor <hex> <key>`, `settle <code>` |
| 35 | RSA Rooftop | 11 | `35.roof` | n = p x q with two 3-digit primes, e = 17, the door code m is 4 digits and c = m^17 mod n | `factor n`, `calc (p - 1) * (q - 1)`, `modinv 17 <phi>`, `powmod c d n`, `unlock <m>` |
| B7 | Cipher Spire | 11 | `B7.spire` | two messages share one 8-letter XOR key; message 1 is printed on the status board on the wall | `xor <intercept1> <board text>` gives the key, `xor <intercept2> <key>`, `crown <code>` |

Trap: at Level 34 the XOR with TRADE repeats TRADE over the whole message, so only the first five
characters of the output mean anything.

## Vault District (Levels 36-40, Boss 8)

Multi-stage chains. New tools: `convert <value>` (reads 98, 0x62, 0o142, 0b1100010 or 'b' and
shows every base and the character), `scramble <text>` (runs a door's shuffle on any text),
`forge <signature> <text>` (tries text #1, #2, ... until a 3-digit signature matches), `sing`,
`guess`. Answer commands refuse (and log) until the reading step is done this session; 3 wrong
answers lock for 30 seconds. Passwords at 36, 37 and B8 are different for every player.

| # | Challenge | Week | Terminal | How the answer is made | Method |
|---|---|---|---|---|---|
| 36 | Four Base Vault | 10 | `36.door` | 16 random letters, stored in `VaultDoor.java` as 4 decimal, 4 hex, 4 octal and 4 character bytes | `convert` each value (or `fromcodes` the decimal row), join, `open <password>` |
| 37 | Shuffle Safe | 10 | `37.safe` | 16 random letters, shuffled by the rule in `SafeDoor.java` (first 4 kept, next 4 reversed, last 8 rotated by 3) | `scramble abcdefghijklmnop` maps the shuffle; put each stored letter back; `open <password>` |
| 38 | Chant Hall | 10 | `38.stage` | the chant is split at `;` and each piece is checked for commands; `RETURN 0` jumps to the secret verse | `cat singer.py`, `sing hey;RETURN 0`, `encore <code>` |
| 39 | Binary Search Bank | 10 | `39.teller` | a number from 1 to 1,000,000, 20 guesses per round; guesses used survive a rejoin | guess the middle of the range each time, then `withdraw` |
| 40 | Mansion Heist | 12 | `40.gate`, `40.study`, `40.vault` | gate code in base64 in the intercom log; butler's password is an unsalted hash; the vault combination is XORed with that password | `base64 -d`, `gate`; `hashcrack`, `login butler`; `xor <hex> <password>`, `open <combination>` |
| B8 | Strongroom | 12 | `B8.door` | 12 random letters, shuffled by (i * 5 + 5) % 12, stored as mixed-base bytes; transfers pass if the first 3 hex digits of the hash match an approved order | decode the bytes, `scramble abcdefghijkl` to unshuffle, `unlock`; `forge <sig> PAY 1000000 TO <your name>`, `transfer <that text>` |

Trap: at Level 40 the vault file stays locked (without a cheat-log entry) until the study login,
so a player who goes straight to the vault is told where to go instead of being flagged.

## Apex Tower (Final, needs all 8 bosses)

Three terminals in the Apex lobby, each opened by the one before. The token is different for
every player; the inspection factor and the shutdown phrase are per server.

| Terminal | Skill | How the answer is made | Method |
|---|---|---|---|
| `F.lobby` | Forensics, Old Town | a 120-line access log hides one `ELEVATOR-override` line with the token in base64 | `grep elevator access.log`, `base64 -d <token>`, `override <token>` |
| `F.lift` | Factory | `lift.py`: code = sum of the token's character codes x factor % 9973; the factor is on the plaque on the lobby's right wall | `chars <token>`, `calc` the sum, `calc <sum> * <factor> % 9973`, `ride <code>` |
| `F.core` | Crypto Heights | the shutdown phrase is Vigenere-encrypted with the token | `cat core.msg`, `vigenere -d <token> <message>`, `shutdown <phrase>` |

Handing in the final flag at HQ ends with "You beat Cyber City".
