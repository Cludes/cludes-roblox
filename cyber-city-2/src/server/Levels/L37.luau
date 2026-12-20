-- Level 37: Shuffle Safe (Vault District, week 10). The safe moves the password's letters around
-- and compares the result. Feeding the shuffle a known input shows where every letter goes.
local P = require(script.Parent.Parent.Puzzle)
local V = require(script.Parent.Parent.Vault)

-- out[i] = password[PERM[i]] (1-based). Matches the code shown in SafeDoor.java (0-based).
local PERM = { 1, 2, 3, 4, 8, 7, 6, 5, 12, 13, 14, 15, 16, 9, 10, 11 }

local function pw(S, uid: number): string
	local out = table.create(16)
	for i = 1, 16 do out[i] = string.char(97 + S:word32(uid, "l37pw", i) % 26) end
	return table.concat(out)
end

local vt = V.tools(PERM)
return P.level({
	id = "37", slug = "shuffle", title = "Shuffle Safe", week = 10,
	objective = "Undo a position shuffle by probing it with a known input.",
	briefing = "The Shuffle Safe scrambles the order of your password's letters and compares the result with a stored string.",
	lesson = "Moving letters around is not encryption: the rule is fixed, so it can be run backwards. Feeding a transformation a known input (abcdef...) and watching the output is how reverse engineers map what code does.",
	hints = {
		"cat SafeDoor.java. The stored string is your password after the shuffle.",
		"scramble abcdefghijklmnop shows where each position ends up: if the output's 5th letter is h, the password's 8th letter went there.",
		"Put each stored letter back in the position it came from, then: open <password>",
	},
	station = "safe", user = "locksmith",
	banner = "SHUFFLE SAFE  |  safe keypad\nThe check is in SafeDoor.java. Tools: scramble",
	help = "scramble <16 letters> runs the safe's shuffle on any text. open <password> tries the safe.",
	commands = { scramble = vt.scramble },
	files = function()
		return {
			["SafeDoor.java"] = P.note("safe", function(c, S)
				return table.concat({
					"// SafeDoor.java: the safe's password check. Positions count from 0.",
					"char[] buffer = new char[16];",
					"for (int i = 0; i < 4; i++)  buffer[i] = password.charAt(i);",
					"for (int i = 4; i < 8; i++)  buffer[i] = password.charAt(11 - i);",
					"for (int i = 8; i < 16; i++) buffer[i] = password.charAt(8 + (i - 5) % 8);",
					'return new String(buffer).equals("' .. V.shuffle(pw(S, c.uid), PERM) .. '");',
				}, "\n")
			end),
		}
	end,
	answer = {
		cmd = "open", usage = "open <password>", need = "safe", needMsg = "Read the safe's code first.",
		check = function(S, uid, args) return args[1] == pw(S, uid) end,
		ok = "The dial spins by itself and the safe pops open. Type ls.",
		fail = "The safe beeps twice.",
	},
	prize = { path = "safe/flag.txt", text = "Inside the safe, under a stack of fake money: a flag." },
	answers = function(S, uid)
		return { "open " .. pw(S, uid), "flag: " .. S:flag(uid, "37", "shuffle") }
	end,
})
