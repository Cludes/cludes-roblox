-- Level 30: Keygen Foundry (Factory, week 12). The licence key is made from the user's own name by
-- a known algorithm, so anyone who reads it can make a valid key. The key is different for every
-- player, because it uses their name.
local P = require(script.Parent.Parent.Puzzle)
local RevEng = require(script.Parent.Parent.RevEng)

local function keyFor(name: string): string
	name = string.lower(name)
	local total = 0
	for i = 1, #name do total += string.byte(name, i) end
	return "FOUNDRY-" .. string.upper(string.reverse(name)) .. "-" .. tostring(total % 997)
end

return P.level({
	id = "30", slug = "keygen", title = "Keygen Foundry", week = 12,
	objective = "Read a licence-key algorithm and generate your own valid key.",
	briefing = "The foundry's software only runs with a licence key made from your username. The key maker is right there.",
	lesson = "If the rule that makes keys ships with the software, anyone can make keys. Real licensing signs keys with a secret only the seller has.",
	hints = {
		"cat keygen.py and cat licence.txt (your name, as the foundry sees it).",
		"Lower-case the name, add up its character codes (chars gives them, calc adds them), then take the total % 997.",
		"Key = FOUNDRY- + your name reversed in capitals + - + that number. activate <key>",
	},
	station = "furnace", user = "smith",
	banner = "KEYGEN FOUNDRY  |  furnace control\nUnlicensed copy. Tools: chars, calc",
	help = "chars <text> shows character codes, calc does arithmetic. activate <key> activates the licence.",
	commands = (function()
		local t = RevEng.tools(function() return {} end)
		return { chars = t.chars, calc = t.calc }
	end)(),
	files = function(ctx)
		return {
			["keygen.py"] = P.note("code", function()
				return RevEng.listing({
					"# Licence keys are made from your username.",
					"def make_key(name):",
					"    name = name.lower()",
					"    total = 0",
					"    for c in name:",
					"        total = total + ord(c)",
					"    return \"FOUNDRY-\" + name[::-1].upper() + \"-\" + str(total % 997)",
					"# name[::-1] means the name reversed.",
				})
			end),
			["licence.txt"] = "Licence holder: " .. ctx.player.Name .. "\nKey: (none)",
		}
	end,
	answer = {
		cmd = "activate", usage = "activate <key>", need = "code", needMsg = "Read keygen.py first.",
		check = function(_, _, args, ctx) return string.upper(args[1]) == keyFor(ctx.player.Name) end,
		ok = "Licence accepted. The furnace roars. Type ls.",
		fail = "Invalid licence key.",
	},
	prize = { path = "casting/flag.txt", text = "Cast in molten metal: a flag." },
	answers = function(S, uid)
		return { "key for this player's name (keyFor(name)); flag: " .. S:flag(uid, "30", "keygen") }
	end,
})
