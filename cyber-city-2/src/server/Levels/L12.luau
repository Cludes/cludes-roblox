-- Level 12: Robots Records (Web Quarter, week 3). robots.txt lists the folder search engines must
-- not visit, which is exactly the folder worth visiting.
local P = require(script.Parent.Parent.Puzzle)
local Web = require(script.Parent.Parent.Web)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return "/backstage-" .. S:hex(0, "l12dir", 4) .. "/", S:pick(0, "l12code", Secrets.Words)
end

local function site(_, S)
	local dir, code = secret(S)
	return {
		["/"] = { body = "<html><body><h1>Robots Records</h1><p>New vinyl every Friday.</p><p>Search engines: please follow our rules.</p></body></html>" },
		["/robots.txt"] = { body = "User-agent: *\nDisallow: " .. dir .. "\nDisallow: /tmp/" },
		["/tmp/"] = { body = "Nothing here but old flyers." },
		[dir] = function(ctx)
			ctx:done("backstage")
			return { body = "<html><body><h1>BACKSTAGE</h1><p>Band pass code: " .. code .. "</p><!-- do not link this page anywhere --></body></html>" }
		end,
	}
end

local tools = Web.tools(site)
return P.level({
	id = "12", slug = "robots", title = "Robots Records", week = 3,
	objective = "Use robots.txt to find a page the site hoped nobody would look at.",
	briefing = "Robots Records hides a backstage page from search engines. Hiding it from robots does not hide it from you.",
	lesson = "robots.txt asks search engines politely not to index some pages. It is public and it is not security: it is often a list of the most interesting pages on a site.",
	hints = {
		"Websites leave rules for search engine robots in a well-known file.",
		"curl /robots.txt and look at the Disallow lines.",
		"curl the backstage folder it names, read the band pass code, then: pass <code>",
	},
	station = "booth", user = "fan",
	banner = "ROBOTS RECORDS  |  listening booth\nThe shop website is at /. Tools: view, curl",
	help = "view <path> and curl <path> fetch pages. pass <code> shows a backstage pass.",
	commands = { view = tools.view, curl = tools.curl },
	files = function() return { ["readme.txt"] = "The shop site is at /." } end,
	answer = {
		cmd = "pass", usage = "pass <code>", need = "backstage", needMsg = "What pass? You have not been backstage on the website.",
		check = function(S, _, args)
			local _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The bouncer nods you through. Type ls.",
		fail = "That pass is fake.",
	},
	prize = { path = "backstage/setlist.txt", text = "Setlist, track 1: a flag." },
	answers = function(S, uid)
		local dir, code = secret(S)
		return { "robots.txt -> " .. dir .. ", pass " .. code, "flag: " .. S:flag(uid, "12", "robots") }
	end,
})
