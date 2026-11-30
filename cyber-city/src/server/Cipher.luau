-- Cipher: the encoding tools players use in the terminal (and the level data uses to hide messages).
local C = {}
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

function C.b64enc(s)
	local out = {}
	for i = 1, #s, 3 do
		local a, b, c = s:byte(i, i + 2)
		local n = a * 65536 + (b or 0) * 256 + (c or 0)
		for k = 3, 0, -1 do
			local idx = math.floor(n / 64 ^ k) % 64
			table.insert(out, B64:sub(idx + 1, idx + 1))
		end
		if not c then out[#out] = "=" end
		if not b then out[#out - 1] = "=" end
	end
	return table.concat(out)
end

function C.b64dec(s)
	s = s:gsub("[^%w%+/]", "")
	local out = {}
	for i = 1, #s, 4 do
		local n, count = 0, 0
		for k = 0, 3 do
			local ch = s:sub(i + k, i + k)
			local idx = ch ~= "" and B64:find(ch, 1, true)
			n = n * 64 + (idx and idx - 1 or 0)
			if idx then count += 1 end
		end
		local bytes = { math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256 }
		for k = 1, count - 1 do
			-- a typo usually decodes to unprintable bytes: show them as ? so the mistake is visible
			local c = bytes[k]
			table.insert(out, (c == 10 or (c >= 32 and c <= 126)) and string.char(c) or "?")
		end
	end
	return table.concat(out)
end

function C.caesar(s, n)
	return (s:gsub("%a", function(ch)
		local base = ch:match("%l") and 97 or 65
		return string.char((ch:byte() - base + n) % 26 + base)
	end))
end

function C.rot13(s) return C.caesar(s, 13) end

function C.hexenc(s)
	return (s:gsub(".", function(c) return string.format("%02x", c:byte()) end))
end

-- FNV-1a: a small one-way hash (32-bit, shown as 8 hex characters)
function C.hash(s)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, s:byte(i))
		h = (h * 403 + bit32.lshift(h, 24)) % 4294967296
	end
	return string.format("%08x", h)
end

function C.hexdec(s)
	s = s:gsub("[^%x]", "")
	return (s:gsub("%x%x", function(h) return string.char(tonumber(h, 16)) end))
end

-- binary: 8-bit groups separated by spaces
function C.binenc(s)
	local out = {}
	for i = 1, #s do
		local b, bits = s:byte(i), {}
		for k = 7, 0, -1 do table.insert(bits, bit32.extract(b, k)) end
		table.insert(out, table.concat(bits))
	end
	return table.concat(out, " ")
end
function C.bindec(s)
	local bits = s:gsub("[^01]", "")
	return (bits:gsub("[01][01][01][01][01][01][01][01]", function(g) return string.char(tonumber(g, 2)) end))
end

-- Vigenere: shift each letter by the matching letter of the key (a = 0); decrypt shifts back
function C.vigenere(s, key, decrypt)
	key = key:lower():gsub("%A", "")
	if #key == 0 then return s end
	local i = 0
	return (s:gsub("%a", function(ch)
		local base = ch:match("%l") and 97 or 65
		i += 1
		local k = key:byte((i - 1) % #key + 1) - 97
		if decrypt then k = -k end
		return string.char((ch:byte() - base + k) % 26 + base)
	end))
end

return C
