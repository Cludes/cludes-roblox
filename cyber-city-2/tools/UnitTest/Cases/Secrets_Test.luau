-- Tests for ServerScriptService.CC2.Secrets: per-server and per-player derivation.
return function(t)
	local Secrets = require(game:GetService("ServerScriptService").CC2.Secrets:Clone())
	local expect = t.expect

	-- The same seed gives the same values (so a server is consistent with itself).
	t.test("same seed, same flag", function()
		local a, b = Secrets.new("seed-1"), Secrets.new("seed-1")
		expect.equal(a:flag(42, "1", "welcome"), b:flag(42, "1", "welcome"))
	end)

	-- A new server rolls new answers.
	t.test("different seed, different flag", function()
		expect.truthy(Secrets.new("seed-1"):flag(42, "1", "welcome") ~= Secrets.new("seed-2"):flag(42, "1", "welcome"))
	end)

	-- Players cannot share flags.
	t.test("different players get different flags", function()
		local s = Secrets.new("seed-1")
		expect.truthy(s:flag(1, "1", "welcome") ~= s:flag(2, "1", "welcome"))
	end)

	-- Flags have the documented shape.
	t.test("flag format is CC2{slug_8hex}", function()
		local f = Secrets.new("x"):flag(7, "3", "default")
		expect.truthy(string.match(f, "^CC2{default_%x%x%x%x%x%x%x%x}$") ~= nil)
	end)

	-- Digits keep their length (leading zeros included).
	t.test("digits returns exactly n digits", function()
		local s = Secrets.new("x")
		for i = 1, 30 do
			local d = s:digits(i, "pin", 4)
			expect.equal(#d, 4)
			expect.truthy(string.match(d, "^%d%d%d%d$") ~= nil)
		end
	end)

	-- Neighbouring stream values are unrelated: digits must not come out as steady runs like 6789
	-- or 1357 (by chance about 1 draw in 100 is a run; a weak mix makes nearly all of them runs).
	t.test("digits do not form runs", function()
		local s = Secrets.new("x")
		local runs = 0
		for i = 1, 200 do
			local d = s:digits(i, "pin", 4)
			local a, b, c, e = string.byte(d, 1, 4)
			if (b - a) % 10 == (c - b) % 10 and (c - b) % 10 == (e - c) % 10 then runs += 1 end
		end
		expect.truthy(runs < 20, runs .. " of 200 PINs were runs")
	end)

	-- int stays inside its range.
	t.test("int is within bounds", function()
		local s = Secrets.new("x")
		for i = 1, 50 do
			local v = s:int(i, "k", 3, 7)
			expect.truthy(v >= 3 and v <= 7)
		end
	end)

	-- Two live servers (no seed given) do not share a seed.
	t.test("unseeded servers differ", function()
		expect.truthy(Secrets.new().seed ~= Secrets.new().seed)
	end)
end
