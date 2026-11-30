-- Levels: missions, devices, passwords and flags. SERVER ONLY: it lives in ServerScriptService,
-- so players' clients can never read it. Every password and code here is made up for the game.
--
-- The secrets are NOT fixed: every server rolls new ones (below), and World writes them onto the
-- clues around town. Reading this file tells you how each puzzle works, never the answer.
-- The place owner can type 'secrets' at any terminal to see this server's values.
local C = require(script.Parent:WaitForChild("Cipher"))

local rng = Random.new()
local function pick(t) return t[rng:NextInteger(1, #t)] end
local function hex4() return string.format("%04x", rng:NextInteger(0, 65535)) end
local function code4(avoid)
	local c
	repeat c = tostring(rng:NextInteger(1000, 9999)) until not (avoid and table.find(avoid, c))
	return c
end

local WORDLIST = { "sunshine", "princess", "football", "letmein", "monkey", "dragon", "shadow", "master", "qwerty", "iloveyou", "password1", "123456" }
local S = {}
S.dog = pick({ "Fluffy", "Biscuit", "Pepper", "Max", "Bella", "Rocky", "Daisy", "Buddy", "Luna", "Coco", "Muffin", "Ziggy" })
S.year = tostring(rng:NextInteger(2004, 2021))
S.kevin = S.dog .. S.year
S.router = pick({ "admin", "password", "1234", "default", "router" })
S.door = code4()
S.shift = rng:NextInteger(2, 9)
S.ip = "203.0.113." .. rng:NextInteger(10, 250)
S.fobLock = hex4() .. " " .. hex4()
repeat S.fobUnlock = hex4() .. " " .. hex4() until S.fobUnlock ~= S.fobLock
S.taxiPin = code4()
S.lift = code4()
S.fake1 = code4({ S.lift })
S.fake2 = code4({ S.lift, S.fake1 })
S.hashWord = pick(WORDLIST)
-- bomb: rule 1 (serial ends in a letter) = blue, rule 2 (even) = yellow, rule 3 (four wires) = the green beacon
S.serial = "CT-4X" .. pick({ "7", "3", "5", "9", "2", "4", "6", "8", "K", "Q", "Z" })
local last = S.serial:sub(-1)
S.wire = last:match("%a") and "blue" or (tonumber(last) % 2 == 0) and "yellow" or "green"

-- Levels 7-16
local WORDS = { "falcon", "copper", "nebula", "pickle", "rocket", "walrus", "glacier", "pepper", "lantern", "marble", "comet", "biscuit" }
S.ncPort = rng:NextInteger(2000, 9999)
S.ncWord = pick(WORDS) .. rng:NextInteger(10, 99)
-- ROT13 is always the innermost layer (where it looks like scrambled words); the outer two are random
S.layers = { "rot13" }
do
	local pool = { "b64", "hex", "bin" }
	for _ = 1, 2 do table.insert(S.layers, table.remove(pool, rng:NextInteger(1, #pool))) end
end
S.disguise = pick({ "holiday.jpg", "cat.png", "song.mp3", "homework.docx" })
S.cafeUser = pick({ "jess", "marco", "priya", "tom", "aiko", "sam" })
S.cafePass = pick(WORDS) .. rng:NextInteger(100, 999)
S.packet = rng:NextInteger(3, 7)
S.arcade = { hex4():sub(1, 3), hex4():sub(1, 3), hex4():sub(1, 3) }
S.arcadeKey = S.arcade[3] .. S.arcade[1] .. S.arcade[2]
S.pizza = pick({ "pepperoni", "margherita", "hawaiian", "supreme", "veggie" }) .. rng:NextInteger(10, 99)
S.artist = pick({ "Monet", "Kahlo", "Hokusai", "Banksy", "Vermeer", "Okeeffe" })
S.stegFile = pick({ "sunset.jpg", "harbour.jpg", "portrait.png" })
S.book = pick({ "DUNE", "HOBBIT", "MATILDA", "WONDER", "HOLES", "CORALINE" })

local L = {}

L.missions = {
	{ id = "L1", name = "Level 1: Password House", topic = "Breaking logins", xp = 150, where = "North-west side of the ring",
		brief = "Kevin uses one password for everything. Get into his house, then into his router, and bring back the flag.",
		flag = "FLAG{default_passwords_are_dangerous}" },
	{ id = "L2", name = "Level 2: Cipher Cottage", topic = "Codebreaking", xp = 200, where = "North-east side of the ring",
		brief = "Grandma hides everything in codes. Crack the door code, then decode her four messages.",
		flag = "FLAG{never_roll_your_own_crypto}", proof = { "word one is never", "word two is roll", "word three is your", "word four is own_crypto" } },
	{ id = "L4", name = "Level 4: The Web Lab", topic = "Websites and cookies", xp = 250, where = "East side of the ring",
		brief = "A smart home's web dashboard has a hidden admin panel. Read the page source, follow the clues, and get in.",
		flag = "FLAG{never_trust_a_cookie}" },
	{ id = "L5", name = "Level 5: The Detective Den", topic = "Logs and forensics", xp = 300, where = "South-west side of the ring",
		brief = "Someone broke into a server last night. Dig through the login log and name the attacker's IP address.",
		flag = "FLAG{" .. S.ip:gsub("%.", "_") .. "}", proof = { "Accepted password for admin from " .. S.ip } },
	{ id = "L6", name = "Level 6: The Key Fob", topic = "Radio replay attacks", xp = 200, where = "Race track pits: up the road, then west past the mansion",
		brief = "A supercar sits locked in the race track pits. Its key fob talks to it by radio. Listen in, then make the car think you're the owner.",
		flag = "FLAG{replay_attack_unlocked}" },
	{ id = "L7", name = "Level 7: The Server Farm", topic = "Ports and services", xp = 200, where = "ByteShop, in the shops on the east side",
		brief = "The ByteShop has a server in the back. Find out what's running on it and get in through a door someone forgot to close.",
		flag = "FLAG{open_ports_tell_stories}" },
	{ id = "L8", name = "Level 8: The Bank", topic = "SQL injection", xp = 300, where = "North-west side of the ring",
		brief = "CyberBank's login builds its database query from whatever you type. Log in as admin without knowing the password.",
		flag = "FLAG{sql_injection_breaks_logins}" },
	{ id = "L9", name = "Level 9: The Post Office", topic = "Layers of encoding", xp = 250, where = "Corner Store, in the shops on the east side",
		brief = "A parcel wrapped in three layers of encoding. Work out what each layer is and peel it off.",
		flag = "FLAG{peel_every_layer}" },
	{ id = "L10", name = "Level 10: The Archive", topic = "File forensics", xp = 300, where = "North side of the ring",
		brief = "The evidence is hidden in a file that isn't what its name says. Find it, then keep opening.",
		flag = "FLAG{files_hide_inside_files}" },
	{ id = "L11", name = "Level 11: Cafe 404 Wi-Fi", topic = "Packet sniffing", xp = 300, where = "Cafe 404, in the shops on the east side",
		brief = "You captured traffic on the cafe's open Wi-Fi. Someone logged in to the router while you were listening.",
		flag = "FLAG{plaintext_passwords_get_sniffed}" },
	{ id = "L12", name = "Level 12: The Arcade", topic = "Reverse engineering", xp = 350, where = "North-east side of the ring",
		brief = "The arcade cabinet wants a key. The program that checks it was left on the machine. Read it.",
		flag = "FLAG{secrets_in_code_are_not_secret}" },
	{ id = "L13", name = "Level 13: Pixel Pizza", topic = "Client-side checks", xp = 250, where = "Pixel Pizza, in the shops on the east side",
		brief = "Pixel Pizza's staff login is checked by the website itself. Find the staff code in what the site sends you.",
		flag = "FLAG{never_check_passwords_in_the_browser}" },
	{ id = "L14", name = "Level 14: The Gallery", topic = "Hidden data in images", xp = 300, where = "East side of the ring, south of the Web Lab",
		brief = "One of the gallery's photos is hiding a message. Find which one, and the passphrase that opens it.",
		flag = "FLAG{pictures_can_hide_messages}" },
	{ id = "L15", name = "Level 15: The Guessing Vault", topic = "Binary search", xp = 250, where = "South-east side of the ring",
		brief = "A vault with a number from 1 to 1000. You get 10 guesses and it says higher or lower. Never fail.",
		flag = "FLAG{binary_search_halves_the_problem}" },
	{ id = "L16", name = "Level 16: The Library", topic = "Vigenere cipher", xp = 350, where = "South-west side of the ring",
		brief = "The librarian encrypted a note with a Vigenere cipher. The key is somewhere in the library.",
		flag = "FLAG{vigenere_needs_a_key}" },
	{ id = "BOSS", name = "Level 3: The Mansion", topic = "Everything so far", xp = 500, where = "North, across the street",
		brief = "Find a way into the cave under the mansion, beat the laser corridor and open the vault.",
		flag = "FLAG{i_am_the_night}" },
	{ id = "TOWER", name = "FINAL BOSS: The Tower", topic = "Phishing, hashes, traps, bombs", xp = 1000, where = "West side of the ring",
		brief = "Five floors of puzzles and death traps. Clear every other level to get in. Each floor gives you one piece of the master password.",
		flag = "FLAG{you_beat_the_tower}" },
}

L.hosts = {
	hq = {
		title = "CYBER HQ", hq = true,
		banner = "Welcome, agent. Type 'missions' to see your jobs, 'submit FLAG{...}' to hand one in, or 'help'.",
		hint = "Flags look like FLAG{something}. Find them inside the levels and submit them here.",
	},

	-- Level 1
	["pw-door"] = {
		title = "SMARTLOCK 3000",
		banner = "Front door, Smith residence. Login required: login <user> <password>",
		users = { kevin = S.kevin },
		onSuccess = "open:PasswordHouse", successText = "The front door slides open.",
		trap = "pw-lockout",
		hint = "Who lives here? Check the mailbox. What would they use as a password? The yard has clues.",
	},
	["pw-laptop"] = {
		after = "pw-door", -- only answers once you got in through the front door this session
		title = "kevin@laptop", ip = "192.168.1.20",
		banner = "Kevin's laptop. He left it logged in. Try 'ls'.",
		files = {
			["notes.txt"] = "TODO\n- change the router password from the default!!\n- router is on the network somewhere ('scan')\n- buy dog food",
			["shopping.txt"] = "milk\nbread\ndog treats\nnew password ideas?? (no)",
		},
		network = { "router" },
		hint = "Read the files. Then 'scan' the network and 'connect router'.",
	},
	router = {
		title = "ROUTER R7", ip = "192.168.1.1",
		banner = "Router admin panel. Login required: login <user> <password>",
		users = { admin = S.router },
		protectedFiles = {
			["flag.txt"] = "FLAG{default_passwords_are_dangerous}\nSubmit it at Cyber HQ.",
			["config.txt"] = "wifi_name: SmithFamily\nwifi_password: " .. S.kevin .. "   <- same password again...\nremote_admin: ON",
		},
		trap = "pw-router",
		hint = "Devices often ship with a default login printed on a sticker. Can you see the router through the glass?",
	},

	-- Level 2
	["cipher-door"] = {
		title = "COMBINATION LOCK",
		banner = "A heavy lock. Enter the code: unlock <code>",
		code = S.door,
		onSuccess = "open:CipherCottage", successText = "The cottage door creaks open.",
		trap = "cage",
		hint = "The chalkboard text is base64 (letters, numbers, and often = at the end). Try: decode b64 <text>",
	},
	["cipher-pc"] = {
		after = "cipher-door",
		title = "grandma-pc",
		banner = "Grandma's old PC. Try 'ls'.",
		files = {
			["readme.txt"] = "Four secret messages, each hidden a different way.\nTools: decode b64 <text> | decode rot13 <text> | decode hex <text> | caesar <shift> <text>\nJoin the four words with underscores: FLAG{word1_word2_word3_word4}",
			["msg1.txt"] = C.rot13("word one is never"),
			["msg2.txt"] = C.hexenc("word two is roll"),
			["msg3.txt"] = C.caesar("word three is your", S.shift),
			["msg4.txt"] = C.b64enc("word four is own_crypto"),
		},
		hint = "One message per tool. For the Caesar one, Grandma's favourite number is on the wall, and you need to shift BACK.",
	},

	-- Level 4: the Web Lab
	["web-kiosk"] = {
		title = "SMARTHOME.LOCAL",
		banner = "This house's web dashboard. You are browsing as a guest. Try: curl /",
		pages = {
			["/"] = "<html>\n  <h1>SmartHome Dashboard</h1>\n  <p>Welcome, guest! Lights: ON  Heating: 21C</p>\n  <!-- dev note: hid the admin page from search engines, see robots.txt -->\n</html>",
			["/robots.txt"] = "User-agent: *\nDisallow: /admin-panel",
			["/admin-panel"] = {
				cookie = { "role", "admin" },
				denied = "403 Forbidden\nYou are: guest\n(your browser sent the cookie role=guest)",
				body = "ADMIN PANEL\nWelcome back, admin.\nFLAG{never_trust_a_cookie}\n\nThe server believed the cookie you sent. Real sites keep who-you-are on the server.",
			},
		},
		hint = "Read the page source (curl /), follow the dev note, then look at how the site decides who you are.",
	},

	-- Level 5: the Detective Den
	["detective-pc"] = {
		title = "INCIDENT RESPONSE",
		banner = "Someone broke into this server last night. Find out who. Try: ls",
		files = {
			["readme.txt"] = "An attacker guessed passwords until one worked.\nFind the IP address that FAILED again and again and then got IN.\nTool: grep <word> <file>\nThe flag is the IP with underscores, e.g. FLAG{10_0_0_1}",
			["auth.log"] = (function()
				local lines = {}
				local function add(t, msg) table.insert(lines, "Nov 29 " .. t .. " sshd: " .. msg) end
				add("21:02:11", "Accepted password for kevin from 192.168.1.20")
				for i = 1, 6 do add(string.format("22:%02d:%02d", 10 + i, i * 7 % 60), "Failed password for root from 198.51.100.23") end
				add("22:31:40", "Accepted password for kevin from 192.168.1.20")
				for i = 1, 12 do add(string.format("23:%02d:%02d", 20 + i, i * 13 % 60), "Failed password for admin from " .. S.ip) end
				add("23:33:05", "Accepted password for admin from " .. S.ip)
				add("23:34:12", "admin ran: wget http://" .. S.ip .. "/backdoor.sh")
				add("23:59:59", "Failed password for guest from 192.0.2.14")
				return table.concat(lines, "\n")
			end)(),
		},
		hint = "grep Accepted auth.log shows who got in. grep Failed auth.log shows who was guessing. Which IP is in both?",
	},

	-- Level 6: the key fob
	["car-fob"] = {
		title = "SNIFFER 433",
		banner = "A software radio someone left next to the supercar. It can listen to key fobs. Try: sniff",
		sniff = "Listening on 433.92 MHz... captured 4 packets from the owner's key fob:\n\n  [09:14:02]  LOCK     " .. S.fobLock .. "\n  [13:47:55]  UNLOCK   " .. S.fobUnlock .. "\n  [13:52:31]  LOCK     " .. S.fobLock .. "\n  [17:20:08]  UNLOCK   " .. S.fobUnlock .. "\n\nSend a code yourself with: replay <code>",
		code = S.fobUnlock:gsub(" ", ""),
		onSuccess = "carkey:Supercar",
		successText = "*beep beep* The supercar's lights flash and the doors unlock!\nFLAG{replay_attack_unlocked}\n\nThis fob sends the SAME code every time, so a recording works forever. Real cars use rolling codes: every press sends a new code, so a replayed one is rejected.\nThe car is yours now: press E on it to drive.",
		trap = "car-alarm",
		hint = "Run 'sniff'. Notice anything about the codes? Which one did the owner send to UNLOCK? Send it again with 'replay'.",
	},

	-- the self-driving taxi
	taxi = {
		title = "CYBERCAB AUTOPILOT",
		banner = "Welcome aboard! Type 'stops' to see where I go, then 'ride <stop>'. Jump to get out.",
		taxi = true,
		files = {
			["readme.txt"] = "CyberCab autopilot v2.1\nstops         list the stops\nride <stop>   drive there\nService technicians: settings are in service.cfg",
			["service.cfg"] = "# CyberCab service settings\n# TODO: take the tech login out of this file before the cabs go live!\ntech_user = tech\ntech_pin  = " .. S.taxiPin .. "\nturbo     = off   (techs only: 'turbo on')",
		},
		users = { tech = S.taxiPin },
		successText = "Service mode unlocked. Try 'turbo on'.",
		trap = "taxi-eject",
		hint = "Read the files. Technicians sometimes leave their login in a config file...",
	},


	-- Level 7: the Server Farm
	["farm-console"] = {
		title = "BYTESHOP SERVER", ip = "10.0.0.7",
		banner = "A server humming in the back of the ByteShop. Find out what's running on it. Try: nmap",
		ports = {
			[22] = { name = "ssh", banner = "SSH-2.0-OpenSSH_8.9  (needs a key you don't have)" },
			[80] = { name = "http", banner = "HTTP/1.1 200 OK\n<h1>ByteShop</h1> Computers, cables, coffee." },
			[8080] = { name = "http-dev", banner = "DEV CONSOLE\nTODO before launch: remove the debug backdoor on port " .. S.ncPort .. " (password: " .. S.ncWord .. ")" },
			[S.ncPort] = { name = "unknown", banner = "BACKDOOR v0.1 ... password?   (nc " .. S.ncPort .. " <password>)", password = S.ncWord,
				success = "Backdoor open.\nFLAG{open_ports_tell_stories}\nEvery open port is a door. Forgotten debug ports are a classic way in." },
		},
		hint = "nmap lists the open ports. nc <port> talks to one. Visit every port and read what it says.",
	},

	-- Level 8: the Bank
	["bank-login"] = {
		title = "CYBERBANK ONLINE", sql = true,
		banner = "Customer login: login <username> <password>\n(The developer says the database query is 'totally secure'.)",
		successText = "Welcome back, admin!   Balance: $9,999,999\nFLAG{sql_injection_breaks_logins}\nYour typing became part of the SQL query. Real sites use parameterised queries, so input can never become code.",
		hint = "Read the query it runs. What if your username had a ' to end the text early, then -- to turn the rest of the query into a comment?",
	},

	-- Level 9: the Post Office
	["post-parcel"] = {
		title = "POST OFFICE SORTING",
		banner = "A parcel nobody can open. Try: ls",
		parcel = (function()
			local enc = { b64 = C.b64enc, hex = C.hexenc, rot13 = C.rot13, bin = C.binenc }
			local s = "Delivered! FLAG{peel_every_layer}"
			for _, k in S.layers do s = enc[k](s) end
			return s
		end)(),
		files = {
			["readme.txt"] = "This parcel is wrapped in 3 layers. Each layer is a different encoding: base64, hex, rot13 or binary.\nPeel one layer at a time:  peel b64 | peel hex | peel rot13 | peel bin\nWrong guess? 'peel reset' puts the wrapping back.",
		},
		hint = "Binary is only 0s and 1s. Hex is 0-9 and a-f. Base64 mixes upper and lower case and often ends in =. ROT13 looks like scrambled words.",
	},

	-- Level 10: the Archive
	["archive-pc"] = {
		title = "CITY ARCHIVE",
		banner = "The archive's evidence drive. Something is hidden in these files. Try: ls",
		files = {
			["readme.txt"] = "Not every file is what its name says.\nTools: file <name>, strings <name>, unzip <name>",
			[S.disguise] = "(binary data: try 'file')",
			["report.pdf"] = "(binary data: try 'file')",
			["notes.txt"] = "Archivist's notes: the evidence is in a box inside another box. Keep opening.",
		},
		kinds = { [S.disguise] = "Zip archive data, at least v2.0 to extract", ["report.pdf"] = "PDF document, version 1.7",
			["inner.zip"] = "Zip archive data, at least v2.0 to extract", ["box.txt"] = "ASCII text", ["flag.txt"] = "ASCII text" },
		strings = { [S.disguise] = "PK\ninner.zip\nbox.txt\nPK", ["report.pdf"] = "%PDF-1.7\nQuarterly report\nNothing to see here\n%%EOF",
			["inner.zip"] = "PK\nflag.txt\nPK" },
		zips = {
			[S.disguise] = { ["inner.zip"] = "(binary data: try 'file')", ["box.txt"] = "One box open. There's another one inside." },
			["inner.zip"] = { ["flag.txt"] = "FLAG{files_hide_inside_files}\nThe name lied, the bytes didn't. 'file' reads the bytes, not the name." },
		},
		hint = "Run 'file' on every file. If one is really a zip, unzip it. Then look again.",
	},

	-- Level 11: Cafe 404 Wi-Fi
	["cafe-pcap"] = {
		title = "CAFE 404 WI-FI",
		banner = "The cafe's open Wi-Fi. You captured some traffic. Try: pcap",
		pcap = (function()
			local others = {
				{ "DNS   query cafe404.com", "Standard query A cafe404.com\nAnswer: 104.21.4.4" },
				{ "TLS   handshake bank.example", "(encrypted: HTTPS traffic can't be read)" },
				{ "HTTP  GET /menu.html", "GET /menu.html HTTP/1.1\n\n<h1>Today's specials</h1> Flat white, banana bread" },
				{ "DNS   query youtube.com", "Standard query A youtube.com" },
				{ "TLS   application data", "(encrypted: HTTPS traffic can't be read)" },
				{ "HTTP  GET /wifi-terms.html", "GET /wifi-terms.html HTTP/1.1\n\nBe nice. Don't hack the router." },
				{ "DNS   query roblox.com", "Standard query A roblox.com" },
			}
			local list = {}
			for i = 1, 8 do
				if i == S.packet then
					list[i] = { "HTTP  POST /login  (cafe-router)", "POST /login HTTP/1.1\nHost: cafe-router\nContent-Type: application/x-www-form-urlencoded\n\nuser=" .. S.cafeUser .. "&pass=" .. S.cafePass }
				else
					list[i] = table.remove(others, 1)
				end
			end
			return list
		end)(),
		network = { "cafe-router" },
		hint = "pcap lists the packets; follow <number> shows what was inside one. A login sent over plain HTTP isn't encrypted...",
	},
	["cafe-router"] = {
		title = "CAFE ROUTER", ip = "192.168.4.1",
		banner = "Router admin. Login required: login <user> <password>",
		users = { [S.cafeUser] = S.cafePass },
		protectedFiles = { ["flag.txt"] = "FLAG{plaintext_passwords_get_sniffed}\nAnyone on the same Wi-Fi could read that login. HTTPS would have encrypted it." },
		hint = "You need someone's login. Did anyone log in while you were listening?",
	},

	-- Level 12: the Arcade
	["arcade-cabinet"] = {
		title = "ARCADE: KEY MASTER",
		banner = "INSERT COIN... or a key. The cabinet's files are open. Try: ls",
		files = {
			["arcade.bin"] = "(compiled program: try 'strings')",
			["check.lua"] = "-- key check. DO NOT SHIP THIS FILE!\nlocal a = \"" .. S.arcade[1] .. "\"\nlocal b = \"" .. S.arcade[2] .. "\"\nlocal c = \"" .. S.arcade[3] .. "\"\nfunction check(key)\n    return key == c .. a .. b   -- .. joins text together\nend",
		},
		strings = { ["arcade.bin"] = "INSERT COIN\nHIGH SCORE\nEnter key:\nkey check moved to check.lua\nGAME OVER" },
		code = S.arcadeKey,
		successText = "*FANFARE* Free play unlocked!\nFLAG{secrets_in_code_are_not_secret}\nIf a program can check a key, the key is inside the program. Reverse engineers read it.",
		hint = "strings shows the readable text inside a program. Then read check.lua carefully: in what order does it join the pieces?",
	},

	-- Level 13: Pixel Pizza
	["pizza-site"] = {
		title = "PIXELPIZZA.COM",
		banner = "Pixel Pizza's ordering site. Staff can unlock the secret menu. Try: curl /",
		pages = {
			["/"] = "<html>\n  <h1>Pixel Pizza</h1>\n  <p>Order online!</p>\n  <script src=\"/staff.js\"></script>\n  <p>Staff: unlock <code> for the secret menu</p>\n</html>",
			["/staff.js"] = "// staff login check (runs in YOUR browser)\nconst SECRET = \"" .. C.b64enc(S.pizza) .. "\";\nfunction check(code) {\n  return code === atob(SECRET);   // atob() decodes base64\n}",
		},
		code = S.pizza,
		successText = "SECRET MENU UNLOCKED\nFLAG{never_check_passwords_in_the_browser}\nThe check ran in your browser, so the answer had to be sent to your browser too.",
		hint = "The page loads a script. Read it with curl. atob means 'decode base64'.",
	},

	-- Level 14: the Gallery
	["gallery-pc"] = {
		title = "GALLERY ARCHIVE",
		banner = "The gallery's photo archive. One picture is hiding a message. Try: ls",
		files = {
			["readme.txt"] = "Tools: exif <image> shows a photo's hidden details.\nsteghide <image> <passphrase> pulls out a hidden message.",
			["sunset.jpg"] = "(image: try 'exif')", ["harbour.jpg"] = "(image: try 'exif')", ["portrait.png"] = "(image: try 'exif')",
		},
		exif = (function()
			local t = {}
			local others = { "Turner", "Hopper", "Cassatt" }
			for i, f in { "sunset.jpg", "harbour.jpg", "portrait.png" } do
				if f == S.stegFile then
					t[f] = "Camera: Canon EOS R6\nDate: 2026:11:02 18:41\nArtist: " .. S.artist .. "\nComment: secret inside. The passphrase is my name."
				else
					t[f] = "Camera: Nikon Z5\nDate: 2026:10:" .. (10 + i) .. " 09:15\nArtist: " .. others[i] .. "\nComment: (none)"
				end
			end
			return t
		end)(),
		steg = { file = S.stegFile, pass = S.artist, text = "Extracted secret.txt:\nFLAG{pictures_can_hide_messages}\nSteganography hides data inside ordinary-looking files." },
		hint = "Check every photo with exif. One of them has a comment that tells you the passphrase.",
	},

	-- Level 15: the Guessing Vault
	["guess-vault"] = {
		title = "VAULT 1000",
		banner = "A number from 1 to 1000. 10 guesses, and it tells you HIGHER or LOWER. Run out and it picks a new number. Try: guess 500",
		guess = { max = 1000, tries = 10 },
		successText = "CLUNK. The vault swings open.\nFLAG{binary_search_halves_the_problem}\nHalving what's left every guess finds any number up to 1000 in 10 tries.",
		hint = "Always guess the middle of what's left: 500, then 250 or 750, and so on.",
	},

	-- Level 16: the Library
	["library-pc"] = {
		title = "LIBRARY CATALOGUE",
		banner = "The librarian left an encrypted note. Try: ls",
		files = {
			["readme.txt"] = "The note is encrypted with the Vigenere cipher.\nThe key is this week's featured book (look around the library).\nTool: vigenere <key> <text>",
			["note.txt"] = C.vigenere("the librarian hid this FLAG{vigenere_needs_a_key}", S.book),
		},
		hint = "Find the featured book on the poster outside. Its title is the key: vigenere <key> <text>",
	},

	-- FINAL BOSS: the tower
	["tower-gate"] = {
		title = "TOWER GATE",
		banner = "Badge reader. Only agents who cleared EVERY other level may enter. Type 'access'.",
		requires = { "L1", "L2", "BOSS", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11", "L12", "L13", "L14", "L15", "L16" },
		onSuccess = "open:Tower", successText = "The gate grinds open. Good luck.",
		hint = "Finish every other level and hand in its flag at HQ, then come back. Type 'missions' to see what's left.",
	},
	["tower-f1"] = {
		after = "tower-gate",
		title = "LOBBY MAIL",
		banner = "The lobby's mail terminal. The lift code is in this week's email from the Tower admin. Type 'ls'.",
		files = {
			["email1.txt"] = "From: IT Support <support@tower-helpdesk.net>\nSubject: URGENT!!! account deleted in 10 minutes\n\nVerify NOW with the lift code " .. S.fake1 .. " and reply with your password!!!",
			["email2.txt"] = "From: Tower Admin <admin@thetower.local>\nSubject: Weekly lift code\n\nHi all, the lift code this week is " .. S.lift .. ". Don't share it outside the building.\n- Admin",
			["email3.txt"] = "From: Tower Admin <admin@thetovver.local>\nSubject: NEW lift code, use it right now\n\nThe code changed! Use " .. S.fake2 .. " immediately.",
		},
		code = S.lift, trapCodes = { S.fake1, S.fake2 }, trapCodeTrap = "gas",
		onSuccess = "lift:2", successText = "Lift unlocked.\nMASTER PASSWORD, piece 1 of 4: Never",
		trap = "gas",
		hint = "Only one email really came from the admin. Read the sender's address letter by letter.",
	},
	["tower-f2"] = {
		after = "tower-f1",
		title = "HASH HALL",
		banner = "The admin's password is stored as a hash. Type 'ls'.",
		files = {
			["readme.txt"] = "Passwords are never stored as plain text, only as hashes.\nA hash is one-way: you can't reverse it, but you CAN hash guesses and compare.\nUse: hash <word>",
			["shadow.txt"] = "admin:" .. C.hash(S.hashWord),
			["wordlist.txt"] = table.concat(WORDLIST, "\n"),
		},
		users = { admin = S.hashWord },
		onSuccess = "lift:3", successText = "Lift unlocked.\nMASTER PASSWORD, piece 2 of 4: Trust",
		trap = "laser",
		hint = "Hash each word in wordlist.txt until one matches the hash in shadow.txt. That's a dictionary attack.",
	},
	["tower-f3"] = {
		after = "tower-f2",
		title = "LAVA CONTROL",
		banner = "You made it across. Type 'ls'.",
		files = { ["rules.txt"] = "The lift code is the number of stepping stones in the lava." },
		code = "5",
		onSuccess = "lift:4", successText = "Lift unlocked.\nMASTER PASSWORD, piece 3 of 4: The",
		trap = "lava",
		hint = "Count every stone, even the ones that keep disappearing.",
	},
	["tower-f4"] = {
		after = "tower-f3",
		title = "BOMB CONTROL",
		banner = "A bomb is wired to the lift. Reading the defuse sheet starts the timer. Type 'ls'.",
		files = {
			["bomb.txt"] = "SERIAL: " .. S.serial .. "    WIRES: red, blue, green, yellow\n\nFollow the FIRST rule that applies:\n1. If the serial number ends in a letter, cut blue.\n2. If there is a yellow wire and the serial ends in an even number, cut yellow.\n3. If there are exactly four wires, cut the wire that is the same colour as the beacon on top of this tower.\n4. Otherwise cut red.\n\nType: cut <colour>",
		},
		bomb = { wire = S.wire },
		onSuccess = "lift:5", successText = "The lift to the roof opens.\nMASTER PASSWORD, piece 4 of 4: Client",
		hint = "Work through the rules in order. You saw the beacon on your way in.",
	},
	["tower-roof"] = {
		after = "tower-f4",
		title = "TOWER ROOT",
		banner = "Root console. Log in as root with the master password (four pieces, joined, capitals kept).",
		users = { root = "NeverTrustTheClient" },
		onSuccess = "win:Tower", successText = "ROOT ACCESS GRANTED.\nFLAG{you_beat_the_tower}\nHand it in at Cyber HQ.",
		trap = "lightning",
		hint = "Never + Trust + The + Client. It's also the golden rule of game security: never trust the client.",
	},
}

-- this server's answers, for the place owner's 'secrets' command
L.secrets = S
function L.secretsText()
	local vault = game:GetService("ServerStorage"):GetAttribute("VaultCode")
	return table.concat({
		"THIS SERVER'S SECRETS (owner only)",
		"L1  door: login kevin " .. S.kevin .. "   router: login admin " .. S.router,
		"L2  door code: " .. S.door .. "   Caesar shift: " .. S.shift .. " (caesar -" .. S.shift .. ")",
		"L5  attacker: " .. S.ip .. "   flag: FLAG{" .. S.ip:gsub("%.", "_") .. "}",
		"L6  replay " .. S.fobUnlock .. "   (lock code " .. S.fobLock .. ")",
		"L3  vault code: " .. tostring(vault or "?"),
		"Taxi  login tech " .. S.taxiPin,
		"L7  nc " .. S.ncPort .. " " .. S.ncWord .. "   L8  login admin'-- x   L9  peel " .. table.concat({ S.layers[3], S.layers[2], S.layers[1] }, ", then "),
		"L10  unzip " .. S.disguise .. ", unzip inner.zip   L11  packet " .. S.packet .. ": login " .. S.cafeUser .. " " .. S.cafePass .. "   L12  unlock " .. S.arcadeKey,
		"L13  unlock " .. S.pizza .. "   L14  steghide " .. S.stegFile .. " " .. S.artist .. "   L15  binary search   L16  vigenere " .. S.book,
		"Tower  lift " .. S.lift .. " (traps " .. S.fake1 .. ", " .. S.fake2 .. ")   hash word: " .. S.hashWord .. "   serial " .. S.serial .. " -> cut " .. S.wire .. "   lava: unlock 5   root: NeverTrustTheClient",
	}, "\n")
end

return L
