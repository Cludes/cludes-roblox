-- Level 14: Client-Side Club (Web Quarter, week 8). The club checks its password in JavaScript
-- that runs in the visitor's browser, so the visitor can read it.
local P = require(script.Parent.Parent.Puzzle)
local Web = require(script.Parent.Parent.Web)

local SHORT = { "neon", "vibe", "bass", "glow", "drum", "echo", "flux", "nova", "volt", "zinc" }
local function secret(S)
	local a, b, n = S:pick(0, "l14a", SHORT), S:pick(0, "l14b", SHORT), tostring(S:int(0, "l14n", 100, 999))
	return a, b, n, b .. a .. n
end

local function site(_, S)
	local a, b, n = secret(S)
	return {
		["/"] = { body = "<html><head><script src=\"/login.js\"></script></head><body><h1>Client-Side Club</h1><p>Members only. Enter the password at the door.</p></body></html>" },
		["/login.js"] = function(ctx)
			ctx:done("js")
			return { body = "// The door check runs right here in your browser.\nfunction check(pw) {\n  var first = \"" .. a .. "\";\n  var second = \"" .. b .. "\";\n  var number = " .. n .. ";\n  return pw === second + first + number;\n}" }
		end,
	}
end

local tools = Web.tools(site)
return P.level({
	id = "14", slug = "clientside", title = "Client-Side Club", week = 8,
	objective = "Read a password check that runs in the browser.",
	briefing = "The Client-Side Club checks its door password in your browser. Read the check and walk in.",
	lesson = "Anything that runs in the browser can be read and changed by the user. Passwords and access checks belong on the server, never in JavaScript sent to the visitor.",
	hints = {
		"curl / and look at which script the page loads.",
		"curl /login.js. The check builds the password from pieces.",
		"Mind the order: second, then first, then the number. Then: door <password>",
	},
	station = "door", user = "guest",
	banner = "CLIENT-SIDE CLUB  |  door panel\nThe club website is at /. Tools: view, curl",
	help = "curl <path> fetches a page or script. door <password> opens the door.",
	commands = { view = tools.view, curl = tools.curl },
	files = function() return { ["readme.txt"] = "The club site is at /." } end,
	answer = {
		cmd = "door", usage = "door <password>", need = "js", needMsg = "You have not looked at how the door checks passwords.",
		check = function(S, _, args)
			local _, _, _, pw = secret(S)
			return string.lower(args[1]) == pw
		end,
		ok = "The door slides open. Bass thumps. Type ls.",
		fail = "Access denied by the door.",
	},
	prize = { path = "vip/wristband.txt", text = "VIP wristband, printed on the back: a flag." },
	answers = function(S, uid)
		local _, _, _, pw = secret(S)
		return { "door " .. pw, "flag: " .. S:flag(uid, "14", "clientside") }
	end,
})
