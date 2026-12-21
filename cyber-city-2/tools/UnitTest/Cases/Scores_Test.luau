-- Tests for ServerScriptService.CC2.Scores: the owner is always shown first on both boards,
-- and everyone else keeps their real score in order.
return function(t)
	local Scores = require(game:GetService("ServerScriptService").CC2.Scores:Clone())
	local expect = t.expect
	local OWNER = 1

	t.test("owner tops the XP board even when behind", function()
		local list = Scores.order({
			{ uid = 2, name = "b", xp = 900 },
			{ uid = OWNER, name = "o", xp = 50 },
			{ uid = 3, name = "c", xp = 1200 },
		}, OWNER)
		expect.equal(list[1].uid, OWNER)
		expect.equal(list[1].shown, 1201)
		expect.equal(list[1].xp, 50)
		expect.equal(list[2].uid, 3)
		expect.equal(list[2].shown, 1200)
		expect.equal(list[3].uid, 2)
	end)

	t.test("owner already ahead keeps their real XP", function()
		local list = Scores.order({ { uid = OWNER, name = "o", xp = 5000 }, { uid = 2, name = "b", xp = 10 } }, OWNER)
		expect.equal(list[1].shown, 5000)
	end)

	t.test("no owner id changes nothing", function()
		local list = Scores.order({ { uid = 1, name = "a", xp = 5 }, { uid = 2, name = "b", xp = 10 } }, 0)
		expect.equal(list[1].uid, 2)
		expect.equal(list[2].shown, 5)
	end)

	t.test("owner tops the lap board", function()
		local list = Scores.laps({
			{ uid = 2, name = "b", t = 20.5 },
			{ uid = OWNER, name = "o", t = 30 },
		}, OWNER)
		expect.equal(list[1].uid, OWNER)
		expect.near(list[1].t, 20.49, 1e-9)
		expect.equal(list[2].t, 20.5)
		local fast = Scores.laps({ { uid = 2, name = "b", t = 20.5 }, { uid = OWNER, name = "o", t = 18 } }, OWNER)
		expect.equal(fast[1].t, 18)
	end)
end
