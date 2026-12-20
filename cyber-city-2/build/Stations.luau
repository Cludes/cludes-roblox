-- Stage: terminals and in-world clues inside the buildings that have challenges built.
-- A terminal is a desk with a screen part tagged CC2Terminal; its Station attribute names the
-- shell station ("hq.desk", "1.desk", ...). Text here is static; per-server values are written
-- by the level's setup() at run time, and per-player values only ever appear in terminals.
return function(Kit, L)
	local S = Kit.stage("Stations")
	local C = Kit.C
	local CollectionService = game:GetService("CollectionService")

	-- Desk with a terminal. cf: floor point where the desk stands, LookVector toward the player.
	local function station(parent, cf: CFrame, sid: string, title: string, accent: Color3)
		local m = Kit.model(parent, "Station " .. sid)
		Kit.box(m, "Desk", Vector3.new(8, 0.4, 3.4), cf * CFrame.new(0, 3, 0), Color3.fromRGB(40, 42, 54), Enum.Material.SmoothPlastic)
		-- A neon edge along the desk's player side, so a terminal is easy to spot in a dark room.
		Kit.ghost(Kit.box(m, "DeskEdge", Vector3.new(8, 0.12, 0.1), cf * CFrame.new(0, 3.06, -1.75), accent, Enum.Material.Neon))
		for _, sx in { -1, 1 } do
			Kit.box(m, "DeskLeg", Vector3.new(0.4, 2.8, 3), cf * CFrame.new(sx * 3.7, 1.4, 0), C.dark, Enum.Material.Metal)
		end
		Kit.box(m, "Stand", Vector3.new(0.5, 1.2, 0.5), cf * CFrame.new(0, 3.8, 0.6), C.dark, Enum.Material.Metal)
		Kit.box(m, "Bezel", Vector3.new(4.6, 3, 0.3), cf * CFrame.new(0, 5.6, 0.55), C.dark, Enum.Material.SmoothPlastic)
		local screen = Kit.box(m, "Screen", Vector3.new(4.2, 2.6, 0.1), cf * CFrame.new(0, 5.6, 0.36), Color3.fromRGB(6, 16, 20), Enum.Material.Neon)
		screen:SetAttribute("Station", sid)
		screen:SetAttribute("Title", title)
		CollectionService:AddTag(screen, "CC2Terminal")
		Kit.label2(screen, Enum.NormalId.Front, "TERMINAL", title .. "\npress E to use", accent, 0.4, { pps = 60, maxDistance = 60, smallColor = Color3.fromRGB(170, 255, 200) })
		Kit.ghost(Kit.box(m, "Keyboard", Vector3.new(3, 0.15, 1), cf * CFrame.new(0, 3.28, -0.7), C.dark, Enum.Material.SmoothPlastic))
		return m, screen
	end

	-- A wall notice with a heading and body text. cf: centre, LookVector out of the wall.
	local function notice(parent, cf: CFrame, w, h, head, body, accent)
		local p = Kit.box(parent, "Notice", Vector3.new(w, h, 0.2), cf, Color3.fromRGB(16, 20, 34), Enum.Material.SmoothPlastic)
		Kit.ghost(Kit.box(parent, "NoticeTrim", Vector3.new(w + 0.1, 0.24, 0.25), cf * CFrame.new(0, h / 2 - 0.08, 0), accent, Enum.Material.Neon))
		local g = Kit.label2(p, Enum.NormalId.Front, head, body, accent, 0.24, { pps = 50, maxDistance = 80 })
		g:FindFirstChild("Small").TextXAlignment = Enum.TextXAlignment.Left
		return p
	end

	-- A clue plaque: text on its front face. No collision, but raycasts still see it (sight checks).
	local function clue(parent, name: string, cf: CFrame, w: number, h: number, bg: Color3, fg: Color3, text: string?)
		local p = Kit.box(parent, name, Vector3.new(w, h, 0.12), cf, bg, Enum.Material.SmoothPlastic, { CanCollide = false, CanTouch = false, CastShadow = false })
		Kit.label(p, Enum.NormalId.Front, text or "...", { color = fg, font = Enum.Font.GothamBold, pps = 80, maxDistance = 60, pad = 0.05 })
		return p
	end
	local LEFT, RIGHT = CFrame.Angles(0, -math.pi / 2, 0), CFrame.Angles(0, math.pi / 2, 0) -- face +X / -X
	local function buildingCf(n: number): CFrame
		local p, f = L.levelPos(n)
		return CFrame.lookAt(p, p + f)
	end

	-- Cyber HQ: the hand-in desk facing the door, and a mission wall.
	local hqCf = CFrame.lookAt(L.Spawn.hq, L.Spawn.hq + Vector3.new(0, 0, -1))
	local hq = Kit.model(S, "Cyber HQ")
	station(hq, hqCf * CFrame.new(0, 0.3, 6), "hq.desk", "Cyber HQ mission desk", Color3.fromRGB(0, 230, 255))
	notice(hq, hqCf * CFrame.new(0, 9, 18.8), 24, 7, "MISSION DESK",
		"Hand in flags here: press E on the terminal, then type  submit CC2{...}\nType missions to see your next job and where it is.\nPress M for the city map. Ride the metro from any plaza.", Color3.fromRGB(0, 230, 255))

	-- Level 1: Welcome Desk.
	local p1, f1 = L.levelPos(1)
	local cf1 = CFrame.lookAt(p1, p1 + f1)
	local l1 = Kit.model(S, "L01 Welcome Desk")
	station(l1, cf1 * CFrame.new(0, 0.3, 8), "1.desk", "Welcome Desk visitor terminal", Color3.fromRGB(0, 190, 255))
	notice(l1, cf1 * CFrame.new(0, 9, 24.8), 18, 6, "NEW AGENTS START HERE",
		"1. Walk up to the terminal and press E.\n2. Type help and press Enter.\n3. Look around the files and find your visitor badge.", Color3.fromRGB(0, 190, 255))
	-- Level 2: Sticky Note Office. Nameplate and pet photo on the desk, IT policy on the left wall.
	local cf2 = buildingCf(2)
	local l2 = Kit.model(S, "L02 Sticky Note Office")
	local d2 = cf2 * CFrame.new(0, 0.3, 8)
	station(l2, d2, "2.pc", "Office PC (locked)", Color3.fromRGB(0, 190, 255))
	clue(l2, "Clue_Nameplate", d2 * CFrame.new(-3, 3.65, -1.3), 2.6, 0.9, Color3.fromRGB(40, 32, 20), Color3.fromRGB(255, 220, 140))
	clue(l2, "Clue_Photo", d2 * CFrame.new(2.9, 4, -0.6), 1.7, 1.5, Color3.fromRGB(230, 225, 210), Color3.fromRGB(30, 30, 40))
	notice(l2, cf2 * CFrame.new(-24.8, 8, 0) * LEFT, 12, 5, "IT POLICY", "Usernames are your first initial plus your surname, all lower case.\nExample: Jo Smith logs in as jsmith.", Color3.fromRGB(0, 190, 255))

	-- Level 3: Default Login Depot. Router with its model label on the desk, manual on the left wall.
	local cf3 = buildingCf(3)
	local l3 = Kit.model(S, "L03 Default Login Depot")
	local d3 = cf3 * CFrame.new(0, 0.3, 8)
	station(l3, d3, "3.router", "NETLINK router console", Color3.fromRGB(0, 190, 255))
	Kit.box(l3, "Router", Vector3.new(2.4, 0.8, 1.6), d3 * CFrame.new(2.7, 3.6, 0), C.dark, Enum.Material.SmoothPlastic, { CanCollide = false })
	clue(l3, "Clue_RouterLabel", d3 * CFrame.new(2.7, 3.6, -0.83), 2.2, 0.7, Color3.fromRGB(210, 210, 210), Color3.fromRGB(20, 20, 20))
	clue(l3, "Clue_Manual", cf3 * CFrame.new(-24.8, 7.5, 2) * LEFT, 10, 8, Color3.fromRGB(245, 240, 225), Color3.fromRGB(20, 20, 30))

	-- Level 4: Lockout Gym. Locker keypad, whiteboard with the PIN rule, a row of lockers.
	local cf4 = buildingCf(4)
	local l4 = Kit.model(S, "L04 Lockout Gym")
	station(l4, cf4 * CFrame.new(0, 0.3, 8), "4.locker", "Locker 07 keypad", Color3.fromRGB(0, 190, 255))
	clue(l4, "Clue_Whiteboard", cf4 * CFrame.new(24.8, 8, 0) * RIGHT, 12, 6, Color3.fromRGB(245, 245, 245), Color3.fromRGB(20, 40, 120))
	for i = 0, 9 do
		local x = -20 + i * 2.6 + (i >= 5 and 14 or 0)
		Kit.box(l4, "Locker", Vector3.new(2.5, 7, 2), cf4 * CFrame.new(x, 0.3 + 3.5, 23.4), i == 7 and Color3.fromRGB(255, 120, 40) or Color3.fromRGB(70, 90, 120), Enum.Material.Metal)
	end

	-- Level 5: Reset Desk. The FriendFeed screen on the left wall.
	local cf5 = buildingCf(5)
	local l5 = Kit.model(S, "L05 Reset Desk")
	station(l5, cf5 * CFrame.new(0, 0.3, 8), "5.desk", "Account recovery terminal", Color3.fromRGB(0, 190, 255))
	clue(l5, "Clue_Feed", cf5 * CFrame.new(-24.8, 8.5, 0) * LEFT, 16, 8, Color3.fromRGB(14, 18, 40), Color3.fromRGB(120, 200, 255))

	-- Boss 1: Uplink Tower. Lobby kiosk near the door, admin desk at the back with a sticky note
	-- and the two-factor phone, the founding poster on the left wall.
	local pb, fb = L.slot(L.Districts[1], 6)
	local cfb = CFrame.lookAt(pb, pb + fb)
	local b1 = Kit.model(S, "B1 Uplink Tower")
	station(b1, cfb * CFrame.new(-12, 0.3, -8), "B1.lobby", "Uplink lobby kiosk", Color3.fromRGB(0, 190, 255))
	local da = cfb * CFrame.new(10, 0.3, 12)
	station(b1, da, "B1.admin", "Uplink admin terminal", Color3.fromRGB(255, 80, 80))
	clue(b1, "Clue_Sticky", da * CFrame.new(-3, 3.75, -1.2), 1.3, 1.1, Color3.fromRGB(255, 235, 90), Color3.fromRGB(30, 30, 30))
	clue(b1, "Clue_Phone", da * CFrame.new(3, 3.95, -0.7), 1.5, 1.5, Color3.fromRGB(8, 10, 14), Color3.fromRGB(120, 255, 160))
	clue(b1, "Clue_Poster", cfb * CFrame.new(-24.8, 8, 4) * LEFT, 10, 6, Color3.fromRGB(10, 30, 50), Color3.fromRGB(0, 200, 255))
	-- Old Town ------------------------------------------------------------------------------
	local AMBER = Color3.fromRGB(255, 165, 50)
	local CREAM, INK = Color3.fromRGB(245, 236, 215), Color3.fromRGB(40, 28, 20)

	-- Level 6: Caesar's Bakery. Order terminal and the chalkboard tip.
	local cf6 = buildingCf(6)
	local l6 = Kit.model(S, "L06 Caesar's Bakery")
	station(l6, cf6 * CFrame.new(0, 0.3, 8), "6.oven", "Bakery order terminal", AMBER)
	notice(l6, cf6 * CFrame.new(-24.8, 8, 0) * LEFT, 12, 6, "CAESAR'S BAKERY", "Every secret order is written in Caesar code.\nLost the shift? There are only 25. Try them all:\ncaesar all <text>", AMBER)

	-- Level 7: Number Bookshop. Three shelf labels on the right wall.
	local cf7 = buildingCf(7)
	local l7 = Kit.model(S, "L07 Number Bookshop")
	station(l7, cf7 * CFrame.new(0, 0.3, 8), "7.till", "Bookshop till", AMBER)
	for i, key in { "A", "B", "C" } do
		local z = -12 + (i - 1) * 12
		Kit.box(l7, "Shelf", Vector3.new(1.2, 10, 10), cf7 * CFrame.new(24.2, 0.3 + 5, z), Color3.fromRGB(90, 60, 40), Enum.Material.Wood)
		clue(l7, "Clue_Book" .. key, cf7 * CFrame.new(23.5, 7, z) * RIGHT, 9, 3.2, CREAM, INK)
	end

	-- Level 8: Base64 Post Office. How to spot base64.
	local cf8 = buildingCf(8)
	local l8 = Kit.model(S, "L08 Base64 Post Office")
	station(l8, cf8 * CFrame.new(0, 0.3, 8), "8.counter", "Post office counter", AMBER)
	notice(l8, cf8 * CFrame.new(-24.8, 8, 0) * LEFT, 12, 6, "HOW TO SPOT BASE64", "Only letters A-Z a-z, digits, + and /\nOften ends in = or ==\nDecode it with:  base64 -d <text>", AMBER)

	-- Level 9: Nesting Doll Toyshop. A display of dolls and the shop's sign.
	local cf9 = buildingCf(9)
	local l9 = Kit.model(S, "L09 Nesting Doll Toyshop")
	station(l9, cf9 * CFrame.new(0, 0.3, 8), "9.doll", "Prize doll console", AMBER)
	notice(l9, cf9 * CFrame.new(-24.8, 8, 0) * LEFT, 12, 6, "MATRYOSHKA TOYS", "Every doll hides a smaller doll.\nPeel one layer at a time and look at what you get:\n= at the end? base64.  0-9 and a-f? hex.  Nonsense words? rot13.", AMBER)
	for i = 1, 5 do
		local sz = 3.4 - i * 0.5
		Kit.ball(l9, "Doll", sz, (cf9 * CFrame.new(-8 + i * 2.4, 0.3 + sz / 2 + 3.2, 8)).Position, Color3.fromHSV(i / 6, 0.7, 0.9), Enum.Material.SmoothPlastic).CanCollide = false
	end

	-- Level 10: Telegraph Office. Ticker tape and signal lamp on the desk, Morse chart on the wall.
	local cf10 = buildingCf(10)
	local l10 = Kit.model(S, "L10 Telegraph Office")
	local d10 = cf10 * CFrame.new(0, 0.3, 8)
	station(l10, d10, "10.key", "Telegraph operator key", AMBER)
	clue(l10, "Clue_Tape", d10 * CFrame.new(-2.6, 3.9, -1.2), 2.8, 1.4, CREAM, INK)
	local lamp = Kit.ball(l10, "SignalLamp", 1.2, (d10 * CFrame.new(3.2, 4, -0.4)).Position, Color3.fromRGB(60, 50, 30), Enum.Material.SmoothPlastic)
	lamp.CanCollide = false
	notice(l10, cf10 * CFrame.new(-24.8, 8, 0) * LEFT, 14, 8, "MORSE CODE", "A .-     B -...   C -.-.   D -..    E .\nF ..-.   G --.    H ....   I ..     J .---\nK -.-    L .-..   M --     N -.     O ---\nP .--.   Q --.-   R .-.    S ...    T -\nU ..-    V ...-   W .--    X -..-   Y -.--   Z --..", AMBER)

	-- Boss 2: Clock Tower. The clock display and the keeper's console.
	local pb2, fb2 = L.slot(L.Districts[2], 6)
	local cfb2 = CFrame.lookAt(pb2, pb2 + fb2)
	local b2 = Kit.model(S, "B2 Clock Tower")
	station(b2, cfb2 * CFrame.new(0, 0.3, 8), "B2.belfry", "Belfry console", Color3.fromRGB(255, 80, 80))
	clue(b2, "Clue_ClockDisplay", cfb2 * CFrame.new(-24.8, 9, 0) * LEFT, 10, 5, Color3.fromRGB(20, 14, 8), Color3.fromRGB(255, 190, 80))
	-- From the Web Quarter on most levels are a desk and a teaching poster: table-driven.
	-- Each row: level (number, or "B<n>" for a boss), station key, terminal title, poster head, poster body.
	local function simple(district: number, rows)
		local d = L.Districts[district]
		for _, r in rows do
			local id = r[1]
			local cf, name
			if type(id) == "number" then
				cf = buildingCf(id)
				name = string.format("L%02d %s", id, L.Levels[id].title)
			else
				local p, f = L.slot(d, 6)
				cf = CFrame.lookAt(p, p + f)
				name = id .. " " .. d.boss
			end
			local m = Kit.model(S, name)
			station(m, cf * CFrame.new(0, 0.3, 8), tostring(id) .. "." .. r[2], r[3], type(id) == "number" and d.color or Color3.fromRGB(255, 80, 80))
			notice(m, cf * CFrame.new(-24.8, 8, 0) * LEFT, 12, 6, r[4], r[5], d.color)
			if r[6] then
				-- Optional per-server clue on the right wall, written by the level's setup().
				clue(m, r[6], cf * CFrame.new(24.8, 8, 0) * RIGHT, 12, 5, Color3.fromRGB(10, 24, 34), d.color:Lerp(Color3.new(1, 1, 1), 0.4))
			end
		end
	end

	simple(3, {
		{ 11, "pos", "Cafe customer kiosk", "VIEW SOURCE CAFE", "The menu you see is not the whole page.\nA browser hides comments; the source does not.\nview / shows the page.  curl / shows the source." },
		{ 12, "booth", "Listening booth", "ROBOTS RECORDS", "Websites tell search engine robots where not to look.\nThose rules live in a public file: /robots.txt\nPolite robots obey. You are not a robot." },
		{ 13, "counter", "Cookie Jar order screen", "THE COOKIE JAR", "Websites store cookies in YOUR browser.\ncookies shows yours.  setcookie <name> <value> changes one.\nIf a site trusts a cookie, so can you." },
		{ 14, "door", "Club door panel", "CLIENT-SIDE CLUB", "Our door password is checked in your browser.\nScripts the page loads are sent to you in full.\ncurl /login.js and read the check." },
		{ 15, "bar", "Members' bar login", "SQL SALOON", "Our login asks the database:\nSELECT * FROM users WHERE name='you' AND pass='yours'\nWhatever you type goes inside those quotes..." },
		{ "B3", "console", "Spire lobby console", "WEB SPIRE", "Old sessions never die here.\ncurl -i shows the headers a server sends back.\nrobots.txt, headers, cookies, queries: chain them." },
	})
	simple(4, {
		{ 16, "dock", "Harbour terminal", "PORT AUTHORITY", "Every service listens on a numbered port.\nnc <ip> <port> knocks on that door.\nThe customs service is listed on the other wall.", "Clue_Sign" },
		{ 17, "shack", "Radio bench", "SCAN SHACK", "Don't know the port? Ask every port.\nnmap <ip> lists what is open.\nOdd services on odd ports deserve a closer look." },
		{ 18, "pier", "Capture station", "PACKET PIER", "Telnet sends everything as plain text.\ntcpdump <file> lists packets.\nfollow <file> <stream> replays a conversation." },
		{ 19, "ferry", "Deck terminal", "WI-FI FERRY", "A captured handshake can be guessed offline.\nNo lockout, no alarms, all the time in the world.\naircrack <capture> <wordlist or guess>", "Clue_Sign" },
		{ 20, "yard", "Crane office", "DNS DOCKYARD", "DNS turns names into addresses, and holds notes too.\ndig <name> TXT reads the notes.\nA CNAME is an alias: follow it." },
		{ "B4", "lamp", "Keeper's office", "LIGHTHOUSE", "Scan the network. Find the lamp.\nThe keeper logs in the same way every night.\nnmap, tcpdump, follow, nc: chain them." },
	})
	simple(5, {
		{ 21, "desk", "Incident desk", "LOG OFFICE", "Logs remember every login attempt.\ngrep <text> <file> finds lines. count <text> <file> counts them.\nMany failures, then a success: that is a break-in." },
		{ 22, "bench", "Evidence bench", "FILE TYPE LAB", "A file's name can lie. Its first bytes cannot.\nfile <path> reads the magic bytes. xxd shows them.\nZip files start with PK." },
		{ 23, "plinth", "Plinth screen", "METADATA GALLERY", "Every photo remembers where, when and how it was taken.\nexif <photo> shows its metadata.\nRemove it before you post!" },
		{ 24, "easel", "Easel screen", "STEGO STUDIO", "Some pictures hide more than paint.\nstrings <file> shows readable text inside a file.\nsteghide extract <image> <passphrase>", "Clue_Sign" },
		{ 25, "rig", "Imaging rig", "DISK LAB", "Deleting a file removes its name, not its data.\nfls <image> lists every file, * marks the deleted.\nicat <image> <inode> reads one back." },
		{ "B5", "lab", "Investigation lab", "LENS TOWER", "Follow the trail: log, file, metadata, payload.\nEvery tool in the district works here.\nThe intruder left more than footprints." },
	})
	simple(6, {
		{ 26, "wheel", "Wheel controller", "STRINGS MILL", "Compiled programs look like noise.\nBut every message they print is still inside.\nstrings <file> pulls out the readable text." },
		{ 27, "door", "Vault door", "CODE READING ROOM", "The check is the map to the password.\nRead it slowly, line by line.\nLists count from 0." },
		{ 28, "bench", "Gate bench", "PATCH WORKS", "Can't pass the check? Change the check.\npatch <program> <line> <new code>\nThen run it again." },
		{ 29, "line", "Production line", "TRANSFORMATION PLANT", "Every transformation has a reverse.\nchars shows codes, fromcodes turns them back.\nWork backwards, one step at a time." },
		{ 30, "furnace", "Furnace control", "KEYGEN FOUNDRY", "Our licence keys are made from your name.\nThe recipe is in keygen.py.\nchars and calc do the maths." },
		{ "B6", "control", "Furnace control", "SMOKESTACK", "Find the hidden program. Bend its check.\nUnscramble what it gives you.\nThe whole Factory, in one chimney." },
	})
	simple(7, {
		{ 31, "server", "Leaked server", "HASH HOUSE", "A hash can't be reversed, but a guess can be hashed.\nhash <word> shows one. hashcrack <hash> <wordlist> tries many.\nFast, unsalted hashes fall in seconds." },
		{ 32, "chair", "Appointment book", "SUBSTITUTION SALON", "Every salon memo begins:\nGREETINGS AGENT THE SECRET WORD IS\nfreq counts letters. subst fills in the ones you know." },
		{ 33, "study", "Study desk", "VIGENERE VILLA", "A keyword shifts every letter by a different amount.\nvigenere -d <key> <text>\nThe family always uses the founder's name.", "Clue_Sign" },
		{ 34, "ticker", "Trading desk", "XOR EXCHANGE", "Every trade message starts with: TRADE\nXOR the known start with the ciphertext\nand the key falls out." },
		{ 35, "roof", "Door panel", "RSA ROOFTOP", "n = p x q. Small primes, small problem.\nfactor, calc, modinv, powmod.\nphi = (p - 1) x (q - 1)." },
		{ "B7", "spire", "Signals room", "CIPHER SPIRE", "Two messages, one key.\nOne message is public.\nThat is one too many.", "Clue_Sign" },
	})
	simple(8, {
		{ 36, "door", "Vault door", "FOUR BASE VAULT", "Our password is checked byte by byte.\nFour programmers wrote it in four number bases.\nconvert <value> reads any of them." },
		{ 37, "safe", "Safe keypad", "SHUFFLE SAFE", "The safe shuffles your password and compares.\nNo idea where letters go? Feed it abcdefghijklmnop\nwith scramble and watch." },
		{ 38, "stage", "Stage mic", "CHANT HALL", "The singer sings whatever the crowd chants.\nEvery line is checked for commands first.\nThe band never plays the secret verse. Never." },
		{ 39, "teller", "Vault teller", "BINARY SEARCH BANK", "One number. One million possibilities.\nTwenty guesses. HIGHER or LOWER.\nGuess the middle, every time." },
		{ "B8", "door", "Strongroom door", "STRONGROOM", "The door: shuffled, then written in four bases.\nThe desk: transfers need a signature.\nOur signatures are short. Very short." },
	})
	-- Level 40: Mansion Heist. Three terminals in a row: gate by the door, study on the right,
	-- vault at the back, with a wall plan of the heist on the left.
	local cf40 = buildingCf(40)
	local l40 = Kit.model(S, "L40 Mansion Heist")
	local GOLD = L.Districts[8].color
	station(l40, cf40 * CFrame.new(-12, 0.3, -8), "40.gate", "Mansion gate intercom", GOLD)
	station(l40, cf40 * CFrame.new(12, 0.3, 2), "40.study", "Butler's desk computer", GOLD)
	station(l40, cf40 * CFrame.new(0, 0.3, 16), "40.vault", "Mansion vault lock", Color3.fromRGB(255, 80, 80))
	Kit.box(l40, "VaultDoor", Vector3.new(10, 12, 0.4), cf40 * CFrame.new(0, 0.3 + 6, 24.5), Color3.fromRGB(120, 110, 90), Enum.Material.DiamondPlate)
	notice(l40, cf40 * CFrame.new(-24.8, 8, 4) * LEFT, 14, 6, "THE MANSION", "1. Gate: the intercom remembers everything.\n2. Study: the butler's password is on his computer.\n3. Vault: the butler locks everything with that password.", GOLD)
	-- Final: Apex Tower lobby. Visitor kiosk and lift panel either side of the door, the Core
	-- console at the back, the lift inspection plaque on the right wall, APEX's notice on the left.
	local cfA = CFrame.lookAt(L.Apex, L.Apex + Vector3.new(0, 0, 1))
	local fA = Kit.model(S, "F Apex Lobby")
	local CORE = L.Core.color
	station(fA, cfA * CFrame.new(-14, 0.3, -10), "F.lobby", "Apex visitor kiosk", CORE)
	station(fA, cfA * CFrame.new(14, 0.3, -10), "F.lift", "Express lift panel", CORE)
	station(fA, cfA * CFrame.new(0, 0.3, 16), "F.core", "APEX shutdown console", Color3.fromRGB(255, 255, 255))
	Kit.box(fA, "LiftDoors", Vector3.new(8, 11, 0.4), cfA * CFrame.new(14, 0.3 + 5.5, 26.5), Color3.fromRGB(150, 155, 170), Enum.Material.Metal)
	clue(fA, "Clue_Plaque", cfA * CFrame.new(26.9, 8, 0) * RIGHT, 10, 5, Color3.fromRGB(30, 30, 36), Color3.fromRGB(230, 230, 240))
	notice(fA, cfA * CFrame.new(-26.9, 8, 0) * LEFT, 14, 6, "APEX TOWER", "I run this city. Every light, every lift, every lock.\nYou will need everything you learned to reach me.\nStart at the visitor kiosk.  - APEX", CORE)
	return "stations ok"
end
