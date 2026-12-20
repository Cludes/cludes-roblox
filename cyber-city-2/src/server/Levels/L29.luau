-- Level 29: Transformation Plant (Factory, week 10). A password was scrambled by a known algorithm
-- (each character shifted by its position). Reverse the algorithm to get it back.
local P = require(script.Parent.Parent.Puzzle)
local RevEng = require(script.Parent.Parent.RevEng)
local Secrets = require(script.Parent.Parent.Secrets)

local function pw(S)
	return S:pick(0, "l29pw", Secrets.Words)
end
local function scrambled(word: string): string
	local codes = {}
	for i = 1, #word do table.insert(codes, tostring(string.byte(word, i) + (i - 1))) end
	return table.concat(codes, " ")
end

return P.level({
	id = "29", slug = "transform", title = "Transformation Plant", week = 10,
	objective = "Reverse a known transformation to recover the original text.",
	briefing = "The plant stores its password scrambled. The scrambling code is in scramble.py. Undo it.",
	lesson = "Encoding with a known, reversible algorithm is not protection: anyone who reads the algorithm can run it backwards. Real password storage uses one-way hashes.",
	hints = {
		"cat scramble.py: each character's code had its position added (the first position is 0).",
		"Subtract 0 from the first code, 1 from the second, 2 from the third, and so on. calc helps.",
		"fromcodes <your numbers> turns them back into text. Then: unlock <password>",
	},
	station = "line", user = "operator",
	banner = "TRANSFORMATION PLANT  |  production line\nThe scrambler is scramble.py. Tools: chars, fromcodes, calc",
	help = "chars <text> shows character codes, fromcodes <n ...> turns codes into text, calc does arithmetic. unlock <password>.",
	commands = (function()
		local t = RevEng.tools(function() return {} end)
		return { chars = t.chars, fromcodes = t.fromcodes, calc = t.calc }
	end)(),
	files = function()
		return {
			["scramble.py"] = P.note("code", function(_, S)
				return RevEng.listing({
					"# The password was scrambled like this before it was stored:",
					"def scramble(pw):",
					"    out = \"\"",
					"    for i in range(len(pw)):        # i counts 0, 1, 2, ...",
					"        out += chr(ord(pw[i]) + i)   # each character moves up by its position",
					"    return out",
					"# Stored result, as character codes: " .. scrambled(pw(S)),
				})
			end),
		}
	end,
	answer = {
		cmd = "unlock", usage = "unlock <password>", need = "code", needMsg = "Read scramble.py first.",
		check = function(S, _, args) return string.lower(args[1]) == pw(S) end,
		ok = "The production line restarts. Type ls.",
		fail = "That is not the password.",
	},
	prize = { path = "output/flag.txt", text = "Off the end of the line: a flag." },
	answers = function(S, uid)
		return { "codes " .. scrambled(pw(S)) .. " -> unlock " .. pw(S), "flag: " .. S:flag(uid, "29", "transform") }
	end,
})
