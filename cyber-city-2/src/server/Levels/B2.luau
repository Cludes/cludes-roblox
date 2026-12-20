-- Boss 2: Clock Tower (Old Town, week 5). The bell rope tag is hex, inside that base64, inside that
-- a Caesar cipher whose shift is the hour on the tower clock. Every Old Town skill in one chain.
local P = require(script.Parent.Parent.Puzzle)
local C = require(script.Parent.Parent.Cipher)
local Secrets = require(script.Parent.Parent.Secrets)
local World = require(script.Parent.Parent.World)

local function secret(S)
	return S:int(0, "b2hour", 1, 11), S:pick(0, "b2min", { 0, 15, 30, 45 }), S:pick(0, "b2code", Secrets.Words)
end

return P.level({
	id = "B2", slug = "clocktower", title = "Clock Tower", week = 5,
	objective = "Chain every Old Town skill: hex, base64 and a Caesar shift given by a clue in the world.",
	briefing = "The Clock Tower keeper hid the bell code under three layers. The last layer is a Caesar cipher; the keeper always uses the hour on the tower clock as the shift.",
	lesson = "Stacking encodings does not make anything secret: each layer is undone with the right tool. Only a key that stays secret makes a cipher strong, and a key written on a clock is not secret.",
	hints = {
		"cat note.txt and cat bell.txt. The tower clock display shows the time.",
		"bell.txt is hex. Decode it with hex -d; the result is base64, so base64 -d it.",
		"The last layer is Caesar with the clock's hour as the shift: caesar <hour> <text>. Then: ring <code>",
	},
	station = "belfry", user = "keeper",
	banner = "CLOCK TOWER  |  belfry console\nThe bell will only ring for the code. Tools: hex, base64, caesar",
	help = "hex -d, base64 -d and caesar <shift> <text> undo the layers. ring <code> rings the bell.",
	tools = { "hex", "base64", "caesar" },
	setup = function(city, S)
		local h, m = secret(S)
		World.set(city, "B2 Clock Tower", "Clue_ClockDisplay", string.format("TOWER TIME\n%02d:%02d", h, m))
	end,
	files = function()
		return {
			["note.txt"] = "Keeper's note: I always shift my notes by the hour on the tower clock. Minutes do not count.",
			["bell.txt"] = P.note("bell", function(_, S)
				local h, _, code = secret(S)
				local inner = C.caesar("RING THE BELL WITH CODE " .. string.upper(code), h)
				return "BELL ROPE TAG (hex):\n" .. C.hexencode(C.b64encode(inner))
			end),
		}
	end,
	answer = {
		cmd = "ring", usage = "ring <code>", need = "bell", needMsg = "Ring with what? Read bell.txt first.",
		check = function(S, _, args)
			local _, _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "BONG. BONG. BONG. The belfry hatch opens. Type ls.",
		fail = "The bell stays silent.",
		lockMsg = "The bells clang wildly! Your ears ring for 30 seconds.",
	},
	prize = { path = "belfry/flag.txt", text = "Carved inside the bell: a flag. Old Town is yours." },
	answers = function(S, uid)
		local h, m, code = secret(S)
		return { string.format("clock %02d:%02d, shift %d, ring %s", h, m, h, code), "flag: " .. S:flag(uid, "B2", "clocktower") }
	end,
})
