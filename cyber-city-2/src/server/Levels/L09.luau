-- Level 9: Nesting Doll Toyshop (Old Town, week 5). Layered encodings: base64 around hex around
-- ROT13. The player peels one layer at a time, recognising each from how it looks.
local P = require(script.Parent.Parent.Puzzle)
local C = require(script.Parent.Parent.Cipher)
local Secrets = require(script.Parent.Parent.Secrets)

local function word(S)
	return S:pick(0, "l9word", Secrets.Words)
end

return P.level({
	id = "9", slug = "matryoshka", title = "Nesting Doll Toyshop", week = 5,
	objective = "Peel several layers of encoding, recognising each one.",
	briefing = "The toyshop's prize doll has a password inside it, wrapped in layer after layer of encoding.",
	lesson = "Real data is often encoded several times over. The skill is recognising each layer from its look: base64 (letters and = signs), hex (0-9 and a-f), ROT13 (words that look like nonsense).",
	hints = {
		"cat doll.txt shows the outer doll.",
		"Look at each result: = at the end means base64 -d; only 0-9 and a-f means hex -d; scrambled words mean rot13.",
		"The order is base64, then hex, then rot13. The last layer says the password: open <password>",
	},
	station = "doll", user = "shopper",
	banner = "MATRYOSHKA TOYS  |  prize doll\nThe outer doll is in doll.txt. Tools: base64, hex, rot13",
	help = "base64 -d, hex -d and rot13 peel layers. open <password> opens the last doll.",
	tools = { "base64", "hex", "rot13" },
	files = function()
		return {
			["doll.txt"] = P.note("doll", function(_, S)
				local inner = C.rot13("the password is " .. word(S))
				return "Outer doll:\n" .. C.b64encode(C.hexencode(inner))
			end),
		}
	end,
	answer = {
		cmd = "open", usage = "open <password>", need = "doll", needMsg = "Open what? Read doll.txt first.",
		check = function(S, _, args) return string.lower(args[1]) == word(S) end,
		ok = "Click. The smallest doll opens. Type ls.",
		fail = "The doll stays shut.",
	},
	prize = { path = "doll/core.txt", text = "In the tiniest doll: a rolled-up flag." },
	answers = function(S, uid)
		return { "open " .. word(S), "flag: " .. S:flag(uid, "9", "matryoshka") }
	end,
})
