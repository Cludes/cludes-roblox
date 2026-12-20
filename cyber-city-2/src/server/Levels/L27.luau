-- Level 27: Code Reading Room (Factory, week 7). The password check is readable source code; work
-- out what it compares against.
local P = require(script.Parent.Parent.Puzzle)
local RevEng = require(script.Parent.Parent.RevEng)

local SHORT = { "gear", "bolt", "nut", "cog", "lever", "spring", "valve", "rivet" }
local function secret(S)
	local p1, p2, p3 = S:pick(0, "l27a", SHORT), S:pick(0, "l27b", SHORT), S:pick(0, "l27c", SHORT)
	local n = S:int(0, "l27n", 12, 99)
	return p1, p2, p3, n, p3 .. p1 .. tostring(n * 2)
end

local function lines(S)
	local p1, p2, p3, n = secret(S)
	return {
		"# Vault door training. Read the check, then type the password.",
		"def check(pw):",
		"    parts = [\"" .. p1 .. "\", \"" .. p2 .. "\", \"" .. p3 .. "\"]",
		"    number = " .. n .. " * 2",
		"    return pw == parts[2] + parts[0] + str(number)",
		"# Note: lists count from 0, so parts[0] is the first one.",
	}
end

return P.level({
	id = "27", slug = "readcode", title = "Code Reading Room", week = 7,
	objective = "Read a password check in source code and work out the password.",
	briefing = "The door's check is right there in check.py. Read it carefully and build the password it wants.",
	lesson = "If you can read the code that checks a password, you can usually work out the password. Real checks compare hashes, and the secret never sits in the code.",
	hints = {
		"cat check.py and read it line by line.",
		"parts[0] is the first word, parts[2] the third. number is " .. "a sum you can do with calc.",
		"The password is the third part, then the first part, then the number. unlock <password>",
	},
	station = "door", user = "reader",
	banner = "CODE READING ROOM  |  vault door\nThe door's check is in check.py. Tools: calc",
	help = "cat check.py shows the code. calc <expression> does arithmetic. unlock <password> opens the door.",
	commands = { calc = RevEng.tools(function() return {} end).calc },
	files = function()
		return {
			["check.py"] = P.note("code", function(_, S) return RevEng.listing(lines(S)) end),
		}
	end,
	answer = {
		cmd = "unlock", usage = "unlock <password>", need = "code", needMsg = "Read check.py first.",
		check = function(S, _, args)
			local _, _, _, _, pw = secret(S)
			return string.lower(args[1]) == pw
		end,
		ok = "The vault door swings open. Type ls.",
		fail = "The door does not budge.",
	},
	prize = { path = "vault/flag.txt", text = "Behind the door: a flag on a reading stand." },
	answers = function(S, uid)
		local _, _, _, _, pw = secret(S)
		return { "unlock " .. pw, "flag: " .. S:flag(uid, "27", "readcode") }
	end,
})
