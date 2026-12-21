# Cyber City 2 verification

Nothing counts as done until it passes here. One row per challenge once levels exist; the city
checks below run every round.

## City checks

| Check | Tool | Last passed | Result |
|---|---|---|---|
| Repo and place scripts identical | `tools/checksum.luau` + `tools/checksum.py` | 22 Dec 2026 | 119 of 119 match (place version 48) |
| Roads clear for driving (14 studs) | `tools/geometry_check.luau` | 21 Dec 2026 | 132 road parts, 0 blocked |
| Doorways clear inside and out | `tools/geometry_check.luau` | 21 Dec 2026 | 50 doors, 0 blocked |
| No overlaps between models | `tools/geometry_check.luau` | 22 Dec 2026 | 3437 solid parts, 0 overlaps (48 dressed interiors, Cyber Circuit, 8 sheds, cave, elevated metro line) |
| No z-fighting (flickering coplanar faces) | `tools/zfight_check.luau` | 22 Dec 2026 | 11,199 visible parts, 63,734 faces, 0 overlapping coplanar pairs (was 1,581); both car types 0 |
| Sidewalks free of obstacles | `tools/geometry_check.luau` | 21 Dec 2026 | 164 bands, 0 blocked |
| Signs and clues visible | `tools/geometry_check.luau` | 21 Dec 2026 | 204 signs, notices and clues, 0 hidden |
| Unit tests (Rules, Secrets, Net, Progress, Guard, Shell) | `tools/UnitTest` | 22 Dec 2026 | 99 of 99 pass (Cipher, Sql, RevEng, CryptoKit, Vault, Race, Caches, Scores, Daily added; Scores checks the owner is always shown first; Daily checks every puzzle decodes, one pay per day and the streak; Secrets checks digits are not runs; Shell checks the first-open briefing) |
| Cheat suite (90 checks) | `tools/cheats.luau` | 22 Dec 2026 | 90 of 90 pass, including the Downtown checks below, plus: copied flag, skipped step, flag without proof, far terminal, unopened terminal, 8 kinds of bad input, spam, owner commands by others, teleport, metro abuse, unknown requests, double hand-in, legal metro ride not flagged |
| City life (client only) | Studio playtest capture and timing | 21 Dec 2026 | 50 ground cars on both ring roads, 36 flying cars with light trails in 4 lanes, 16 plaza drones with searchlights, 54 pedestrians (some with umbrellas), rain streaks around the camera (off under a roof), drifting and flickering holo signs, rain and traffic audio loops playing (Audio API). About 1,150 local parts, 60 fps in Studio. All parts are local, CanCollide, CanQuery and CanTouch off |
| Hover cars and Cyber Circuit | Studio playtest, real key input | 21 Dec 2026 | W held 2.5 s: car went 245 studs at 109 studs/s, level, hovering 3.4 studs. A lap at car speed timed 18.49 s (2,040 studs at 110), toast showed a new personal best, the board updated, no movement or race flags. Pressing E beside a car (Drive prompt) seats the player. Harness 49 of 49 and cheats 90 of 90 with cars in the world |
| Phones and tablets | Device simulator (Samsung Galaxy A06, 800 x 360, touch) | 21 Dec 2026 | HUD and touch controls fit; MAP button drops the key name; the terminal sits at the top of the screen (keyboard room) with PREV and TAB buttons, showing the mission briefing; toasts draw under an open terminal; city life halves on touch (649 local parts instead of about 1,150). Studio device settings restored afterwards |
| Car steering and rocket boost | Studio playtest, real keys | 21 Dec 2026 | W then D turned the car from north to east, level; Shift boosted to 188 studs a second with both thrusters firing, back to 112 after 2.5 s with a 4 s recharge on the button; live cheat log (tools/cheatlog_dump) empty |
| Data caches, getaway drone, cyber suit | Studio playtest, real keys | 21 Dec 2026 | Holding E in the Downtown shed gave DATA CACHE 1 of 9, +50 XP and the fact; the Uplink Tower drone flew the player out of the door, over the city and set them down at Cyber HQ's door (0, 4, 723), unanchored, carrier removed, no cheat log entry for the flight; the suit rack put 9 neon pieces on an R15 avatar (visor, chest plate, glow strips, shoulder pads) |
| Daily mission | daily typed at hq.desk through the live shell | 22 Dec 2026 | Showed a hex puzzle with its tip; a wrong answer paid nothing; the right one (nebula08) paid +100 XP, streak 1, and the player list XP updated; a second solve the same day is refused; missions drops the daily reminder once done |
| All-time board and owner pinning | Studio playtest, CyberCity2_xp_test | 22 Dec 2026 | Autosave wrote the owner's score; with a fake rival at 5000 in the test store the owner's entry was raised to 5001 and shown first on the HQ board (screenshot); test entries removed afterwards |
| Elevated metro trains | Studio playtest capture | 22 Dec 2026 | Two five-car trains circle the line at 60 studs a second (about 84 s a lap), lit windows, cyan stripe, head and tail lights; deck, rails, pillars and the CYBER METRO sign pass the geometry and z-fight checks |
| Mentor report | owner progress command through the live shell | 21 Dec 2026 | progress lists every player; progress <name> shows XP, rank, each district's 5 jobs and boss, Apex, hints used per job, found-not-handed-in, caches, best lap and cheat log count; missions shows the cache count, also for a finished player |
| Client UI | Studio playtest capture | 20 Dec 2026 | terminal window, map screen with status colours, waypoint beam, district tint, HUD |
| Terminal scrolling and copy | Studio playtest, real mouse and keys | 20 Dec 2026 | wheel scrolls (416 to 116), new output does not move a scrolled-up view, PageUp moves one page, a mouse drag selects a whole line, COPY ALL focuses one box with all 29 lines selected, edits to a line snap back. Not automatable: the OS clipboard itself (simulated Ctrl+C/Ctrl+V do not reach it, even in a normal input box) |
| Save safety against the real DataStore | Studio playtest, CC2TestHook:Invoke("save_roundtrip") | 21 Dec 2026 | PASS with API access on: wrote to CyberCity2_test, reloaded with a second Progress, XP, the cave cache and best lap 21.37 matched, original record restored. With API access off the test reports SKIPPED and loads give a blank unsaved record |
| Screenshots of districts and entrances | Studio capture | 20 Dec 2026 | spawn, city overview, Downtown street, Level 1 door, Old Town gate, Harbour, Web, Factory, Crypto/Vault, Apex, map board close-up |

