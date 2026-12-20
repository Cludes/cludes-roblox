--!strict
-- Classic ciphers and encodings, plus the terminal tools that use them. Pure functions, so they
-- are unit-tested. Levels add the tools they teach to their stations with Cipher.tools({...}).
local Cipher = {}

-- Caesar: shifts letters by k (keeps case, leaves everything else alone).
function Cipher.caesar(text: string, k: number): string
	k = k % 26
	return (string.gsub(text, "%a", function(c)
		local base = (c >= "a" and c <= "z") and 97 or 65
		return string.char((string.byte(c) - base + k) % 26 + base)
	end))
end

function Cipher.rot13(text: string): string
	return Cipher.caesar(text, 13)
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

function Cipher.b64encode(data: string): string
	local out = {}
	for i = 1, #data, 3 do
		local a, b, c = string.byte(data, i, i + 2)
		local n = a * 65536 + (b or 0) * 256 + (c or 0)
		local chars = {}
		for j = 3, 0, -1 do
			local idx = math.floor(n / 64 ^ j) % 64
			table.insert(chars, string.sub(B64, idx + 1, idx + 1))
		end
		if not b then chars[3], chars[4] = "=", "=" elseif not c then chars[4] = "=" end
		table.insert(out, table.concat(chars))
	end
	return table.concat(out)
end

-- Returns nil for text that is not valid base64.
function Cipher.b64decode(text: string): string?
	text = string.gsub(text, "%s", "")
	if #text == 0 or #text % 4 ~= 0 or string.find(text, "[^%w%+/=]") then return nil end
	local out = {}
	for i = 1, #text, 4 do
		local n, pad = 0, 0
		for j = 0, 3 do
			local ch = string.sub(text, i + j, i + j)
			local v
			if ch == "=" then
				pad += 1
				v = 0
			else
				local f = string.find(B64, ch, 1, true)
				if not f or pad > 0 then return nil end
				v = f - 1
			end
			n = n * 64 + v
		end
		local bytes = { math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256 }
		for j = 1, 3 - pad do table.insert(out, string.char(bytes[j])) end
	end
	return table.concat(out)
end

function Cipher.hexencode(data: string): string
	return (string.gsub(data, ".", function(c) return string.format("%02x", string.byte(c)) end))
end

-- Accepts "6869" or "68 69"; nil if not hex.
function Cipher.hexdecode(text: string): string?
	text = string.gsub(text, "%s", "")
	if #text == 0 or #text % 2 ~= 0 or string.find(text, "[^%x]") then return nil end
	return (string.gsub(text, "%x%x", function(h) return string.char(tonumber(h, 16) :: number) end))
end

function Cipher.binencode(data: string): string
	local out = {}
	for i = 1, #data do
		local b = string.byte(data, i)
		local bits = {}
		for j = 7, 0, -1 do table.insert(bits, tostring(math.floor(b / 2 ^ j) % 2)) end
		table.insert(out, table.concat(bits))
	end
	return table.concat(out, " ")
end

-- Groups of 8 bits separated by spaces (or one run of 8n bits); nil if not binary.
function Cipher.bindecode(text: string): string?
	text = string.gsub(text, "%s", "")
	if #text == 0 or #text % 8 ~= 0 or string.find(text, "[^01]") then return nil end
	return (string.gsub(text, string.rep("[01]", 8), function(b) return string.char(tonumber(b, 2) :: number) end))
end

-- A=1 ... Z=26, numbers separated by spaces; nil for anything outside 1-26.
function Cipher.a1z26encode(text: string): string
	local out = {}
	for c in string.gmatch(string.upper(text), "%a") do table.insert(out, tostring(string.byte(c) - 64)) end
	return table.concat(out, " ")
end

function Cipher.a1z26decode(text: string): string?
	local out = {}
	for n in string.gmatch(text, "%S+") do
		local v = tonumber(n)
		if not v or v < 1 or v > 26 or v % 1 ~= 0 then return nil end
		table.insert(out, string.char(64 + v))
	end
	if #out == 0 then return nil end
	return table.concat(out)
end

