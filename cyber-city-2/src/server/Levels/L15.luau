-- Level 15: SQL Saloon (Web Quarter, week 4). The login glues what you type into a SQL query. The
-- query is really parsed (Sql.luau), so classic injections work because the logic breaks.
local P = require(script.Parent.Parent.Puzzle)
local Sql = require(script.Parent.Parent.Sql)
local Secrets = require(script.Parent.Parent.Secrets)

local function rows(S)
	return {
		{ name = "admin", pass = S:pick(0, "l15pw", Secrets.Words) .. S:digits(0, "l15d", 4), role = "owner" },
		{ name = "guest", pass = "guest", role = "drinker" },
	}
end

return P.level({
	id = "15", slug = "sqli", title = "SQL Saloon", week = 4,
	objective = "Log in as admin without the password using SQL injection.",
	briefing = "The saloon's login builds its database query out of whatever you type. Make it let you in as admin.",
	lesson = "When a program glues user input into a SQL query, the input can change the query itself. Real sites use parameterised queries so input is always treated as data, never as code.",
	hints = {
		"cat notice.txt, then try login guest guest and read the query it prints.",
		"Your text goes inside the quotes. A quote of your own ends the string early, and -- comments out the rest.",
		"Try: login \"admin' --\" x   (the quotes around the username keep the spaces together)",
	},
	station = "bar", user = "stranger",
	banner = "SQL SALOON  |  members' bar\nlogin <user> <password>  (it shows you the query it runs)",
	help = "login <user> <password> runs the login query. Use double quotes around text that has spaces.",
	files = function()
		return {
			["notice.txt"] = P.note("notice", function()
				return "Members log in at the bar. Our system checks:\nSELECT * FROM users WHERE name='<user>' AND pass='<password>'\nTry the guest account: guest / guest"
			end),
		}
	end,
	answer = {
		cmd = "login", usage = "login <user> <password>", args = 2, need = "notice", needMsg = "Read notice.txt first.",
		strikes = 6, lock = 30,
		check = function(S, _, args, ctx)
			local where = "name='" .. args[1] .. "' AND pass='" .. args[2] .. "'"
			ctx:say("Query: SELECT * FROM users WHERE " .. where)
			local ok, res = pcall(Sql.select, rows(S), where)
			if not ok then
				ctx:say(tostring(res))
				return false
			end
			if #res == 0 then ctx:say("No such member.") return false end
			ctx:say("Logged in as " .. res[1].name .. " (" .. res[1].role .. ").")
			if res[1].name ~= "admin" then ctx:say("Welcome, " .. res[1].name .. ". Nothing for you in the back room.") end
			return res[1].name == "admin"
		end,
		ok = "The back room door swings open. Type ls.",
		fail = "Not the admin.",
		lockMsg = "The bartender throws you out for 30 seconds. Read the query and try again.",
	},
	prize = { path = "backroom/safe.txt", text = "The saloon safe holds a single flag." },
	answers = function(S, uid)
		return { "login \"admin' --\" x  (admin password " .. rows(S)[1].pass .. ")", "flag: " .. S:flag(uid, "15", "sqli") }
	end,
})
