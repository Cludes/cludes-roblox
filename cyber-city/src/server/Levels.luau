-- Levels: missions, devices, passwords and flags. SERVER ONLY: it lives in ServerScriptService,
-- so players' clients can never read it. Every password and code here is made up for the game.
local C = require(script.Parent:WaitForChild("Cipher"))

local L = {}

L.missions = {
	{ id = "L1", name = "Level 1: Password House", topic = "Breaking logins", xp = 150, where = "West along Main Street",
		brief = "Kevin uses one password for everything. Get into his house, then into his router, and bring back the flag.",
		flag = "FLAG{default_passwords_are_dangerous}" },
	{ id = "L2", name = "Level 2: Cipher Cottage", topic = "Codebreaking", xp = 200, where = "East along Main Street",
		brief = "Grandma hides everything in codes. Crack the door code, then decode her four messages.",
		flag = "FLAG{never_roll_your_own_crypto}" },
	{ id = "BOSS", name = "Final Boss: The Mansion", topic = "Everything", xp = 500, where = "North, across the street",
		brief = "Find a way into the cave under the mansion, beat the laser corridor and open the vault.",
		flag = "FLAG{i_am_the_night}" },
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
		users = { kevin = "Fluffy2009" },
		onSuccess = "open:PasswordHouse", successText = "The front door slides open.",
		trap = "pw-lockout",
		hint = "Who lives here? Check the mailbox. What would they use as a password? The yard has clues.",
	},
	["pw-laptop"] = {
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
		users = { admin = "admin" },
		protectedFiles = {
			["flag.txt"] = "FLAG{default_passwords_are_dangerous}\nSubmit it at Cyber HQ.",
			["config.txt"] = "wifi_name: SmithFamily\nwifi_password: Fluffy2009   <- same password again...\nremote_admin: ON",
		},
		trap = "pw-router",
		hint = "Devices often ship with a default login printed on a sticker. Can you see the router through the glass?",
	},

	-- Level 2
	["cipher-door"] = {
		title = "COMBINATION LOCK",
		banner = "A heavy lock. Enter the code: unlock <code>",
		code = "4242",
		onSuccess = "open:CipherCottage", successText = "The cottage door creaks open.",
		trap = "cage",
		hint = "The chalkboard text is base64 (letters, numbers, and often = at the end). Try: decode b64 <text>",
	},
	["cipher-pc"] = {
		title = "grandma-pc",
		banner = "Grandma's old PC. Try 'ls'.",
		files = {
			["readme.txt"] = "Four secret messages, each hidden a different way.\nTools: decode b64 <text> | decode rot13 <text> | decode hex <text> | caesar <shift> <text>\nJoin the four words with underscores: FLAG{word1_word2_word3_word4}",
			["msg1.txt"] = C.rot13("word one is never"),
			["msg2.txt"] = C.hexenc("word two is roll"),
			["msg3.txt"] = C.caesar("word three is your", 3),
			["msg4.txt"] = C.b64enc("word four is own_crypto"),
		},
		hint = "One message per tool. For the Caesar one, Grandma's favourite number is on the wall, and you need to shift BACK.",
	},
}

return L
