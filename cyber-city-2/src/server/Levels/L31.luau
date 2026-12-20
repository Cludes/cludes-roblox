-- Level 31: Hash House (Crypto Heights, week 5). A leaked database stores a password as a fast,
-- unsalted hash; hashing every word in a wordlist finds it.
local P = require(script.Parent.Parent.Puzzle)
local K = require(script.Parent.Parent.CryptoKit)
local Secrets = require(script.Parent.Parent.Secrets)

local WORDS = { "dragon", "monkey", "shadow", "sunshine", "princess", "football", "letmein", "master", "hunter", "ranger",
	"coffee", "summer", "winter", "spring", "autumn", "silver", "golden", "rocket", "planet", "galaxy", "cookie", "banana",
	"pirate", "ninja", "wizard", "falcon", "tiger", "panther", "thunder", "storm", "blizzard", "volcano", "canyon", "harbor",
	"marble", "velvet", "crystal", "phoenix", "comet", "meteor" }
local function pw(S)
	return S:pick(0, "l31pw", WORDS)
end

local tools = K.tools({
	wordlists = function() return { ["top40.txt"] = WORDS } end,
	crack = function(ctx) ctx:done("crack") end,
})
return P.level({
	id = "31", slug = "hashes", title = "Hash House", week = 5,
	objective = "Crack an unsalted password hash with a wordlist.",
	briefing = "Hash House leaked its user database. Passwords are stored as hashes, which they thought was safe.",
	lesson = "A hash cannot be reversed, but a guess can be hashed and compared. Fast, unsalted hashes let attackers test millions of common passwords a second, so sites must use slow, salted password hashes.",
	hints = {
		"cat leak/users.db shows each user's hash. ls wordlists.",
		"hash <word> shows a word's hash. hashcrack <hash> wordlists/top40.txt tries every word in the list.",
		"hashcrack <admin's hash> wordlists/top40.txt, then: login admin <password>",
	},
	station = "server", user = "intruder",
	banner = "HASH HOUSE  |  leaked server\nThe leak is in leak/users.db. Tools: hash, hashcrack",
	help = "hash <text> prints a hash, hashcrack <hash> <wordlist> searches a list. login <user> <password> logs in.",
	commands = { hash = tools.hash, hashcrack = tools.hashcrack },
	files = function(_, S)
		return {
			leak = { ["users.db"] = "user    hash (FNV-1a, unsalted)\nguest   " .. K.hash("guest") .. "\nadmin   " .. K.hash(pw(S)) .. "\nbackup  " .. K.hash("backup2019") },
			wordlists = { ["top40.txt"] = table.concat(WORDS, "\n") },
		}
	end,
	answer = {
		cmd = "login", usage = "login <user> <password>", args = 2, need = "crack", needMsg = "You do not know the admin password. Crack the hash first.",
		check = function(S, _, args) return string.lower(args[1]) == "admin" and args[2] == pw(S) end,
		ok = "Logged in as admin. Type ls.",
		fail = "Login failed.",
	},
	prize = { path = "admin/flag.txt", text = "Admin's desktop wallpaper: a flag." },
	answers = function(S, uid)
		return { "hash " .. K.hash(pw(S)) .. " = " .. pw(S), "flag: " .. S:flag(uid, "31", "hashes") }
	end,
})
