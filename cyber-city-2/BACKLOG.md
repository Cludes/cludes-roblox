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

## Next (round 2: core systems)

- Terminal: server-side command shell, one RemoteEvent for a line of text, typed, length-capped,
  rate-limited and proximity-checked; output streamed back. Better UI than City 1 (history, tab
  completion, scroll).
- Progress: DataStore `CyberCity2_v1`, keys `User_<userId>`, userIds passed for RTBF, never saved over a
  failed load, retries, autosave, BindToClose; Studio uses `CyberCity2_test`.
- Proof and gating: per-session step tracking, flags only count if uncovered by that player in
  the level, bosses need their 5 levels, Apex needs all 8 bosses.
- Secrets: random per server, per player where a level allows; never in scripts, attributes or repo.
- Anti-cheat: movement sanity checks (impossible speed, teleport) that flag to a cheat log; owner
  commands `secrets`, `cheatlog`, `progress <player>` checked against game.CreatorId.
- Map screen (M) drawn with MapDraw, with per-player status colours.
- Beacons shown per player (client) for unlocked, unfinished levels.
- Waypoint: pick a mission, a beam and an arrow guide to the door.
- Metro: prompt on each kiosk, pick a stop, ride with a screen fade; server moves the player
  and whitelists the move in the movement checks.
- District lighting tint on the client when entering a district.
- Solve harness, cheat test suite and unit tests in `tools/`.

## Later

- Levels 1-40 in district order, 5 to 10 per round; then the bosses; then Apex Tower.
- Client cosmetics: billboard flicker and scrolling, flying traffic lanes over the arterials, rain.
- Cars, rocket car, Cyber Circuit race track (east of the Vault District) with saved lap times,
  getaway drones, the cave under a ridge north of the city, secret rooms (slot 8 decor lots),
  batsuit for R6 and R15, the mansion as Level 40 (export it from the old place read-only).
- Player page (artifact): map, controls, folded hint walkthroughs, no answers.
- GUIDE.md: one section per challenge once levels exist.

## Review findings

- Round 1: sight-line check caught door-sign posts poking through the sign face and rooftop
  numbers hidden by their own roofs (both fixed); gate pillar feet nipped the sidewalks (moved).
- Round 1 visual pass (after a Studio restart): door-sign middle line wraps badly ("Downtown |
  Week / 1: First Flags"), drop the district from it; on low buildings the rooftop sign repeats
  the front sign right above it (make the roof sign the number only); Apex "F" sign is small for
  its panel; Harbour needs waterfront props (piers, cranes, containers, a ferry); the sea reads as
  dark ground at night (lighter water colour or shoreline lights); the atmosphere haze is heavy
  from high up.
