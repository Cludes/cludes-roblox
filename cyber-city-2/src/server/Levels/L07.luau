-- Level 7: Number Bookshop (Old Town, week 5). Three words written in binary, hex and A=1 numbers
-- on the book spines of three shelves; the password is the three decoded and joined.
local P = require(script.Parent.Parent.Puzzle)
local C = require(script.Parent.Parent.Cipher)
local World = require(script.Parent.Parent.World)

local SHORT = { "owl", "ink", "map", "key", "fox", "sun", "web", "log", "box", "pin", "hat", "oak", "jam", "cup", "bee", "elk" }
local function words(S)
	return S:pick(0, "l7a", SHORT), S:pick(0, "l7b", SHORT), S:pick(0, "l7c", SHORT)
end

return P.level({
	id = "7", slug = "numbers", title = "Number Bookshop", week = 5,
	objective = "Read text written as binary, hexadecimal and letter numbers.",
	briefing = "The bookshop's staff password is hidden on three shelves, each written in a different number system.",
	lesson = "Computers store every letter as a number. Binary, hex and decimal are just different ways to write the same number, so text can hide in plain sight as digits.",
	hints = {
		"Read the three shelf labels on the wall, then cat catalogue.txt.",
		"Shelf A is binary (bin -d), shelf B is hex (hex -d), shelf C is A=1 numbers (a1z26 -d).",
		"Decode all three, join them in order A, B, C, lower case, then: checkout <password>",
	},
	station = "till", user = "clerk",
	banner = "NUMBER BOOKSHOP  |  till\nStaff only. Tools: bin, hex, a1z26",
	help = "bin -d, hex -d and a1z26 -d decode. checkout <password> opens the till.",
	tools = { "bin", "hex", "a1z26" },
	setup = function(city, S)
		local a, b, c = words(S)
		World.set(city, "L07 Number Bookshop", "Clue_BookA", "SHELF A  (binary)\n" .. C.binencode(a))
		World.set(city, "L07 Number Bookshop", "Clue_BookB", "SHELF B  (hex)\n" .. C.hexencode(b))
		World.set(city, "L07 Number Bookshop", "Clue_BookC", "SHELF C  (A=1, B=2 ...)\n" .. C.a1z26encode(c))
	end,
	files = function()
		return {
			["catalogue.txt"] = P.note("catalogue", function()
				return "Staff password = the codes on shelves A, B and C, decoded and joined in that order, lower case."
			end),
		}
	end,
	answer = {
		cmd = "checkout", usage = "checkout <password>", need = "catalogue", needMsg = "Read catalogue.txt first.",
		check = function(S, _, args)
			local a, b, c = words(S)
			return string.lower(args[1]) == a .. b .. c
		end,
		ok = "The till drawer slides open. Type ls.",
		fail = "Wrong password.",
	},
	prize = { path = "till/receipt.txt", text = "Receipt: 1 x rare book. Paid with a flag." },
	answers = function(S, uid)
		local a, b, c = words(S)
		return { "checkout " .. a .. b .. c, "flag: " .. S:flag(uid, "7", "numbers") }
	end,
})
