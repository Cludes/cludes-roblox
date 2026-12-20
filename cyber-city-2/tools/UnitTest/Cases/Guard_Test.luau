-- Tests for ServerScriptService.CC2.Guard.judge: movement verdicts.
return function(t)
	local Guard = require(game:GetService("ServerScriptService").CC2.Guard:Clone())
	local expect = t.expect
	local o = Vector3.new(0, 3, 0)

	-- Walking speed is fine.
	t.test("walking is ok", function()
		expect.equal(Guard.judge(o, o + Vector3.new(4, 0, 0), 0.25, 16, false), "ok")
	end)

	-- Running far faster than WalkSpeed allows is flagged.
	t.test("too fast on foot is fast", function()
		expect.equal(Guard.judge(o, o + Vector3.new(20, 0, 0), 0.25, 16, false), "fast")
	end)

	-- A big jump in one sample is a teleport.
	t.test("a big jump is a teleport", function()
		expect.equal(Guard.judge(o, o + Vector3.new(300, 0, 0), 0.25, 16, false), "teleport")
	end)

	-- Falling off a roof is not a teleport.
	t.test("falling is ok", function()
		expect.equal(Guard.judge(o + Vector3.new(0, 60, 0), o, 0.25, 16, false), "ok")
	end)

	-- Rising faster than a jump is flying.
	t.test("flying up is fast", function()
		expect.equal(Guard.judge(o, o + Vector3.new(0, 40, 0), 0.25, 16, false), "fast")
	end)

	-- Driving is allowed to be quick.
	t.test("seated in a vehicle may go fast", function()
		expect.equal(Guard.judge(o, o + Vector3.new(30, 0, 0), 0.25, 16, true), "ok")
	end)
end
