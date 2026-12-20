--!strict
-- Cryptography for Crypto Heights: a (weak, fast) hash, substitution helpers, Vigenere, repeating-key
-- XOR and tiny-number RSA, plus the terminal tools that use them. Pure functions, unit-tested.
local Secrets = require(script.Parent.Secrets)
local Cipher = require(script.Parent.Cipher)

local CryptoKit = {}

-- FNV-1a as 8 hex digits: a real hash, but fast and unsalted, exactly what not to store passwords with.
function CryptoKit.hash(text: string): string
	return string.format("%08x", Secrets.fnv(text))
end

-- Vigenere over letters; dir = 1 to encrypt, -1 to decrypt. Non-letters pass through and do not
-- use up key letters.
function CryptoKit.vigenere(text: string, key: string, dir: number): string
	key = string.lower((string.gsub(key, "%A", "")))
	if #key == 0 then return text end
	local i = 0
	return (string.gsub(text, "%a", function(c)
		local k = string.byte(key, i % #key + 1) - 97
		i += 1
		return Cipher.caesar(c, dir * k)
	end))
end

-- Repeating-key XOR of two byte strings.
function CryptoKit.xor(data: string, key: string): string
	if #key == 0 then return data end
	local out = table.create(#data)
	for i = 1, #data do
		out[i] = string.char(bit32.bxor(string.byte(data, i), string.byte(key, (i - 1) % #key + 1)))
	end
	return table.concat(out)
end

-- Number theory for tiny RSA (numbers below 10^7, so products stay exact in a double).
function CryptoKit.factor(n: number): { number }
	local out = {}
	local d = 2
	while d * d <= n do
		while n % d == 0 do
			table.insert(out, d)
			n = n // d
		end
		d += 1
	end
	if n > 1 then table.insert(out, n) end
	return out
end

function CryptoKit.modinv(a: number, m: number): number?
	-- Extended Euclid on (a, m).
	local r0, r1 = a, m
	local s0, s1 = 1, 0
	while r1 ~= 0 do
		local q = r0 // r1
		r0, r1 = r1, r0 - q * r1
		s0, s1 = s1, s0 - q * s1
	end
	if r0 ~= 1 then return nil end
	return s0 % m
end

function CryptoKit.powmod(b: number, e: number, m: number): number
	local result = 1
	b = b % m
	while e > 0 do
		if e % 2 == 1 then result = (result * b) % m end
		b = (b * b) % m
		e = e // 2
	end
	return result
end

local function rest(args: { string }, from: number): string
	return table.concat(args, " ", from)
end

-- Tools. Each level picks the ones it teaches. Some levels pass hooks (on.crack and so on).
function CryptoKit.tools(hooks: { [string]: any }?)
	local on = hooks or {}
	return {
		hash = function(ctx, args)
			local text = rest(args, 1)
			if text == "" then ctx:say("usage: hash <text>   (prints its FNV-1a hash)") return end
			ctx:say(CryptoKit.hash(text))
		end,
		hashcrack = function(ctx, args)
			local target, listName = args[1], args[2]
			local lists = on.wordlists and on.wordlists(ctx) or {}
			local list = listName and lists[string.match(listName, "([^/]+)$") or ""]
			if not target or not list then ctx:say("usage: hashcrack <hash> <wordlist>   (ls wordlists)") return end
			ctx:say("Hashing " .. #list .. " words and comparing...")
			for _, w in list do
				if CryptoKit.hash(w) == string.lower(target) then
					ctx:say("MATCH: " .. target .. " = " .. w)
					if on.crack then on.crack(ctx, w) end
					return
				end
			end
			ctx:say("No word in that list has that hash.")
		end,
		freq = function(ctx, args)
			local text = string.upper(rest(args, 1))
			if text == "" then ctx:say("usage: freq <text>   (counts each letter, most common first)") return end
			local counts = {}
			for c in string.gmatch(text, "%u") do counts[c] = (counts[c] or 0) + 1 end
			local list = {}
			for c, n in counts do table.insert(list, { c, n }) end
			table.sort(list, function(a, b) return a[2] > b[2] or (a[2] == b[2] and a[1] < b[1]) end)
			local parts = {}
			for _, e in list do table.insert(parts, e[1] .. "=" .. e[2]) end
			ctx:say(table.concat(parts, "  "))
			ctx:say("(In English the most common letters are E T A O I N S H R.)")
		end,
		subst = function(ctx, args)
			-- subst <CIPHERLETTERS>=<plainletters> <text>: replaces known letters, shows unknown ones as _
			local map, text = args[1], rest(args, 2)
			local from, to = string.match(map or "", "^(%a+)=(%a+)$")
			if not from or #from ~= #to or text == "" then
				ctx:say("usage: subst <CIPHER>=<plain> <text>   e.g. subst QWE=the <text>   (letters you know, in order)")
				return
			end
			from, to = string.upper(from), string.lower(to)
			local m = {}
			for i = 1, #from do m[string.sub(from, i, i)] = string.sub(to, i, i) end
			ctx:say((string.gsub(string.upper(text), "%u", function(c) return m[c] or "_" end)))
		end,
		vigenere = function(ctx, args)
			local mode, key, text = args[1], args[2], rest(args, 3)
			if (mode ~= "-d" and mode ~= "-e") or not key or text == "" then
				ctx:say("usage: vigenere -d <key> <text> to decrypt, vigenere -e <key> <text> to encrypt")
				return
			end
			ctx:say(CryptoKit.vigenere(text, key, mode == "-d" and -1 or 1))
			if on.vigenere then on.vigenere(ctx, key, text, mode) end
		end,
		xor = function(ctx, args)
			local hexData, key = args[1], rest(args, 2)
			local data = hexData and Cipher.hexdecode(hexData)
			if not data or key == "" then ctx:say("usage: xor <data as hex> <key as text>   (the key repeats)") return end
			local out = CryptoKit.xor(data, key)
			ctx:say("text: " .. Cipher.printable(out))
			ctx:say("hex:  " .. Cipher.hexencode(out))
			if on.xor then on.xor(ctx, out) end
		end,
		factor = function(ctx, args)
			local n = tonumber(args[1] or "")
			if not n or n < 2 or n > 1e7 or n % 1 ~= 0 then ctx:say("usage: factor <whole number up to 10000000>") return end
			ctx:say(args[1] .. " = " .. table.concat(CryptoKit.factor(n), " x "))
		end,
		modinv = function(ctx, args)
			local a, m = tonumber(args[1] or ""), tonumber(args[2] or "")
			if not a or not m or m < 2 or m > 1e7 then ctx:say("usage: modinv <a> <m>   (finds d with a x d = 1 mod m)") return end
			local d = CryptoKit.modinv(a, m)
			ctx:say(d and tostring(d) or "No inverse: a and m share a factor.")
		end,
		powmod = function(ctx, args)
			local b, e, m = tonumber(args[1] or ""), tonumber(args[2] or ""), tonumber(args[3] or "")
			if not b or not e or not m or m < 2 or m > 1e7 or e < 0 then ctx:say("usage: powmod <base> <exponent> <modulus>   (base^exponent mod modulus)") return end
			local r = CryptoKit.powmod(b, e, m)
			ctx:say(tostring(r))
			if on.powmod then on.powmod(ctx, b, e, m, r) end
		end,
	}
end

return CryptoKit
