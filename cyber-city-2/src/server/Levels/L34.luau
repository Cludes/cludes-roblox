-- Level 34: XOR Exchange (Crypto Heights, week 11). A repeating-key XOR message; knowing how trade
-- messages start (known plaintext) reveals the key.
local P = require(script.Parent.Parent.Puzzle)
local K = require(script.Parent.Parent.CryptoKit)
local C = require(script.Parent.Parent.Cipher)
local Secrets = require(script.Parent.Parent.Secrets)

local KEYS = { "pin", "zap", "oak", "fizz", "byte", "volt", "neon", "glint" }
local function secret(S)
	return S:pick(0, "l34key", KEYS), S:pick(0, "l34word", Secrets.Words)
end

local tools = K.tools()
return P.level({
	id = "34", slug = "xor", title = "XOR Exchange", week = 11,
	objective = "Use known plaintext to recover a repeating XOR key.",
	briefing = "The exchange XORs its messages with a short repeating key. Every trade message starts the same way.",
	lesson = "XOR with a short repeating key is weak: if you know part of the message, XOR it with the ciphertext and the key falls out. Keys must be long, random and never reused.",
	hints = {
		"cat ledger.txt shows the encrypted message as hex. The poster says every message starts with TRADE.",
		"xor <hex> TRADE: only the first five characters of the text count. They are the key repeating (pinpi means the key is pin).",
		"xor <hex> <key> decrypts the whole message. Then: settle <code>",
	},
	station = "ticker", user = "trader",
	banner = "XOR EXCHANGE  |  trading desk\nThe intercepted message is in ledger.txt. Tools: xor",
	help = "xor <hex> <key text> XORs with a repeating key (it shows text and hex). settle <code> settles the trade.",
	commands = { xor = tools.xor },
	files = function()
		return {
			["ledger.txt"] = P.note("ledger", function(_, S)
				local k, w = secret(S)
				return "Intercepted (hex):\n" .. C.hexencode(K.xor("TRADE CODE " .. string.upper(w) .. " CONFIRMED", k))
			end),
		}
	end,
	answer = {
		cmd = "settle", usage = "settle <code>", need = "ledger", needMsg = "Read the ledger first.",
		check = function(S, _, args)
			local _, w = secret(S)
			return string.lower(args[1]) == w
		end,
		ok = "Trade settled. The vault ticker prints a slip. Type ls.",
		fail = "No trade with that code.",
	},
	prize = { path = "slip/flag.txt", text = "Trade slip, amount: one flag." },
	answers = function(S, uid)
		local k, w = secret(S)
		return { "key " .. k .. ", settle " .. w, "flag: " .. S:flag(uid, "34", "xor") }
	end,
})
