-- Boss 7: Cipher Spire (Crypto Heights, week 11). Two messages were encrypted with the same XOR key.
-- One message is public (the status board on the wall); XOR it with its ciphertext to get the key,
-- then decrypt the other. Key reuse breaks even a strong-looking cipher.
local P = require(script.Parent.Parent.Puzzle)
local K = require(script.Parent.Parent.CryptoKit)
local C = require(script.Parent.Parent.Cipher)
local Secrets = require(script.Parent.Parent.Secrets)
local World = require(script.Parent.Parent.World)

local PUBLIC = "SPIRE STATUS: ALL SYSTEMS NORMAL"
local function secret(S)
	local letters = {}
	for i = 1, 8 do letters[i] = string.char(97 + S:word32(0, "b7k", i) % 26) end
	return table.concat(letters), S:pick(0, "b7word", Secrets.Words)
end

local tools = K.tools()
return P.level({
	id = "B7", slug = "cipherspire", title = "Cipher Spire", week = 11,
	objective = "Break a reused key: known plaintext from one message decrypts another.",
	briefing = "The Spire encrypted two messages with the same key. One of them is shown on the public status board. That is all you need.",
	lesson = "Never reuse a key stream. If two messages share one, a single known message gives away the key for every other message. This mistake has broken real-world encryption more than once.",
	hints = {
		"cat intercept1.hex and intercept2.hex. The status board on the wall shows what message 1 says.",
		"xor <intercept1 hex> <the status board text> gives the key, repeating. Take one copy of it.",
		"xor <intercept2 hex> <key> decrypts message 2. Then: crown <code>",
	},
	station = "spire", user = "cryptographer",
	banner = "CIPHER SPIRE  |  signals room\nTwo intercepts are here. Tools: xor, hash, vigenere, freq",
	help = "xor <hex> <key> XORs with a repeating key. crown <code> claims the spire.",
	commands = { xor = tools.xor, hash = tools.hash, vigenere = tools.vigenere, freq = tools.freq },
	setup = function(city)
		World.set(city, "B7 Cipher Spire", "Clue_Sign", "PUBLIC STATUS BOARD\nmessage 1 (broadcast):\n" .. PUBLIC)
	end,
	files = function(_, S)
		local key, w = secret(S)
		return {
			["intercept1.hex"] = C.hexencode(K.xor(PUBLIC, key)),
			["intercept2.hex"] = P.note("intercept", function()
				return C.hexencode(K.xor("SPIRE CODE IS " .. string.upper(w) .. " GUARD IT", key))
			end),
		}
	end,
	answer = {
		cmd = "crown", usage = "crown <code>", need = "intercept", needMsg = "You have not read the second intercept.",
		check = function(S, _, args)
			local _, w = secret(S)
			return string.lower(args[1]) == w
		end,
		ok = "The Cipher Spire crowns you. Its lights turn your colour. Type ls.",
		fail = "The spire rejects that code.",
	},
	prize = { path = "crown/flag.txt", text = "Engraved inside the spire's crown: a flag. Crypto Heights is yours." },
	answers = function(S, uid)
		local key, w = secret(S)
		return { "key " .. key .. ", crown " .. w, "flag: " .. S:flag(uid, "B7", "cipherspire") }
	end,
})
