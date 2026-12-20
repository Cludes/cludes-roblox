-- A small simulated web for the Web Quarter: each level supplies a site (pages with bodies,
-- headers and cookies); the terminal gets curl, view, cookies and setcookie. Cookies live in the
-- player's terminal session, so editing them is the player's own client-side change, exactly the
-- kind of thing real sites must never trust.
local Web = {}

-- Page: { body = string, headers = { [string]: string }?, cookies = { [string]: string }? }
-- site(ctx, S) -> { [path]: Page | (ctx, jar, query) -> Page? }

local function jarOf(ctx)
	ctx.term.jar = ctx.term.jar or {}
	return ctx.term.jar
end

local function urlDecode(s: string): string
	s = string.gsub(s, "+", " ")
	return (string.gsub(s, "%%(%x%x)", function(h) return string.char(tonumber(h, 16) :: number) end))
end

local function parse(url: string): (string, { [string]: string })
	url = string.gsub(url, "^https?://[^/]+", "")
	if url == "" then url = "/" end
	local path, qs = string.match(url, "^([^?]*)%??(.*)$")
	local query = {}
	for k, v in string.gmatch(qs or "", "([^&=]+)=([^&]*)") do query[urlDecode(k)] = urlDecode(v) end
	return path or "/", query
end

local function fetch(ctx, site, url: string)
	local path, query = parse(url)
	local pages = site(ctx, ctx.shell.deps.Secrets)
	local page = pages[path]
	if type(page) == "function" then page = page(ctx, jarOf(ctx), query) end
	if not page then return nil, path end
	for k, v in page.cookies or {} do jarOf(ctx)[k] = v end
	return page, path
end

-- Strips tags and HTML comments: what a browser would show.
function Web.render(html: string): string
	local s = string.gsub(html, "<!%-%-.-%-%->", "")
	s = string.gsub(s, "<script.-</script>", "")
	s = string.gsub(s, "<style.-</style>", "")
	s = string.gsub(s, "<br%s*/?>", "\n")
	s = string.gsub(s, "</?p>", "\n")
	s = string.gsub(s, "<[^>]+>", "")
	s = string.gsub(s, "\n%s*\n+", "\n")
	return (string.match(s, "^%s*(.-)%s*$")) :: string
end

function Web.tools(site)
	return {
		curl = function(ctx, args)
			local showHeaders = args[1] == "-i"
			local url = showHeaders and args[2] or args[1]
			if not url then ctx:say("usage: curl [-i] <path>   e.g. curl /   or   curl -i /index.html") return end
			local page, path = fetch(ctx, site, url)
			if not page then ctx:say("404 Not Found: " .. path) return end
			if showHeaders then
				ctx:say("HTTP/1.1 200 OK")
				local names = {}
				for k in page.headers or {} do table.insert(names, k) end
				table.sort(names)
				for _, k in names do ctx:say(k .. ": " .. page.headers[k]) end
				for k, v in page.cookies or {} do ctx:say("Set-Cookie: " .. k .. "=" .. v) end
				ctx:say("")
			end
			ctx:say(page.body)
		end,
		view = function(ctx, args)
			if not args[1] then ctx:say("usage: view <path>   shows the page the way a browser does") return end
			local page, path = fetch(ctx, site, args[1])
			if not page then ctx:say("404 Not Found: " .. path) return end
			ctx:say(Web.render(page.body))
		end,
		cookies = function(ctx, _args)
			local jar = jarOf(ctx)
			local names = {}
			for k in jar do table.insert(names, k) end
			table.sort(names)
			if #names == 0 then ctx:say("(no cookies yet: visit a page first)") return end
			for _, k in names do ctx:say(k .. "=" .. jar[k]) end
		end,
		setcookie = function(ctx, args)
			if not args[1] or not args[2] then ctx:say("usage: setcookie <name> <value>") return end
			jarOf(ctx)[args[1]] = args[2]
			ctx:say("Cookie set: " .. args[1] .. "=" .. args[2] .. "  (your browser, your rules)")
		end,
	}
end

return Web
