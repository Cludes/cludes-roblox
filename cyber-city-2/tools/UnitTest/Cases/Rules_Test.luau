-- Tests for ServerScriptService.CC2.Rules: the unlock chain, status, rewards and ranks.
return function(t)
	local Rules = require(game:GetService("ServerScriptService").CC2.Rules:Clone())
	local expect = t.expect
	local function prog() return { handed = {}, found = {} } end
	local function handAll(p, upto)
		for _, id in Rules.Chain do
			if id == upto then return end
			p.handed[id] = true
		end
	end

	-- The chain has 40 levels, 8 bosses and the final, in district order.
	t.test("chain has 49 challenges ending in F", function()
		expect.equal(#Rules.Chain, 49)
		expect.equal(Rules.Chain[6], "B1")
		expect.equal(Rules.Chain[49], "F")
	end)

	-- A new player can only start Level 1.
	t.test("only level 1 is available at the start", function()
		local p = prog()
		expect.equal(Rules.status("1", p), "available")
		expect.equal(Rules.status("2", p), "locked")
		expect.equal(Rules.status("B1", p), "locked")
		expect.equal(Rules.status("F", p), "locked")
	end)

	-- Handing in a level unlocks the next one.
	t.test("handing in level 1 unlocks level 2", function()
		local p = prog()
		p.handed["1"] = true
		expect.equal(Rules.status("1", p), "handed")
		expect.equal(Rules.status("2", p), "available")
	end)

	-- A found flag shows as found until handed in.
	t.test("found but not handed in reads as found", function()
		local p = prog()
		p.found["1"] = true
		expect.equal(Rules.status("1", p), "found")
	end)

	-- A boss needs all five of its levels even if the chain link before it is set.
	t.test("boss needs all five district levels", function()
		local p = prog()
		p.handed["5"] = true
		expect.falsy(Rules.prereqsMet("B1", p))
		for n = 1, 5 do p.handed[tostring(n)] = true end
		expect.truthy(Rules.prereqsMet("B1", p))
	end)

	-- Apex needs every boss, not only B8.
	t.test("final needs all eight bosses", function()
		local p = prog()
		handAll(p, "F")
		p.handed["B3"] = nil
		expect.falsy(Rules.prereqsMet("F", p))
		p.handed["B3"] = true
		expect.truthy(Rules.prereqsMet("F", p))
	end)

	-- Unknown ids are never available.
	t.test("unknown ids are locked and not ids", function()
		expect.falsy(Rules.isId("41"))
		expect.falsy(Rules.isId("hq"))
		expect.equal(Rules.status("B9", prog()), "locked")
	end)

	-- Hints cut 10% each and never below half.
	t.test("hints reduce the reward but never below half", function()
		local full = Rules.reward("1", 0)
		expect.equal(Rules.reward("1", 1), math.floor(full * 0.9 + 0.5))
		expect.equal(Rules.reward("1", 9), math.floor(full * 0.5 + 0.5))
	end)

	-- Later districts and bosses pay more.
	t.test("rewards grow across the city", function()
		expect.truthy(Rules.reward("36", 0) > Rules.reward("1", 0))
		expect.truthy(Rules.reward("B1", 0) > Rules.reward("5", 0))
		expect.truthy(Rules.reward("F", 0) > Rules.reward("B8", 0))
	end)

	-- Rank boundaries.
	t.test("ranks change at their thresholds", function()
		expect.equal(Rules.rank(0), "Script Kiddie")
		expect.equal(Rules.rank(599), "Script Kiddie")
		expect.equal(Rules.rank(600), "Packet Pusher")
		expect.equal(Rules.rank(99999), "Apex Legend")
	end)

	-- next is the first challenge not handed in.
	t.test("next skips handed in challenges", function()
		local p = prog()
		expect.equal(Rules.next(p), "1")
		handAll(p, "B1")
		expect.equal(Rules.next(p), "B1")
		handAll(p, "zzz")
		expect.equal(Rules.next(p), nil)
	end)
end
