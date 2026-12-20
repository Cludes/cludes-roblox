-- Tests for ServerScriptService.CC2.Net: remote input cleaning and rate limits.
return function(t)
	local Net = require(game:GetService("ServerScriptService").CC2.Net:Clone())
	local expect = t.expect

	-- Only strings are lines.
	t.test("cleanLine rejects non-strings", function()
		expect.equal(Net.cleanLine(5), nil)
		expect.equal(Net.cleanLine({}), nil)
		expect.equal(Net.cleanLine(nil), nil)
	end)

	-- Empty and whitespace-only lines are rejected; others are trimmed.
	t.test("cleanLine trims and rejects blanks", function()
		expect.equal(Net.cleanLine(""), nil)
		expect.equal(Net.cleanLine("   "), nil)
		expect.equal(Net.cleanLine("  ls  "), "ls")
	end)

	-- Over-long lines are refused outright, not truncated.
	t.test("cleanLine refuses lines over the limit", function()
		expect.equal(Net.cleanLine(string.rep("a", Net.MAX_LINE + 1)), nil)
		expect.equal(Net.cleanLine(string.rep("a", Net.MAX_LINE)), string.rep("a", Net.MAX_LINE))
	end)

	-- Control characters and non-ASCII bytes are refused.
	t.test("cleanLine refuses control and non-ASCII characters", function()
		expect.equal(Net.cleanLine("ls\n"), nil)
		expect.equal(Net.cleanLine("cat \0file"), nil)
		expect.equal(Net.cleanLine("caf\195\169"), nil)
	end)

	-- Keys are short identifiers.
	t.test("cleanKey accepts identifiers only", function()
		expect.equal(Net.cleanKey("metro"), "metro")
		expect.equal(Net.cleanKey("old_town-2"), "old_town-2")
		expect.equal(Net.cleanKey("a b"), nil)
		expect.equal(Net.cleanKey(string.rep("x", 33)), nil)
		expect.equal(Net.cleanKey(1), nil)
	end)

	-- The bucket allows a burst, then refuses until time passes.
	t.test("limiter allows a burst then refills", function()
		local now = 0
		local l = Net.limiter(2, 3, function() return now end)
		expect.truthy(Net.allow(l, "p"))
		expect.truthy(Net.allow(l, "p"))
		expect.truthy(Net.allow(l, "p"))
		expect.falsy(Net.allow(l, "p"))
		now = 0.5 -- one token at 2 per second
		expect.truthy(Net.allow(l, "p"))
		expect.falsy(Net.allow(l, "p"))
	end)

	-- Buckets are per player.
	t.test("limiter is per player", function()
		local now = 0
		local l = Net.limiter(1, 1, function() return now end)
		expect.truthy(Net.allow(l, "a"))
		expect.falsy(Net.allow(l, "a"))
		expect.truthy(Net.allow(l, "b"))
	end)
end