Cipher.MORSE = {
	A = ".-", B = "-...", C = "-.-.", D = "-..", E = ".", F = "..-.", G = "--.", H = "....", I = "..", J = ".---",
	K = "-.-", L = ".-..", M = "--", N = "-.", O = "---", P = ".--.", Q = "--.-", R = ".-.", S = "...", T = "-",
	U = "..-", V = "...-", W = ".--", X = "-..-", Y = "-.--", Z = "--..",
	["0"] = "-----", ["1"] = ".----", ["2"] = "..---", ["3"] = "...--", ["4"] = "....-", ["5"] = ".....",
	["6"] = "-....", ["7"] = "--...", ["8"] = "---..", ["9"] = "----.",
}
local FROM_MORSE = {}
for k, v in Cipher.MORSE do FROM_MORSE[v] = k end

-- Letters separated by spaces, words by " / ".
function Cipher.morseencode(text: string): string
	local words = {}
	for w in string.gmatch(string.upper(text), "%S+") do
		local letters = {}
		for c in string.gmatch(w, ".") do
			if Cipher.MORSE[c] then table.insert(letters, Cipher.MORSE[c]) end
		end
		table.insert(words, table.concat(letters, " "))
	end
	return table.concat(words, " / ")
end

-- Unknown symbols come out as "?".
function Cipher.morsedecode(text: string): string
	local words = {}
	for w in string.gmatch(text, "[^/]+") do
		local letters = {}
		for sym in string.gmatch(w, "%S+") do table.insert(letters, FROM_MORSE[sym] or "?") end
		table.insert(words, table.concat(letters))
	end
	return table.concat(words, " ")
end

-- Shows bytes a terminal can print; anything else becomes "?".
function Cipher.printable(s: string): string
	return (string.gsub(s, "[^\32-\126]", "?"))
end

-- Terminal tools. Each takes (ctx, args) like any shell command.
local function rest(args: { string }, from: number): string
	return table.concat(args, " ", from)
end

local Tools = {}
Tools.caesar = function(ctx, args)
	local shift, text = args[1], rest(args, 2)
	if not shift or text == "" then
		ctx:say("usage: caesar <shift 1-25> <text> shifts each letter back, caesar all <text> tries every shift")
		return
	end
	if shift == "all" then
		for k = 1, 25 do ctx:say(string.format("%2d: %s", k, Cipher.caesar(text, -k))) end
		return
	end
	local k = tonumber(shift)
	if not k then ctx:say("The shift must be a number (or all).") return end
	ctx:say(Cipher.caesar(text, -k))
end
Tools.rot13 = function(ctx, args)
	local text = rest(args, 1)
	if text == "" then ctx:say("usage: rot13 <text>") return end
	ctx:say(Cipher.rot13(text))
end
local function codec(name: string, enc: (string) -> string, dec: (string) -> string?, sample: string)
	return function(ctx, args)
		local mode, text = args[1], rest(args, 2)
		if (mode ~= "-d" and mode ~= "-e") or text == "" then
			ctx:say(string.format("usage: %s -d <text> to decode, %s -e <text> to encode (e.g. %s -d %s)", name, name, name, sample))
			return
		end
		if mode == "-e" then ctx:say(enc(text)) return end
		local out = dec(text)
		if not out then ctx:say(name .. ": that is not valid " .. name .. ".") return end
		ctx:say(Cipher.printable(out))
	end
end
Tools.base64 = codec("base64", Cipher.b64encode, Cipher.b64decode, "aGk=")
Tools.hex = codec("hex", Cipher.hexencode, Cipher.hexdecode, "6869")
Tools.bin = codec("bin", Cipher.binencode, Cipher.bindecode, "01101000")
Tools.a1z26 = codec("a1z26", Cipher.a1z26encode, Cipher.a1z26decode, "8 9")
Tools.morse = codec("morse", Cipher.morseencode, function(s) return Cipher.morsedecode(s) end, ".... ..")

-- Picks tools by name into a commands table (adds them to `into` when given).
function Cipher.tools(names: { string }, into: { [string]: any }?): { [string]: any }
	local t = into or {}
	for _, n in names do t[n] = Tools[n] end
	return t
end

return Cipher
