-- Level 33: Vigenere Villa (Crypto Heights, week 11). A letter encrypted with Vigenere; the key is
-- the name on the portrait in the hall.
local P = require(script.Parent.Parent.Puzzle)
local K = require(script.Parent.Parent.CryptoKit)
local World = require(script.Parent.Parent.World)
local Secrets = require(script.Parent.Parent.Secrets)

local NAMES = { "Beatrix", "Cornelius", "Delphine", "Evander", "Florentine", "Gideon", "Henrietta", "Ignatius" }
local function secret(S)
	return S:pick(0, "l33name", NAMES), S:pick(0, "l33word", Secrets.Words)
end

local tools = K.tools()
return P.level({
	id = "33", slug = "vigenere", title = "Vigenere Villa", week = 11,
	objective = "Decrypt a Vigenere cipher with a key found in the world.",
	briefing = "The villa's letter is written in Vigenere. The owner always uses the family founder's name as the key.",
	lesson = "Vigenere uses a keyword so each letter shifts by a different amount. It is much stronger than Caesar, but a key taken from the house's own decorations is no secret.",
	hints = {
		"cat letter.txt. The note says the key is the founder's name.",
		"The founder's portrait hangs on the wall with the name on it.",
		"vigenere -d <name> <the letter text>, then: enter <code>",
	},
	station = "study", user = "guest",
	banner = "VIGENERE VILLA  |  study desk\nA letter waits in letter.txt. Tools: vigenere",
	help = "vigenere -d <key> <text> decrypts. enter <code> opens the study safe.",
	commands = { vigenere = tools.vigenere },
	setup = function(city, S)
		local name = secret(S)
		World.set(city, "L33 Vigenere Villa", "Clue_Sign", "PORTRAIT\n" .. name .. "\nfounder of the villa")
	end,
	files = function()
		return {
			["letter.txt"] = P.note("letter", function(_, S)
				local name, w = secret(S)
				return "To whoever finds this: the key is our founder's name.\n" .. K.vigenere("THE VILLA CODE IS " .. string.upper(w), name, 1)
			end),
		}
	end,
	answer = {
		cmd = "enter", usage = "enter <code>", need = "letter", needMsg = "Read the letter first.",
		check = function(S, _, args)
			local _, w = secret(S)
			return string.lower(args[1]) == w
		end,
		ok = "The study safe clicks open. Type ls.",
		fail = "The safe stays shut.",
	},
	prize = { path = "safe/flag.txt", text = "In the villa safe: a flag in an envelope." },
	answers = function(S, uid)
		local name, w = secret(S)
		return { "key " .. name .. ", enter " .. w, "flag: " .. S:flag(uid, "33", "vigenere") }
	end,
})
