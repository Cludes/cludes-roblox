-- Tests for ServerScriptService.CC2.Daily: the puzzle decodes to its answer, pays once a day,
-- and the streak grows on consecutive days and lapses after a missed day.
-- Daily requires its siblings (Cipher, Secrets), so this requires the original module.
return function(t)
	local CC2 = game:GetService("ServerScriptService").CC2
	local Daily = require(CC2.Daily)
	local Cipher = require(CC2.Cipher)
	local expect = t.expect

	t.test("every puzzle decodes to its answer", function()
		for day = 20000, 20040 do
			local text, tip, answer = Daily.puzzle(7, day)
			expect.truthy(string.match(answer, "^%l+%d%d$") ~= nil)
			local back
			if string.find(tip, "Caesar", 1, true) then
				back = Cipher.caesar(text, -tonumber(string.match(tip, "(%d+) places")))
			elseif string.find(tip, "Base64", 1, true) then
				back = Cipher.b64decode(text)
			elseif string.find(tip, "Hex", 1, true) then
				back = Cipher.hexdecode(text)
			elseif string.find(tip, "Binary", 1, true) then
				back = Cipher.bindecode(text)
			else
				back = string.reverse(text)
			end
			expect.equal(back, answer)
		end
	end)

	t.test("same player and day give the same puzzle; players differ", function()
		local a1 = select(3, Daily.puzzle(7, 20001))
		local a2 = select(3, Daily.puzzle(7, 20001))
		expect.equal(a1, a2)
		local diff = 0
		for uid = 1, 10 do if select(3, Daily.puzzle(uid, 20001)) ~= a1 then diff += 1 end end
		expect.truthy(diff >= 7)
	end)

	t.test("pays once a day and the streak grows then lapses", function()
		local d = { xp = 0 }
		local answer = select(3, Daily.puzzle(7, 100))
		Daily.claim(d, 7, 100, "wrong00")
		expect.equal(d.xp, 0)
		Daily.claim(d, 7, 100, string.upper(answer))
		expect.equal(d.xp, Daily.BASE_XP)
		expect.equal(d.streak, 1)
		Daily.claim(d, 7, 100, answer)
		expect.equal(d.xp, Daily.BASE_XP)
		Daily.claim(d, 7, 101, select(3, Daily.puzzle(7, 101)))
		expect.equal(d.streak, 2)
		expect.equal(d.xp, 2 * Daily.BASE_XP + Daily.STREAK_XP)
		expect.equal(Daily.streak(d, 102), 2)
		expect.equal(Daily.streak(d, 103), 0)
		Daily.claim(d, 7, 103, select(3, Daily.puzzle(7, 103)))
		expect.equal(d.streak, 1)
	end)
end
