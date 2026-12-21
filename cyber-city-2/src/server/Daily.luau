--!strict
-- The daily mission: one short decoding job per player per day (UTC), typed at any terminal with
-- `daily`. The answer is an invented word plus two digits, so it cannot be guessed. Solving it on
-- consecutive days builds a streak that raises the reward. Same puzzle on every server all day,
-- so rejoining does not reroll it.
local Cipher = require(script.Parent.Cipher)
local Secrets = require(script.Parent.Secrets)

local Daily = {}

Daily.BASE_XP = 100
Daily.STREAK_XP = 25 -- extra per day of streak, up to MAX_BONUS_DAYS
Daily.MAX_BONUS_DAYS = 6

local rng = Secrets.new("cc2-daily")

function Daily.day(now: number): number
	return math.floor(now / 86400)
end

local KINDS = {
	{ name = "caesar", tip = "Caesar shift: each letter moved %d places forward in the alphabet. Move them back. Numbers are not shifted." },
	{ name = "base64", tip = "Base64: computers use it to send any data as plain letters. Try the decode tools in Crypto Heights, or work it out by hand." },
	{ name = "hex", tip = "Hex: each pair of digits is one character's code in base 16 (61 is a, 30 is 0)." },
	{ name = "binary", tip = "Binary: each group of 8 bits is one character's code (01100001 is a)." },
	{ name = "reverse", tip = "Mirror writing: read it backwards." },
}

-- Returns the scrambled text, the tip and the answer for (uid, day).
function Daily.puzzle(uid: number, day: number): (string, string, string)
	local key = "d" .. tostring(day)
	local answer = rng:pick(uid, key .. "w", Secrets.Words) .. rng:digits(uid, key .. "n", 2)
	local kind = KINDS[rng:int(uid, key .. "k", 1, #KINDS)]
	if kind.name == "caesar" then
		local k = rng:int(uid, key .. "s", 3, 23)
		return Cipher.caesar(answer, k), string.format(kind.tip, k), answer
	elseif kind.name == "base64" then
		return Cipher.b64encode(answer), kind.tip, answer
	elseif kind.name == "hex" then
		return Cipher.hexencode(answer), kind.tip, answer
	elseif kind.name == "binary" then
		return Cipher.binencode(answer), kind.tip, answer
	end
	return string.reverse(answer), kind.tip, answer
end

-- The streak as it stands today: it lapses once a whole day is missed.
function Daily.streak(d: any, day: number): number
	if d.daily == day or d.daily == day - 1 then return d.streak or 0 end
	return 0
end

-- Checks an answer. Returns the lines to show; pays XP and moves the streak on a first solve.
function Daily.claim(d: any, uid: number, day: number, guess: string): { string }
	if d.daily == day then
		return { string.format("Today's daily is done. Streak: %d day%s. Come back tomorrow.", d.streak or 1, (d.streak or 1) == 1 and "" or "s") }
	end
	local _, _, answer = Daily.puzzle(uid, day)
	if string.lower(guess) ~= answer then
		return { "Not quite. Type  daily  to see the puzzle again." }
	end
	local streak = Daily.streak(d, day) + 1
	local xp = Daily.BASE_XP + Daily.STREAK_XP * (math.min(streak, Daily.MAX_BONUS_DAYS + 1) - 1)
	d.daily = day
	d.streak = streak
	d.xp += xp
	return {
		string.format("DAILY MISSION COMPLETE  +%d XP", xp),
		string.format("Streak: %d day%s.%s", streak, streak == 1 and "" or "s", streak <= Daily.MAX_BONUS_DAYS and " Tomorrow pays more." or " Top reward reached."),
	}
end

return Daily
