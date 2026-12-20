-- Level 6: Caesar's Bakery (Old Town, week 5). An order encrypted with an unknown Caesar shift.
-- The chalkboard teaches the brute-force trick: try all 25 shifts and look for English.
local P = require(script.Parent.Parent.Puzzle)
local C = require(script.Parent.Parent.Cipher)

local SPICES = { "cinnamon", "nutmeg", "vanilla", "saffron", "cardamom", "ginger", "clove", "honey", "anise", "maple" }
local function secret(S)
	return S:pick(0, "l6spice", SPICES), S:int(0, "l6shift", 1, 25)
end

return P.level({
	id = "6", slug = "caesar", title = "Caesar's Bakery", week = 5,
	objective = "Break a Caesar cipher with an unknown shift by trying every shift.",
	briefing = "The bakery's secret order is scrambled with a Caesar shift. Nobody remembers the shift. Find the secret ingredient.",
	lesson = "A Caesar cipher only has 25 possible keys, so a computer (or a patient person) can try them all. Ciphers need far more keys than that to be safe.",
	hints = {
		"cat order.txt shows the scrambled order.",
		"You do not need the shift: caesar all <text> prints every possible shift. Look for the line that is English.",
		"Copy the scrambled line after caesar all, find SECRET INGREDIENT IS ..., then: bake <ingredient>",
	},
	station = "oven", user = "baker",
	banner = "CAESAR'S BAKERY  |  order terminal\nToday's secret order is in order.txt. Tools: caesar, caesar all",
	help = "caesar <shift> <text> shifts letters back. caesar all <text> tries every shift. bake <ingredient> starts the oven.",
	tools = { "caesar" },
	files = function(ctx, S)
		return {
			["order.txt"] = P.note("order", function(_, S2)
				local spice, k = secret(S2)
				return "SECRET ORDER (Caesar, shift unknown):\n" .. C.caesar("SECRET INGREDIENT IS " .. string.upper(spice), k)
			end),
			["menu.txt"] = "Pastries, pies and cakes. Secret recipes are always shifted.",
		}
	end,
	answer = {
		cmd = "bake", usage = "bake <ingredient>", need = "order", needMsg = "Bake what? Read order.txt first.",
		check = function(S, _, args) return string.lower(args[1]) == (secret(S)) end,
		ok = "The oven roars to life. Something is baking... type ls.",
		fail = "Wrong ingredient. The cake collapses.",
		lockMsg = "The oven burned the cake! It is cooling down for 30 seconds.",
	},
	prize = { path = "oven/cake.txt", text = "A perfect cake. Written in icing: a flag." },
	answers = function(S, uid)
		local spice, k = secret(S)
		return { "shift " .. k .. ", bake " .. spice, "flag: " .. S:flag(uid, "6", "caesar") }
	end,
})
