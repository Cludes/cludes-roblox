-- Level 39: Binary Search Bank (Vault District, week 10). The vault picks a number from 1 to
-- 1,000,000 and allows 20 guesses, answering higher or lower. Halving the range every guess always
-- wins in 20; guessing at random almost never does.
local P = require(script.Parent.Parent.Puzzle)

local TOP, GUESSES = 1000000, 20

-- A new number for every round, different for every player.
local function target(S, uid: number, round: number): number
	return S:int(uid, "l39n" .. round, 1, TOP)
end

-- Guesses used are kept with the strike counts, which survive leaving and rejoining the server,
-- so a rejoin neither restores guesses nor brings back an old number.
local function guess(ctx, args)
	local key = ctx.station .. "#guesses"
	local used = ctx.sess.strikes[key] or 0
	local round, left = used // GUESSES + 1, GUESSES - used % GUESSES
	if ctx:has("win") then ctx:say("You already cracked it. Type withdraw.") return end
	local n = tonumber(args[1] or "")
	if not n or n % 1 ~= 0 or n < 1 or n > TOP then
		ctx:say(string.format("usage: guess <whole number from 1 to %d>", TOP))
		return
	end
	local t = target(ctx.shell.deps.Secrets, ctx.uid, round)
	ctx.sess.strikes[key] = used + 1
	left -= 1
	if n == t then
		ctx:done("win")
		ctx:say(string.format("CORRECT with %d guesses to spare. The vault unlocks. Type withdraw.", left))
		return
	end
	if left <= 0 then
		ctx:say(string.format("%s. Out of guesses: the vault picks a NEW number. You have %d guesses again.", n < t and "HIGHER" or "LOWER", GUESSES))
		return
	end
	ctx:say(string.format("%s   (%d guesses left)", n < t and "HIGHER" or "LOWER", left))
end

return P.level({
	id = "39", slug = "binarysearch", title = "Binary Search Bank", week = 10,
	objective = "Find a number from 1 to 1,000,000 in 20 guesses with binary search.",
	briefing = "The bank's vault thinks of a number up to a million and gives you 20 guesses. It says higher or lower each time.",
	lesson = "Binary search halves what is left with every guess, so a million possibilities take only 20 guesses (2 to the 20 is over a million). The same idea finds bugs, searches sorted data and cracks leaky checks one step at a time.",
	hints = {
		"cat rules.txt. Each guess says HIGHER or LOWER.",
		"Always guess the middle of what is left: start at 500000. If it says HIGHER, the number is between 500001 and 1000000.",
		"Keep a low and a high, guess (low + high) / 2 rounded down each time (calc helps), and you always win within 20. Then: withdraw",
	},
	station = "teller", user = "customer",
	banner = "BINARY SEARCH BANK  |  vault teller\nRead rules.txt. Tools: guess, calc",
	help = "guess <n> guesses the vault number. calc <expression> does arithmetic. withdraw opens the vault once you have guessed it.",
	commands = (function()
		local rev = require(script.Parent.Parent.RevEng).tools(function() return {} end)
		return { guess = guess, calc = rev.calc }
	end)(),
	files = function()
		return {
			["rules.txt"] = string.format("BINARY SEARCH BANK: THE VAULT GAME\nThe vault has picked a number from 1 to %d.\nYou have %d guesses: guess <n>. After each one we say HIGHER or LOWER.\nRun out and the vault picks a new number.", TOP, GUESSES),
		}
	end,
	answer = {
		cmd = "withdraw", usage = "withdraw", args = 0, need = "win", needMsg = "The vault is locked. Guess its number first.",
		check = function() return true end,
		ok = "The vault door rolls aside. Type ls.",
	},
	prize = { path = "vault/flag.txt", text = "In a deposit box with your name on it: a flag." },
	answers = function(S, uid)
		return { "round 1 number " .. target(S, uid, 1) .. " (binary search finds it in 20)", "flag: " .. S:flag(uid, "39", "binarysearch") }
	end,
})
