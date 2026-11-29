-- Levels.example: the SHAPE of the level data, without the answers.
-- The real Levels module lives only in the place (ServerScriptService.CyberCity.Levels),
-- because it holds every password, code and flag. Copy this to Levels.luau to build your own.
local C = require(script.Parent:WaitForChild("Cipher"))

local L = {}

-- One entry per mission. The flag is checked on the server when a player types `submit`.
L.missions = {
	{ id = "L1", name = "Level 1: Example House", topic = "Breaking logins", xp = 150,
		where = "Somewhere in town", brief = "What the player has to do.", flag = "FLAG{replace_me}" },
}

-- Every terminal part has a `Host` attribute that names one of these.
L.hosts = {
	hq = { title = "CYBER HQ", hq = true, banner = "Welcome, agent.", hint = "Submit flags here." },

	["example-door"] = {
		title = "SMART LOCK",
		banner = "Login required: login <user> <password>",
		users = { someone = "a-password-the-clues-point-to" },
		onSuccess = "open:ExampleHouse",   -- World.action: slides that level's FrontDoor open
		successText = "The door opens.",
		trap = "pw-lockout",               -- World.trap after three wrong tries
		hint = "Where would this person get their password from?",
	},
	["example-pc"] = {
		title = "example-pc", ip = "192.168.1.20",
		banner = "Try 'ls'.",
		files = { ["note.txt"] = C.b64enc("encoded messages are made with the Cipher helpers") },
		network = { "example-router" },    -- what `scan` shows and `connect` allows
	},
	["example-router"] = {
		title = "ROUTER", ip = "192.168.1.1",
		banner = "Login required.",
		users = { admin = "change-me" },
		protectedFiles = { ["flag.txt"] = "FLAG{replace_me}" }, -- only readable after login
	},
	["example-lock"] = { title = "COMBINATION LOCK", banner = "unlock <code>", code = "0000", onSuccess = "open:ExampleHouse", trap = "cage" },
}

return L
