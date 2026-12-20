-- Tests for ServerScriptService.CC2.RevEng.calc: the safe calculator.
return function(t)
	local RevEng = require(game:GetService("ServerScriptService").CC2.RevEng:Clone())
	local expect = t.expect

	-- Precedence: * before +.
	t.test("multiplication binds tighter than addition", function()
		expect.equal(RevEng.calc("2 + 3 * 4"), 14)
	end)

	-- Parentheses and modulo.
	t.test("parentheses and modulo", function()
		expect.equal(RevEng.calc("(2 + 3) * 4 % 7"), 6)
	end)

	-- Unary minus.
	t.test("negative numbers", function()
		expect.equal(RevEng.calc("-5 + 2"), -3)
	end)

	-- Anything that is not arithmetic is refused.
	t.test("rejects code and junk", function()
		expect.throws(function() RevEng.calc("os.exit()") end)
		expect.throws(function() RevEng.calc("2 +") end)
		expect.throws(function() RevEng.calc("(1 + 2") end)
	end)
end
