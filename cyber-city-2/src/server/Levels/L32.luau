-- Level 32: Substitution Salon (Crypto Heights, week 11). A memo in a random substitution cipher;
-- frequency analysis and a known opening (the crib on the poster) break it.
local P = require(script.Parent.Parent.Puzzle)

local WORDS = { "strange", "granite", "stingers", "earnest", "daring", "tigers", "gardens", "heading", "ancestor", "dragons" }
local CRIB = "GREETINGS AGENT THE SECRET WORD IS "

-- A per-server permutation of the alphabet.
local function key(S)
	local letters = {}
	for i = 0, 25 do letters[i + 1] = string.char(65 + i) end
	for i = 26, 2, -1 do
		local j = S:word32(0, "l32perm", i) % i + 1
		letters[i], letters[j] = letters[j], letters[i]
	end
	local map = {}
	for i = 0, 25 do map[string.char(65 + i)] = letters[i + 1] end
	return map
end
local function word(S)
	return S:pick(0, "l32word", WORDS)
end
local function encrypt(S, text: string): string
	local map = key(S)
	return (string.gsub(string.upper(text), "%u", function(c) return map[c] end))
end

return P.level({
	id = "32", slug = "substitution", title = "Substitution Salon", week = 11,
	objective = "Break a substitution cipher with frequency analysis and a known opening.",
	briefing = "The salon's memo swaps every letter for another. The poster says how every memo begins.",
	lesson = "A substitution cipher hides letters but not their patterns: frequencies and known words give it away. Modern ciphers are designed so the output shows no patterns at all.",
	hints = {
		"cat memo.txt. The poster on the wall says every memo starts with GREETINGS AGENT THE SECRET WORD IS.",
		"Line the memo up with that opening: each memo letter stands for the letter under it. subst <MEMOLETTERS>=<plainletters> <memo> fills them in.",
		"All the letters of the secret word appear in the opening, so the mapping covers it. Then: style <word>",
	},
	station = "chair", user = "client",
	banner = "SUBSTITUTION SALON  |  appointment book\nToday's memo is memo.txt. Tools: freq, subst",
	help = "freq <text> counts letters. subst <CIPHER>=<plain> <text> applies the letters you know. style <word> books the secret style.",
	commands = (function()
		local t = require(script.Parent.Parent.CryptoKit).tools()
		return { freq = t.freq, subst = t.subst }
	end)(),
	files = function()
		return { ["memo.txt"] = P.note("memo", function(_, S) return encrypt(S, CRIB .. word(S)) end) }
	end,
	answer = {
		cmd = "style", usage = "style <word>", need = "memo", needMsg = "Read the memo first.",
		check = function(S, _, args) return string.lower(args[1]) == word(S) end,
		ok = "The stylist nods. The back room opens. Type ls.",
		fail = "No style by that name.",
	},
	prize = { path = "backroom/flag.txt", text = "Pinned to the mirror: a flag." },
	answers = function(S, uid)
		return { "style " .. word(S), "flag: " .. S:flag(uid, "32", "substitution") }
	end,
})
