# Cyber City 2 backlog

Rounds: plan, build, verify, document, commit, save, review. Review findings land here.

## Done

- Round 1 (20 Dec 2026): layout plan ([LAYOUT.md](LAYOUT.md)); ground, sea and seawall; 3 x 3
  street grid with named streets, junction squares and a sign post at all 48 crossings; Root
  Boulevard with a tree median; 36 gateway arches with map boards; 40 level buildings with walk-in
  ground floors, big numbers (front, rooftop, both sides), door signs with address and course week,
  hidden beacons; 8 boss towers with distinct silhouettes; Apex Tower (462 studs to the beacon);
  skyline fillers; district plazas (metro stop, map board, totem) and parks; spawn plaza with Cyber
  HQ, welcome arch, big map board and Central metro stop; cyberpunk night look (user request).

- Round 2 (20 Dec 2026): core systems. Server shell with a virtual filesystem, built-ins, hints,
  step proof and lockouts; terminals bound to tagged screens (type, length, rate, proximity
  checks); progress store with safe loads; per-server, per-player secrets and flags; cheat log;
  movement guard; owner commands; HQ hand-in with copied-flag and no-proof refusal; metro with
  a stop at every plaza; client HUD, terminal window (history, tab completion), map screen (M via
  the Input Action System), beacons, waypoint beam, district tint, toasts; Level 1 as the
  vertical slice. Solve harness, cheat suite and 49 unit tests, all passing.

- Round 3 (20 Dec 2026): Downtown complete. Levels 2-5 and Boss 1 (Uplink Tower) with in-world
  clues written per server, fair traps (lockouts that survive a rejoin, a doubling jam, a cancelled
  reset), harness solvers and cheat checks. Harness 6 of 6, cheats 38 of 38, unit tests 51 of 51.

- Terminal usability (user request, 20 Dec 2026): scrolling (wheel, scrollbar, touch, PageUp/Down,
  Ctrl+Home/End, no yank while reading back) and copying (select any line, COPY ALL with the whole
  session selected), paste into the command line.

- Round 4 (20 Dec 2026): Old Town complete (Levels 6-10, Boss 2 Clock Tower). Cipher module
  (Caesar, ROT13, base64, hex, binary, A=1, Morse) with terminal tools and unit tests; Puzzle
  builder for the common level shape. Harness 12 of 12, cheats 45 of 45, unit tests 61 of 61.

- Round 5 (21 Dec 2026): Web Quarter complete (Levels 11-15, Boss 3 Web Spire). Web module
  (simulated sites, curl, view, cookies) and Sql module (real WHERE evaluation, so injections work
  as they do on real sites). Harness 18 of 18, cheats 53 of 53, unit tests 67 of 67.

- Round 6 (21 Dec 2026): Harbour complete (Levels 16-20, Boss 4 Lighthouse). NetSim module
  (hosts and ports, nmap, nc, DNS, packet captures, Wi-Fi handshake). Harness 24 of 24, cheats
  60 of 60.

- Round 7 (21 Dec 2026): Forensics Lab complete (Levels 21-25, Boss 5 Lens Tower). Forensic
  module (grep, count, file, xxd, unzip, exif, strings, steghide, fls, icat). Harness 30 of 30,
  cheats 67 of 67.

- Round 8 (21 Dec 2026): Factory complete (Levels 26-30, Boss 6 Smokestack). RevEng module (run,
  patch, chars, fromcodes, safe calc). Harness 36 of 36, cheats 74 of 74, unit tests 71 of 71.

- Round 9 (21 Dec 2026): Crypto Heights complete (Levels 31-35, Boss 7 Cipher Spire). CryptoKit
  module (hash and wordlist crack, frequency and substitution, Vigenere, repeating-key XOR, tiny
  RSA). Harness 42 of 42, cheats 80 of 80, unit tests 78 of 78.

