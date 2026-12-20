-- Level 4: Lockout Gym (Downtown, week 4). Brute force against a lockout, and why patterns help.
-- Clues (per server): the whiteboard gives the members' PIN rule (four different digits that add
-- up to a number); the terminal holds the coach's list of possible PINs. Exactly one fits.
-- Trying PINs blindly (or with bruteforce) hits the lockout after 5 wrong tries.
local World = require(script.Parent.Parent.World)

local L = {
	id = "4",
	slug = "lockout",
	title = "Lockout Gym",
	week = 4,
	objective = "See why lockouts stop brute force, then narrow the guesses with a clue instead.",
	briefing = "The coach forgot their locker PIN. Their notebook lists the PINs they might have used. The locker jams after 5 wrong tries.",
	lesson = "Lockouts and rate limits make brute force too slow. Attackers fight back by shrinking the list with what they know about you, so PINs and passwords should not follow a pattern.",
	hints = {
		"cat pins.txt shows the possible PINs. Guessing them all will jam the locker.",
		"The whiteboard on the wall says how gym members choose their PINs. Only one PIN on the list follows that rule.",
		"Find the PIN with four different digits that add up to the whiteboard's number, then: unlock <pin>",
	},
}

-- Builds the per-server list: one PIN that fits the rule and 29 that do not.
local function pins(S)
	local target = S:int(0, "l4target", 14, 24)
	local answer
	local i = 0
	while not answer do
		local n = S:word32(0, "l4ans", i) % 10000
		local s = string.format("%04d", n)
		local a, b, c, d = string.byte(s, 1, 4)
		local digits = { a - 48, b - 48, c - 48, d - 48 }
		local seen, sum, distinct = {}, 0, true
		for _, x in digits do
			if seen[x] then distinct = false end
			seen[x] = true
			sum += x
		end
		if distinct and sum == target then answer = s end
		i += 1
	end
	local list = { answer }
	i = 0
	while #list < 30 do
		local s = string.format("%04d", S:word32(0, "l4decoy", i) % 10000)
		i += 1
		local seen, sum, distinct = {}, 0, true
		for k = 1, 4 do
			local x = string.byte(s, k) - 48
			if seen[x] then distinct = false end
			seen[x] = true
			sum += x
		end
		-- Decoys are random PINs that break the rule.
		if not (distinct and sum == target) and not table.find(list, s) then table.insert(list, s) end
	end
	-- Shuffle deterministically so the answer is not always first.
	for k = #list, 2, -1 do
		local j = S:word32(0, "l4shuffle", k) % k + 1
		list[k], list[j] = list[j], list[k]
	end
	return list, answer, target
end

function L.setup(city, S)
	local _, _, target = pins(S)
	World.set(city, "L04 Lockout Gym", "Clue_Whiteboard", "GYM LOCKER RULES\nChoose your own 4-digit PIN.\nHouse rule: four DIFFERENT digits\nthat add up to " .. target .. ".")
end

local function wrong(ctx)
	local s = ctx.sess.strikes
	s[ctx.station] = (s[ctx.station] or 0) + 1
	if s[ctx.station] >= 5 then
		-- Each jam lasts twice as long as the one before (60 s, 120 s, 240 s ... up to 15 minutes).
		s[ctx.station] = 0
		local jams = (s[ctx.station .. "#jams"] or 0) + 1
		s[ctx.station .. "#jams"] = jams
		local seconds = math.min(60 * 2 ^ (jams - 1), 900)
		ctx.shell:lock(ctx.player, ctx.station, seconds)
		ctx:say(string.format("ALARM! 5 wrong PINs: the locker is jammed for %d seconds, and every jam doubles. This is a lockout: it is why guessing every PIN does not work.", seconds))
		return true
	end
	ctx:say(string.format("Wrong PIN (%d of 5 before the locker jams).", s[ctx.station]))
	return false
end

L.stations = {
	locker = {
		user = "member",
		banner = "LOCKER 07  |  coach's locker\nKeypad: unlock <pin>\nThe coach's notebook is in pins.txt",
		help = "unlock <pin> tries a PIN. bruteforce pins.txt tries every PIN on the list in order.",
		fs = function(ctx)
			local list = pins(ctx.shell.deps.Secrets)
			local rows = {}
			for k = 1, #list, 10 do
				table.insert(rows, table.concat(list, "  ", k, math.min(k + 9, #list)))
			end
			local files = { ["pins.txt"] = "Coach's notebook: PINs I might have used\n" .. table.concat(rows, "\n") }
			if ctx:has("unlock") then
				files["locker"] = {
					["trophy.txt"] = {
						read = function(c)
							if not c:need("unlock", "ACCESS DENIED: the locker is shut.") then return nil end
							c:reveal()
							return "Inside: a towel, a protein bar and a trophy with a flag engraved on it."
						end,
					},
				}
			end
			return files
		end,
		commands = {
			unlock = function(ctx, args)
				if ctx:has("unlock") then ctx:say("Already open. Try ls.") return end
				local _, answer = pins(ctx.shell.deps.Secrets)
				if not args[1] then ctx:say("usage: unlock <pin>") return end
				if args[1] == answer then
					ctx.sess.strikes[ctx.station] = 0
					ctx:done("unlock")
					ctx:say("CLICK. The locker opens. Type ls.")
				else
					wrong(ctx)
				end
			end,
			bruteforce = function(ctx, _args)
				if ctx:has("unlock") then ctx:say("Already open. Try ls.") return end
				local list, answer = pins(ctx.shell.deps.Secrets)
				ctx:say("Trying every PIN in pins.txt, in order...")
				for _, pin in list do
					ctx:say("  try " .. pin)
					if pin == answer then
						-- Only reachable if the answer comes before 5 wrong ones; the lockout usually wins.
						ctx.sess.strikes[ctx.station] = 0
						ctx:done("unlock")
						ctx:say("CLICK. Lucky: it opened. Type ls.")
						return
					end
					if wrong(ctx) then return end
				end
			end,
		},
	},
}

function L.answers(S, uid)
	local list, answer, target = pins(S)
	return { "rule: different digits, sum " .. target .. "; PIN " .. answer .. " (list: " .. table.concat(list, " ") .. ")", "flag: " .. S:flag(uid, "4", "lockout") }
end

return L
