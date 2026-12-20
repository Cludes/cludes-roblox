-- Level 35: RSA Rooftop (Crypto Heights, week 11). RSA with tiny primes: factor n, compute the
-- private key, decrypt.
local P = require(script.Parent.Parent.Puzzle)
local K = require(script.Parent.Parent.CryptoKit)

-- Primes where p - 1 is not a multiple of 17, so e = 17 always works.
local PRIMES = { 101, 107, 109, 113, 127, 131, 139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199 }
local E = 17
local function secret(S)
	local i = S:int(0, "l35p", 1, #PRIMES)
	local j = (i + S:int(0, "l35q", 1, #PRIMES - 1) - 1) % #PRIMES + 1
	local p, q = PRIMES[i], PRIMES[j]
	local n = p * q
	local m = S:int(0, "l35m", 1000, 9999)
	return p, q, n, m, K.powmod(m, E, n)
end

local tools = K.tools()
return P.level({
	id = "35", slug = "rsa", title = "RSA Rooftop", week = 11,
	objective = "Break RSA that uses tiny primes: factor, find the private key, decrypt.",
	briefing = "The rooftop's door code was sent with RSA, but the primes are tiny. Factor the public key and decrypt the code.",
	lesson = "RSA is safe only because multiplying two huge primes is easy and factoring the result is impossibly slow. With small primes, anyone can factor n and rebuild the private key.",
	hints = {
		"cat public.key and cat message.enc. n = p x q; factor n finds p and q.",
		"phi = (p - 1) x (q - 1) (calc). The private key is d = modinv e phi.",
		"m = powmod c d n is the door code. Then: unlock <code>",
	},
	station = "roof", user = "climber",
	banner = "RSA ROOFTOP  |  door panel\nThe public key and the message are here. Tools: factor, calc, modinv, powmod",
	help = "factor <n>, calc <expression>, modinv <e> <phi>, powmod <base> <exp> <mod>. unlock <code> opens the roof door.",
	commands = (function()
		local rev = require(script.Parent.Parent.RevEng).tools(function() return {} end)
		return { factor = tools.factor, modinv = tools.modinv, powmod = tools.powmod, calc = rev.calc }
	end)(),
	files = function(_, S)
		local _, _, n = secret(S)
		return {
			["public.key"] = "RSA public key\nn = " .. n .. "\ne = " .. E,
			["message.enc"] = P.note("msg", function(_, S2)
				local _, _, _, _, c = secret(S2)
				return "Encrypted door code\nc = " .. c
			end),
		}
	end,
	answer = {
		cmd = "unlock", usage = "unlock <code>", need = "msg", needMsg = "Read the encrypted message first.",
		check = function(S, _, args)
			local _, _, _, m = secret(S)
			return tonumber(args[1]) == m
		end,
		ok = "The roof door unlocks. Wind and neon. Type ls.",
		fail = "Wrong door code.",
	},
	prize = { path = "roof/flag.txt", text = "On the rooftop helipad, painted huge: a flag." },
	answers = function(S, uid)
		local p, q, n, m, c = secret(S)
		return { string.format("n=%d=%dx%d, c=%d, code %d", n, p, q, c, m), "flag: " .. S:flag(uid, "35", "rsa") }
	end,
})
