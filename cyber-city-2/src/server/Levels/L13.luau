-- Level 13: Cookie Jar (Web Quarter, week 3 and 8). The site decides who is an admin from a cookie
-- the browser keeps, so the visitor can simply change it.
local P = require(script.Parent.Parent.Puzzle)
local Web = require(script.Parent.Parent.Web)
local Secrets = require(script.Parent.Parent.Secrets)

local function code(S)
	return S:pick(0, "l13code", Secrets.Words)
end

local function site(_, S)
	return {
		["/"] = { body = "<html><body><h1>The Cookie Jar</h1><p>Fresh cookies daily. Staff recipes at /admin</p></body></html>", cookies = { role = "guest", admin = "false" } },
		["/admin"] = function(ctx, jar)
			if jar.admin == "true" then
				ctx:done("admin")
				return { body = "<html><body><h1>Staff only</h1><p>Secret recipe code: " .. code(S) .. "</p></body></html>" }
			end
			return { body = "<html><body><h1>403 Forbidden</h1><p>Admins only. (Your admin cookie says: " .. tostring(jar.admin) .. ")</p></body></html>" }
		end,
	}
end

local tools = Web.tools(site)
return P.level({
	id = "13", slug = "cookies", title = "Cookie Jar", week = 3,
	objective = "Change a cookie that a website trusts to decide who you are.",
	briefing = "The Cookie Jar's staff page only checks a cookie in your own browser. Get the secret recipe code.",
	lesson = "Cookies are stored by the browser, so the user can change them. A site must never trust a cookie that says admin=true; it should keep that decision on the server.",
	hints = {
		"curl / then type cookies to see what the site gave you.",
		"/admin refuses you because of a cookie. You can change your own cookies with setcookie.",
		"setcookie admin true, then curl /admin, then: recipe <code>",
	},
	station = "counter", user = "customer",
	banner = "THE COOKIE JAR  |  order screen\nThe bakery website is at /. Tools: view, curl, cookies, setcookie",
	help = "curl and view fetch pages, cookies lists your cookies, setcookie <name> <value> changes one. recipe <code> orders the secret recipe.",
	commands = tools,
	files = function() return { ["readme.txt"] = "The bakery site is at /. Staff pages are at /admin." } end,
	answer = {
		cmd = "recipe", usage = "recipe <code>", need = "admin", needMsg = "You have not seen the staff page yet.",
		check = function(S, _, args) return string.lower(args[1]) == code(S) end,
		ok = "A tray of secret cookies slides out. Type ls.",
		fail = "Not the recipe code.",
	},
	prize = { path = "tray/fortune.txt", text = "The fortune cookie says: here is your flag." },
	answers = function(S, uid)
		return { "setcookie admin true; recipe " .. code(S), "flag: " .. S:flag(uid, "13", "cookies") }
	end,
})