- Round 10 (21 Dec 2026): Vault District complete (Levels 36-40, Boss 8 Strongroom). Vault module
  (number bases, shuffles and inverses, a 3-digit signature, convert/scramble/forge tools). Level
  40 is the first three-terminal chain. Titles 36-38 replaced the round 1 placeholders (Recon
  Row, Sniffer's Alley, Config Cellar). Harness 48 of 48, cheats 88 of 88, unit tests 83 of 83.

- Round 11 (21 Dec 2026): Apex Tower final (three lobby terminals: log search and base64, a
  computed lift code with the factor on a wall plaque, Vigenere with the token). All 49
  challenges built. Harness 49 of 49 end to end, cheats 90 of 90, unit tests 83 of 83.

- Round 12 (21 Dec 2026), polish "alive and real": client-only Life script with ground traffic,
  flying traffic, plaza drones, pedestrians, rain, flickering holo signs and rain/traffic audio
  (Pro Sound Effects loops via AudioPlayer and Wire). One BulkMoveTo per frame.

- Round 13 (21 Dec 2026): interiors. New Interiors stage dresses all 48 level and boss rooms:
  two district props in the front corners (shelves, server racks, crates, arcade, lab bench,
  evidence board, deposit boxes...), neon cove and skirting strips, a district light, a rug and
  a status screen over the door. Terminal desks got a neon edge. Geometry 0 problems.

- Round 14 (21 Dec 2026): hover cars and the Cyber Circuit. Six cars (two rocket cars with a
  Shift/BOOST button) at the spawn plaza and the track infield; LinearVelocity + AlignOrientation
  so they never flip; the driver's client steers. A 2,040-stud neon oval east of the Vault
  District with a start gate, grandstand, floodlights and a best-laps board; laps are timed on
  the server from 10 ordered checkpoints, need a city car, and best laps save with progress.

- Z-fighting pass (user request, 21 Dec 2026): new tools/zfight_check.luau finds visible faces
  that share a plane with an overlapping face pointing the same way. It found 1,581 pairs: road
  markings 0.02 above the road, gate and arch beams ending flush with their pillars, notice trims
  flush with the notice, track segments overlapping on one plane, interior strips crossing at
  corners, books level with the shelf top, a tower ceiling flush with the body above it. All
  fixed with real gaps of 0.04 to 0.06 studs or overhangs; now 0. Run it with geometry_check.

- Round 15 (21 Dec 2026, user: "do it all"): the mission briefing and goal now show the first
  time a job's terminal opens each session, and brief shows them again. Phones and tablets: the
  terminal moves to the top on touch with PREV and TAB buttons, key names leave the labels,
  toasts stay under the terminal, and city life halves. tools/make_patch.py turns uncommitted
  script changes into one checked Studio patch.

- Round 15b (21 Dec 2026): a utility shed with a data cache in every district park (doorway away
  from the street) and a cave in a rock ridge north of the city with the ninth; each cache pays
  +50 XP once with a true security fact. Getaway drones in every boss tower fly a player who beat
  that boss to Cyber HQ (server flown, Guard told first). A cyber suit rack in Cyber HQ, unlocked
  by the first boss, works on R15 and R6. Positional sound (an instrumental bed at the plazas, a
  neon hum at the holograms) and lightning with thunder. Owner progress is a full mentor report.
  Car steering and rocket boost verified with real keys. tools/cheatlog_dump reads the live log.

- Player field guide (21 Dec 2026): docs/player/index.html, built from the repo by
  tools/build_player_page.py (map, controls, commands, how to think, all 49 jobs with what each
  teaches and its course week; no answers). Private artifact "Cyber City field guide".

## Next

- Polish (user, 20 Dec: "make it feel alive and real, cyberpunk style"): positional sounds (neon hum, plaza music), puddle reflections, lightning.

## Later

- Levels 1-40 in district order, 5 to 10 per round; then the bosses; then Apex Tower.
- Client cosmetics: billboard flicker and scrolling, flying traffic lanes over the arterials, rain.
- Done in round 15b: getaway drones, the cave, secret rooms (slot 8 decor lots) and a generic
  cyber suit for R6 and R15 (no Batman look). Level 40 is an original mansion heist (round 10).
- GUIDE.md: one section per challenge once levels exist.

## Review findings

- Round 15b: checking the Guard from the command bar proves nothing (it reads its own copy of
  CheatLog and Guard; Guard.allow there never reaches the server's). tools/cheatlog_dump reads
  the live log through the test hook. Music was chosen only from described tracks: untitled or
  undescribed library songs might carry lyrics unsuited to a young player, so they were skipped.

- Round 15: the arrival toast had crashed the client since round 2 (clearWaypoint forgot the id
  before the toast read it): "attempt to index nil with 'title'". Fixed, and labelOf now accepts
  any id. Found by reading the console during the phone test, so read get_console_output after
  every playtest.

- Z-fighting pass: the first detector run under-counted (pairs keyed by full name, and many parts
  share one), and also flagged faces nobody can see (a pillar foot inside a lawn); it now keys by
  part and skips spots buried in another opaque part.

- Round 14: the first pad layout parked cars nose to tail, so a driven car went straight into
  the parked one in front; pads now stand side by side facing open ground.

- Round 13: local PointLights render nothing in this Studio's captures (a low graphics level
  turns them off, as it would for players on low settings), and raising Lighting.Ambient barely
  helped. Interiors now read through emissive neon outlines instead of relying on lights.

- Round 12: a ParticleEmitter rain with the default texture rendered as sparkles (snow) and
  vanished at rain speed; there is no verified streak texture in the store, so rain is drawn with
  260 thin recycled parts. Negative Squash flattens particles (positive stretches them).

- Round 10: per-server secrets were weakly mixed. Values for key|1, key|2, ... came out a fixed
  step apart, so PINs, codes and letter passwords were runs (50 of 200 test PINs were runs like
  6789 or 1357; chance is about 2). That made Level 4's PINs and every digits() code guessable
  from a pattern. Secrets.word32 now passes the hash through murmur3's finalizer (a unit test
  guards it); CryptoKit.hash is unchanged, because the levels teach that it is a plain FNV-1a.
  Level 39 first kept its guess count per session, so a rejoin gave 20 fresh guesses at the same
  number; the count now lives with the strike counts, which survive a rejoin.

