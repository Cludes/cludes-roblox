-- Tests for ServerScriptService.CC2.Sql: the WHERE evaluator behind the SQL injection levels.
return function(t)
	local Sql = require(game:GetService("ServerScriptService").CC2.Sql:Clone())
	local expect = t.expect
	local rows = { { name = "admin", pass = "s3cret", role = "boss" }, { name = "guest", pass = "guest", role = "user" } }
	local function login(u, p)
		return Sql.select(rows, "name='" .. u .. "' AND pass='" .. p .. "'")
	end

	-- Honest logins work only with the right password.
	t.test("correct password matches one row", function()
		expect.equal(#login("guest", "guest"), 1)
		expect.equal(#login("admin", "nope"), 0)
	end)

	-- The classic tautology bypasses the password.
	t.test("OR '1'='1 matches every row", function()
		expect.equal(#login("admin", "x' OR '1'='1"), 2)
	end)

	-- A comment cuts off the password check.
	t.test("comment removes the password check", function()
		local r = login("admin' --", "anything")
		expect.equal(#r, 1)
		expect.equal(r[1].name, "admin")
	end)

	-- AND binds tighter than OR, as in real SQL.
	t.test("AND binds tighter than OR", function()
		expect.equal(#Sql.select(rows, "name='nobody' AND pass='x' OR role='boss'"), 1)
	end)

	-- Broken quoting is a syntax error, not a login.
	t.test("unclosed quote is a syntax error", function()
		expect.throws(function() login("admin'", "x") end)
	end)

	-- Unknown columns are an error.
	t.test("unknown column errors", function()
		expect.throws(function() Sql.select(rows, "secret='1'") end)
	end)
end
