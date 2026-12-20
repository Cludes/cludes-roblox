-- Level 11: View Source Cafe (Web Quarter, week 3). The wifi password is split across HTML, CSS
-- and JavaScript comments that a browser never shows; only the source reveals them.
local P = require(script.Parent.Parent.Puzzle)
local Web = require(script.Parent.Parent.Web)

local SHORT = { "mocha", "latte", "bagel", "scone", "crema", "tulip", "maple", "kiwi", "pixel", "byte" }
local function parts(S)
	return S:pick(0, "l11a", SHORT), S:pick(0, "l11b", SHORT), tostring(S:int(0, "l11c", 10, 99))
end

local function site(_, S)
	local a, b, c = parts(S)
	return {
		["/"] = function(ctx)
			ctx:done("source")
			return { body = "<html><head><link rel=\"stylesheet\" href=\"/style.css\"><script src=\"/menu.js\"></script></head>\n"
				.. "<body><h1>View Source Cafe</h1>\n<p>Flat white 4.50</p><p>Hot chocolate 4.00</p><p>Free wifi! Ask a barista.</p>\n"
				.. "<!-- staff: wifi password is three parts. part 1: " .. a .. " (the rest is with the stylesheet and the script) -->\n</body></html>" }
		end,
		["/style.css"] = { body = "body { background: #120c1a; color: #ffd27a; }\n/* wifi part 2: " .. b .. " */\nh1 { font-size: 3em; }" },
		["/menu.js"] = { body = "// prices update daily\nconst menu = ['flat white', 'hot chocolate'];\n// wifi part 3: " .. c .. "\nconsole.log('menu loaded');" },
	}
end

local tools = Web.tools(site)
return P.level({
	id = "11", slug = "viewsource", title = "View Source Cafe", week = 3,
	objective = "Read a web page's source, stylesheet and script, not just what the browser shows.",
	briefing = "The cafe's wifi password is written into its own website, in places a browser never displays. Find all three parts.",
	lesson = "Everything a website sends you, including comments in HTML, CSS and JavaScript, is on your computer. Never put secrets in a page, because anyone can read the source.",
	hints = {
		"view / shows the page like a browser. curl / shows its source code.",
		"The source has a comment with part 1 and names two more files: the stylesheet and the script. curl those too.",
		"curl /style.css and curl /menu.js, then join the parts with no spaces: wifi <part1><part2><part3>",
	},
	station = "pos", user = "customer",
	banner = "VIEW SOURCE CAFE  |  customer kiosk\nThe cafe website is at /. Tools: view, curl",
	help = "view <path> shows a page like a browser. curl <path> shows the raw source. wifi <password> joins the wifi.",
	commands = { view = tools.view, curl = tools.curl },
	files = function() return { ["readme.txt"] = "Browse the cafe site with view / or curl /." } end,
	answer = {
		cmd = "wifi", usage = "wifi <password>", need = "source", needMsg = "Look at the cafe website first: view / or curl /",
		check = function(S, _, args)
			local a, b, c = parts(S)
			return string.lower(args[1]) == a .. b .. c
		end,
		ok = "Connected to CAFE-WIFI. A new folder appears. Type ls.",
		fail = "Wrong wifi password.",
	},
	prize = { path = "wifi/welcome.txt", text = "Welcome to CAFE-WIFI. The router banner shows a flag." },
	answers = function(S, uid)
		local a, b, c = parts(S)
		return { "wifi " .. a .. b .. c, "flag: " .. S:flag(uid, "11", "viewsource") }
	end,
})