- Round 9: the cheat log keeps the newest 200 entries, so once full a "count went up" check can
  never pass; back-to-back cheat runs failed from Level 17 on. The suite now clears the log first
  and before each puzzle check (the cap itself is right for the live game). The Level 34 hint now
  says only the first five characters of the TRADE XOR count, the trap the harness itself fell in.
  CryptoKit's test must require the original module (a parentless clone cannot reach Secrets).

- Round 3: the harness typed faster than the rate limit and lost a line (the limiter works; the
  harness now types at a human pace). Lockouts could be reset by leaving and rejoining the server
  (now kept per server). Level 4's first design let blind guessing win in 3 minutes (now 30 PINs
  and doubling jams). Downtown interiors are dark and bare at night: each level needs props and
  a warmer interior light. The HUD shows the next mission, but HQ is the only place to read a
  briefing: show the briefing when a level's terminal first opens.

- Round 2: the map screen drew only its background (a ScreenGui made in code uses Global
  z-ordering); fixed with Sibling ordering, which then put roads over the district names, so the
  names are now drawn on top. Re-running the Neon stage darkened unlit windows twice; it now keeps
  each window's base colour. The load retry waited after its last attempt (8 s wasted on join).
- Studio API access is now on (File > Experience Settings > Security). The real save round trip
  passed on 21 Dec 2026 against the test store.
- Round 16: two five-car trains now circle the city on an elevated line (decor; riding is still
  the kiosk fade). Badges: B1 to B5 created free on 22 Dec 2026 (ids in src/server/Badges.luau,
  awarding verified in Studio). B6, B7, B8 and F still to create once the free quota resets
  (5 per day per game, midnight UTC; past that 100 Robux each, so always pass expectedCost 0).
- Door sign "Week 5: Codebreakers" still wraps onto two lines on narrow panels: fine, but a wider
  panel would read better.

- Round 1: sight-line check caught door-sign posts poking through the sign face and rooftop
  numbers hidden by their own roofs (both fixed); gate pillar feet nipped the sidewalks (moved).
- Round 1 visual pass (after a Studio restart): door-sign middle line wraps badly ("Downtown |
  Week / 1: First Flags"), drop the district from it; on low buildings the rooftop sign repeats
  the front sign right above it (make the roof sign the number only); Apex "F" sign is small for
  its panel; Harbour needs waterfront props (piers, cranes, containers, a ferry); the sea reads as
  dark ground at night (lighter water colour or shoreline lights); the atmosphere haze is heavy
  from high up.
