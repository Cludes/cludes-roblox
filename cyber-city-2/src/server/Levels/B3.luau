-- Boss 3: Web Spire (Web Quarter, week 8). robots.txt leads to an old session log; a response
-- header names the admin cookie; a reused session token gets into the admin panel; the panel's
-- search box is injectable and lists the hidden spire code.
local P = require(script.Parent.Parent.Puzzle)
local Web = require(script.Parent.Parent.Web)
local Sql = require(script.Parent.Parent.Sql)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return S:hex(0, "b3token", 16), S:pick(0, "b3code", Secrets.Words) .. S:digits(0, "b3d", 3)
end

local function site(_, S)
	local token, code = secret(S)
	local codes = {
		{ owner = "staff", code = "lobby-wifi", public = "1" },
		{ owner = "staff", code = "lift-4", public = "1" },
		{ owner = "spire", code = code, public = "0" },
	}
	local function admin(jar) return jar.spire_session == token end
	return {
		["/"] = { body = "<html><body><h1>WEB SPIRE</h1><p>The Web Quarter's tallest tower.</p></body></html>", headers = { Server = "SpireOS 2.1", ["X-Spire-Hint"] = "admins are recognised by the cookie spire_session" } },
		["/robots.txt"] = { body = "User-agent: *\nDisallow: /old-sessions/\nDisallow: /admin" },
		["/old-sessions/"] = { body = "SESSION LOG (should have been deleted)\n2026-11-02 guest   session=00000000\n2026-11-30 admin   session=" .. token .. "   expires: never\n2026-12-01 guest   session=11111111" },
		["/admin"] = function(ctx, jar)
			if not admin(jar) then return { body = "<html><body>401 Unauthorized: no valid spire_session cookie.</body></html>" } end
			ctx:done("admin")
			return { body = "<html><body><h1>Spire admin</h1><p>Code search: /admin/search?q=OWNER</p><!-- search runs: SELECT * FROM codes WHERE owner='q' AND public='1' --></body></html>" }
		end,
		["/admin/search"] = function(ctx, jar, query)
			if not admin(jar) then return { body = "401 Unauthorized." } end
			local q = query.q or ""
			local where = "owner='" .. q .. "' AND public='1'"
			local ok, res = pcall(Sql.select, codes, where)
			if not ok then return { body = "Query: SELECT * FROM codes WHERE " .. where .. "\n" .. tostring(res) } end
			local lines = { "Query: SELECT * FROM codes WHERE " .. where }
			for _, r in res do table.insert(lines, r.owner .. "  " .. r.code) end
			if #res == 0 then table.insert(lines, "(no results)") end
			return { body = table.concat(lines, "\n") }
		end,
	}
end

return P.level({
	id = "B3", slug = "webspire", title = "Web Spire", week = 8,
	objective = "Chain the Web Quarter: robots.txt, response headers, a reused session cookie and SQL injection.",
	briefing = "The Web Spire hides its spire code behind an admin login and a search that only shows public codes. Get the hidden one.",
	lesson = "Old sessions must expire, headers can leak secrets, and every input needs parameterised queries. One forgotten piece is all an attacker needs to start a chain.",
	hints = {
		"curl /robots.txt and curl -i / (the -i shows response headers).",
		"The old session log has an admin session that never expires. The header names the cookie: setcookie spire_session <token>, then curl /admin",
		"The search adds AND public='1' after your text. Comment it out: curl \"/admin/search?q=x' OR '1'='1' --\" then claim <code>",
	},
	station = "console", user = "visitor",
	banner = "WEB SPIRE  |  lobby console\nThe spire website is at /. Tools: view, curl, cookies, setcookie",
	help = "curl -i shows headers. setcookie <name> <value> changes a cookie. Quote URLs with spaces: curl \"/path?q=a b\". claim <code> claims the spire.",
	commands = Web.tools(site),
	files = function() return { ["readme.txt"] = "The spire site is at /." } end,
	answer = {
		cmd = "claim", usage = "claim <code>", need = "admin", needMsg = "Only an admin could know that. You have not reached the admin panel.",
		check = function(S, _, args)
			local _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The spire's lights turn your colour. Type ls.",
		fail = "Wrong spire code.",
	},
	prize = { path = "spire/flag.txt", text = "At the top of the Web Spire: a flag. The Web Quarter is yours." },
	answers = function(S, uid)
		local token, code = secret(S)
		return { "session " .. token .. ", inject the search, claim " .. code, "flag: " .. S:flag(uid, "B3", "webspire") }
	end,
})