## Challenges

| # | Challenge | Solve harness | Cheat suite | Unit tests | Last passed |
|---|---|---|---|---|---|
| HQ | Cyber HQ hand-in | used by every run | 12 HQ checks | Shell, Rules | 20 Dec 2026 |
| 1 | Welcome Desk | pass on 4 fresh servers | skipped step, copied flag, no-proof flag, double hand-in | Shell | 20 Dec 2026 |
| 2 | Sticky Note Office | pass | locked before L1, no flag before login, lockout after 3, lockout survives rejoin | Shell | 20 Dec 2026 |
| 3 | Default Login Depot | pass | config hidden before login | Shell | 20 Dec 2026 |
| 4 | Lockout Gym | pass | jam after 5 wrong, second jam doubles | Shell | 20 Dec 2026 |
| 5 | Reset Desk | pass | answer before reset refused and logged, wrong answer cancels | Shell | 20 Dec 2026 |
| B1 | Uplink Tower | pass | locked until L5, login needs directory, verify needs login, expired code refused | Shell | 20 Dec 2026 |
| 6 | Caesar's Bakery | pass | answer before clue refused and logged, 3 wrong lock | Cipher | 20 Dec 2026 |
| 7 | Number Bookshop | pass | answer before clue refused and logged | Cipher | 20 Dec 2026 |
| 8 | Base64 Post Office | pass | answer before clue refused and logged | Cipher | 20 Dec 2026 |
| 9 | Nesting Doll Toyshop | pass | answer before clue refused and logged | Cipher | 20 Dec 2026 |
| 10 | Telegraph Office | pass | answer before clue refused and logged | Cipher | 20 Dec 2026 |
| B2 | Clock Tower | pass | answer before clue refused and logged | Cipher | 20 Dec 2026 |
| 11 | View Source Cafe | pass | answer before visiting refused and logged | Web | 21 Dec 2026 |
| 12 | Robots Records | pass | answer before visiting refused and logged | Web | 21 Dec 2026 |
| 13 | Cookie Jar | pass | admin page refuses the default cookie; answer before visiting refused | Web | 21 Dec 2026 |
| 14 | Client-Side Club | pass | answer before reading the script refused and logged | Web | 21 Dec 2026 |
| 15 | SQL Saloon | pass | answer before the notice refused and logged | Sql (6 cases) | 21 Dec 2026 |
| B3 | Web Spire | pass | guessed session token refused; claim before the admin panel refused | Sql, Web | 21 Dec 2026 |
| 16 | Port Authority | pass | answer before connecting refused and logged | | 21 Dec 2026 |
| 17 | Scan Shack | pass | answer before connecting refused and logged | | 21 Dec 2026 |
| 18 | Packet Pier | pass | login before reading the capture refused and logged | | 21 Dec 2026 |
| 19 | Wi-Fi Ferry | pass | join before cracking refused and logged | | 21 Dec 2026 |
| 20 | DNS Dockyard | pass | answer before the TXT lookup refused and logged | | 21 Dec 2026 |
| B4 | Lighthouse | pass | lampd refuses a wrong password; beam before the code refused | | 21 Dec 2026 |
| 21 | Log Office | pass | answer before searching refused and logged | | 21 Dec 2026 |
| 22 | File Type Lab | pass | answer before unzipping refused and logged | | 21 Dec 2026 |
| 23 | Metadata Gallery | pass | answer before reading the metadata refused and logged | Cipher | 21 Dec 2026 |
| 24 | Stego Studio | pass | wrong passphrase extracts nothing; answer before extracting refused | | 21 Dec 2026 |
| 25 | Disk Lab | pass | answer before recovering refused and logged | | 21 Dec 2026 |
| B5 | Lens Tower | pass | answer before extracting refused and logged | | 21 Dec 2026 |
| 26 | Strings Mill | pass | answer before strings refused and logged | | 21 Dec 2026 |
| 27 | Code Reading Room | pass | answer before reading the code refused and logged | RevEng | 21 Dec 2026 |
| 28 | Patch Works | pass | answer before running the patched gate refused and logged | | 21 Dec 2026 |
| 29 | Transformation Plant | pass | answer before reading the scrambler refused and logged | | 21 Dec 2026 |
| 30 | Keygen Foundry | pass | a key made for another name is refused | RevEng | 21 Dec 2026 |
| B6 | Smokestack | pass | answer before running the vent refused and logged | | 21 Dec 2026 |
| 31 | Hash House | pass | login before cracking refused and logged | CryptoKit | 21 Dec 2026 |
| 32 | Substitution Salon | pass | answer before the memo refused and logged | | 21 Dec 2026 |
| 33 | Vigenere Villa | pass | answer before the letter refused and logged | CryptoKit (Vigenere) | 21 Dec 2026 |
| 34 | XOR Exchange | pass | answer before the ledger refused and logged | CryptoKit (XOR) | 21 Dec 2026 |
| 35 | RSA Rooftop | pass | answer before the message refused and logged | CryptoKit (factor, modinv, powmod) | 21 Dec 2026 |
| B7 | Cipher Spire | pass | answer before the second intercept refused and logged | CryptoKit | 21 Dec 2026 |
| 36 | Four Base Vault | pass | answer before reading the door refused and logged | Vault (bases) | 21 Dec 2026 |
| 37 | Shuffle Safe | pass | answer before reading the safe refused and logged | Vault (shuffle, inverse) | 21 Dec 2026 |
| 38 | Chant Hall | pass | encore before the secret verse refused and logged | | 21 Dec 2026 |
| 39 | Binary Search Bank | pass (20 guesses) | withdraw before winning refused and logged; guesses not restored by a rejoin | | 21 Dec 2026 |
| 40 | Mansion Heist | pass | vault answer before the combination refused; study login before the gate refused and logged | | 21 Dec 2026 |
| B8 | Strongroom | pass | transfer before the door refused and logged | Vault (signature) | 21 Dec 2026 |
| F | Apex Tower | pass (whole city, 49 of 49, ends at "You beat Cyber City") | shutdown before the Core message refused and logged; lift ride before the override refused and logged | Forensic, Cipher, RevEng, CryptoKit | 21 Dec 2026 |
