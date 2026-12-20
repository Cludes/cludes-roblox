-- Solve harness: plays every built challenge the way a player would, using only in-world text and
-- terminal output. It runs inside the game server (Studio playtest) through the CC2TestHook and is
-- given a player-level API only (see Main.server.luau): it cannot read the secrets.
-- Run (Play, then execute_luau on Server):
--   return game.ServerStorage.CC2TestHook:Invoke("harness")
-- Each run starts the test player from a blank record in the Studio test store.
local Solvers = {}

local function has(lines: { string }, needle: string): boolean
	for _, l in lines do
		if string.find(string.lower(l), string.lower(needle), 1, true) then return true end
	end
	return false
end
local function joined(lines: { string }): string
	return table.concat(lines, " | ")
end
-- First line matching pattern: returns all its captures.
local function find(lines: { string }, pattern: string): ...string
	for _, l in lines do
		local caps = { string.match(l, pattern) }
		if caps[1] then return table.unpack(caps) end
	end
	return nil
end
local function esc(s: string): string
	return (string.gsub(s, "(%p)", "%%%1"))
end
-- Types a line and returns the output; fails loudly if the terminal says it is locked.
local function run(api, p, sid: string, line: string): { string }
	local out = api.type(p, sid, line)
	assert(not has(out, "LOCKED OUT"), sid .. " is locked out: " .. joined(out))
	return out
end
local function flagIn(lines: { string }, where: string): string
	local flag = find(lines, "(CC2{[%w_]+})")
	assert(flag, "no flag in " .. where .. ": " .. joined(lines))
	return flag
end

-- Hands a flag in at HQ and checks it was accepted.
local function handIn(api, p, flag: string)
	api.walkTo(p, "hq.desk")
	api.use(p, "hq.desk")
	local out = api.type(p, "hq.desk", "submit " .. flag)
	assert(has(out, "ACCEPTED"), "HQ did not accept the flag: " .. joined(out))
	return out
end

-- Level 1: Welcome Desk. Clue trail: notice says to type help; files lead to the badge.
Solvers["1"] = function(api, p)
	local notice = api.read("L01 Welcome Desk")
	assert(has(notice, "type help"), "the in-world notice does not tell a new player to type help")
	api.walkTo(p, "1.desk")
	local banner = api.use(p, "1.desk")
	assert(has(banner, "type help") or has(banner, "ls"), "terminal did not greet: " .. joined(banner))
	local help = api.type(p, "1.desk", "help")
	assert(has(help, "ls") and has(help, "cat") and has(help, "cd"), "help does not list ls, cat and cd")
	local ls = api.type(p, "1.desk", "ls")
	local first = find(ls, "(%S+%.txt)")
	assert(first, "ls shows no text file: " .. joined(ls))
	-- Read the welcome file (the obvious one to start with) and follow it.
	local welcome = api.type(p, "1.desk", "cat welcome.txt")
	local folder = find(welcome, "in the (%w+) folder")
	local file = find(welcome, "called (%S+%.txt)")
	assert(folder and file, "welcome.txt does not say where to go: " .. joined(welcome))
	api.type(p, "1.desk", "cd " .. folder)
	local inside = api.type(p, "1.desk", "ls")
	assert(has(inside, file), "the folder does not contain " .. file)
	local badge = api.type(p, "1.desk", "cat " .. file)
	local flag = find(badge, "(CC2{[%w_]+})")
	assert(flag, "no flag in " .. file .. ": " .. joined(badge))
	local hq = handIn(api, p, flag)
	assert(has(hq, "Next: LEVEL 2"), "HQ did not point to Level 2")
	return "flag " .. string.sub(flag, 1, 14) .. "... accepted"
end

-- Level 2: Sticky Note Office. Nameplate + IT policy give the username; photo + PC hint the password.
Solvers["2"] = function(api, p)
	local world = api.read("L02 Sticky Note Office")
	local policy = joined(world)
	assert(string.find(policy, "first initial plus your surname", 1, true), "IT policy missing")
	local first, last = find(world, "Office of%s+(%a+) (%a+)")
	local pet, year = find(world, "^(%a+)%s+my first dog, (%d+)")
	assert(first and pet, "nameplate or photo not readable: " .. policy)
	api.walkTo(p, "2.pc")
	local banner = api.use(p, "2.pc")
	assert(has(banner, "first pet") and has(banner, "year"), "PC hint missing")
	local out = run(api, p, "2.pc", string.format("login %s %s", string.lower(string.sub(first, 1, 1) .. last), string.lower(pet) .. year))
	assert(has(out, "Welcome back"), "login refused: " .. joined(out))
	local flag = flagIn(run(api, p, "2.pc", "cat flag.txt"), "flag.txt")
	handIn(api, p, flag)
	return "logged in as " .. string.lower(string.sub(first, 1, 1) .. last)
end

-- Level 3: Default Login Depot. Model from the router label, password from the manual's row.
Solvers["3"] = function(api, p)
	local world = api.read("L03 Default Login Depot")
	local model = find(world, "NETLINK (XR%-%d+)")
	assert(model, "router label not readable")
	local pw
	for _, t in world do
		pw = pw or string.match(t, esc(model) .. "%s+admin / (%w+)")
	end
	assert(pw, "model " .. model .. " not in the manual")
	api.walkTo(p, "3.router")
	api.use(p, "3.router")
	local out = run(api, p, "3.router", "login admin " .. pw)
	assert(has(out, "Welcome, admin"), "login refused: " .. joined(out))
	handIn(api, p, flagIn(run(api, p, "3.router", "cat config.txt"), "config.txt"))
	return "model " .. model
end

-- Level 4: Lockout Gym. The whiteboard rule picks the one PIN from the notebook.
Solvers["4"] = function(api, p)
	local world = api.read("L04 Lockout Gym")
	local target = tonumber(find(world, "add up to (%d+)"))
	assert(target, "whiteboard rule not readable")
	api.walkTo(p, "4.locker")
	api.use(p, "4.locker")
	local pick
	for _, line in run(api, p, "4.locker", "cat pins.txt") do
		for pin in string.gmatch(line, "%f[%d](%d%d%d%d)%f[%D]") do
			local seen, sum, ok = {}, 0, true
			for k = 1, 4 do
				local x = string.byte(pin, k) - 48
				if seen[x] then ok = false end
				seen[x] = true
				sum += x
			end
			if ok and sum == target then
				assert(not pick, "two PINs fit the rule")
				pick = pin
			end
		end
	end
	assert(pick, "no PIN fits the rule")
	local out = run(api, p, "4.locker", "unlock " .. pick)
	assert(has(out, "CLICK"), "locker did not open: " .. joined(out))
	handIn(api, p, flagIn(run(api, p, "4.locker", "cat locker/trophy.txt"), "trophy.txt"))
	return "PIN rule sum " .. target
end

-- Level 5: Reset Desk. Handle and answers come from the FriendFeed posts.
Solvers["5"] = function(api, p)
	local world = api.read("L05 Reset Desk")
	local user = find(world, "@(%w+)")
	local school = find(world, "sports day at (.-)!")
	local band = find(world, "Front row for (.-) last night")
	local city = find(world, "Missing home today%. (.-), you raised me")
	assert(user and school and band and city, "feed not readable: " .. joined(world))
	api.walkTo(p, "5.desk")
	api.use(p, "5.desk")
	assert(has(run(api, p, "5.desk", "reset " .. user), "question 1"), "reset did not start")
	assert(has(run(api, p, "5.desk", "answer " .. school), "question 2"), "school refused")
	assert(has(run(api, p, "5.desk", "answer " .. band), "question 3"), "band refused")
	assert(has(run(api, p, "5.desk", "answer " .. city), "Identity confirmed"), "city refused")
	assert(has(run(api, p, "5.desk", "newpass harness-long-pass"), "Password changed"), "newpass refused")
	handIn(api, p, flagIn(run(api, p, "5.desk", "cat account/flag.txt"), "account/flag.txt"))
	return "reset " .. user
end

-- Boss 1: Uplink Tower. Directory -> username; sticky + poster -> password; phone -> 2FA.
Solvers["B1"] = function(api, p)
	api.walkTo(p, "B1.lobby")
	api.use(p, "B1.lobby")
	local dir = run(api, p, "B1.lobby", "cat staff/directory.txt")
	local first, last = find(dir, "^(%a+) (%a+)%s+Sysadmin")
	assert(first, "sysadmin not in the directory: " .. joined(dir))
	assert(has(run(api, p, "B1.lobby", "cat staff/README.txt"), "first initial"), "username format missing")
	local world = api.read("B1 Uplink Tower")
	local year = find(world, "since (%d+)")
	local motto = find(world, "team motto:%s+(%a+)")
	assert(year and motto, "poster or sticky not readable")
	api.walkTo(p, "B1.admin")
	local banner = api.use(p, "B1.admin")
	assert(has(banner, "team motto followed by the year"), "admin hint missing")
	local out = run(api, p, "B1.admin", string.format("login %s %s%s", string.lower(string.sub(first, 1, 1) .. last), motto, year))
	assert(has(out, "Password accepted"), "login refused: " .. joined(out))
	local code = find(api.read("B1 Uplink Tower"), "UPLINK AUTH%s+(%d%d%d%d%d%d)")
	assert(code, "phone code not readable")
	out = run(api, p, "B1.admin", "verify " .. code)
	assert(has(out, "Two-factor accepted"), "2FA refused: " .. joined(out))
	handIn(api, p, flagIn(run(api, p, "B1.admin", "cat uplink/flag.txt"), "uplink/flag.txt"))
	return "sysadmin " .. first .. " " .. last
end

-- Old Town: each solver runs the decoding tools in the terminal, as a player would.
local function lineAfter(lines: { string }, header: string): string?
	for i, l in lines do
		if string.find(l, header, 1, true) then return lines[i + 1] end
	end
	return nil
end
local function useAt(api, p, sid)
	api.walkTo(p, sid)
	return api.use(p, sid)
end
-- The last output line of a tool (the echo of the command comes first).
local function result(lines: { string }): string
	return lines[#lines] or ""
end

Solvers["6"] = function(api, p)
	useAt(api, p, "6.oven")
	local scrambled = lineAfter(run(api, p, "6.oven", "cat order.txt"), "SECRET ORDER")
	assert(scrambled, "no scrambled order")
	local spice = find(run(api, p, "6.oven", "caesar all " .. scrambled), "SECRET INGREDIENT IS (%u+)")
	assert(spice, "no shift gave English")
	assert(has(run(api, p, "6.oven", "bake " .. string.lower(spice)), "roars to life"), "bake refused")
	handIn(api, p, flagIn(run(api, p, "6.oven", "cat oven/cake.txt"), "cake.txt"))
	return "ingredient " .. string.lower(spice)
end

Solvers["7"] = function(api, p)
	local world = api.read("L07 Number Bookshop")
	local codes = {}
	for _, key in { "A", "B", "C" } do
		for _, t in world do
			local c = string.match(t, "^SHELF " .. key .. "  %b()\n(.+)$")
			if c then codes[key] = c end
		end
	end
	assert(codes.A and codes.B and codes.C, "shelf labels not readable")
	useAt(api, p, "7.till")
	run(api, p, "7.till", "cat catalogue.txt")
	local a = result(run(api, p, "7.till", "bin -d " .. codes.A))
	local b = result(run(api, p, "7.till", "hex -d " .. codes.B))
	local c = result(run(api, p, "7.till", "a1z26 -d " .. codes.C))
	local pw = string.lower(a .. b .. c)
	assert(has(run(api, p, "7.till", "checkout " .. pw), "slides open"), "checkout refused for " .. pw)
	handIn(api, p, flagIn(run(api, p, "7.till", "cat till/receipt.txt"), "receipt.txt"))
	return "password " .. pw
end

Solvers["8"] = function(api, p)
	useAt(api, p, "8.counter")
	local enc = lineAfter(run(api, p, "8.counter", "cat inbox/parcel.txt"), "Delivery note")
	local box, code = string.match(result(run(api, p, "8.counter", "base64 -d " .. enc)), "PO BOX (%d+) | collection code (%a+)")
	assert(box, "note did not decode")
	assert(has(run(api, p, "8.counter", "collect " .. box .. " " .. code), "hands over"), "collect refused")
	handIn(api, p, flagIn(run(api, p, "8.counter", "cat parcel/contents.txt"), "contents.txt"))
	return "box " .. box
end

Solvers["9"] = function(api, p)
	useAt(api, p, "9.doll")
	local layer = lineAfter(run(api, p, "9.doll", "cat doll.txt"), "Outer doll")
	layer = result(run(api, p, "9.doll", "base64 -d " .. layer))
	assert(string.match(layer, "^%x+$"), "second layer is not hex: " .. layer)
	layer = result(run(api, p, "9.doll", "hex -d " .. layer))
	layer = result(run(api, p, "9.doll", "rot13 " .. layer))
	local pw = string.match(layer, "the password is (%a+)")
	assert(pw, "last layer unreadable: " .. layer)
	assert(has(run(api, p, "9.doll", "open " .. pw), "opens"), "open refused")
	handIn(api, p, flagIn(run(api, p, "9.doll", "cat doll/core.txt"), "core.txt"))
	return "three layers peeled"
end

Solvers["10"] = function(api, p)
	local code = find(api.read("L10 Telegraph Office"), "TICKER TAPE\n(.+)")
	assert(code, "tape not readable")
	useAt(api, p, "10.key")
	run(api, p, "10.key", "cat log.txt")
	local w = string.lower(result(run(api, p, "10.key", "morse -d " .. code)))
	assert(has(run(api, p, "10.key", "send " .. w), "confirms"), "send refused for " .. w)
	handIn(api, p, flagIn(run(api, p, "10.key", "cat desk/telegram.txt"), "telegram.txt"))
	return "word " .. w
end

Solvers["B2"] = function(api, p)
	local hour = tonumber(find(api.read("B2 Clock Tower"), "TOWER TIME\n(%d+):%d+"))
	assert(hour, "clock not readable")
	useAt(api, p, "B2.belfry")
	assert(has(run(api, p, "B2.belfry", "cat note.txt"), "hour"), "keeper's note missing")
	local layer = lineAfter(run(api, p, "B2.belfry", "cat bell.txt"), "BELL ROPE TAG")
	layer = result(run(api, p, "B2.belfry", "hex -d " .. layer))
	layer = result(run(api, p, "B2.belfry", "base64 -d " .. layer))
	layer = result(run(api, p, "B2.belfry", "caesar " .. hour .. " " .. layer))
	local code = string.match(layer, "CODE (%u+)")
	assert(code, "last layer unreadable: " .. layer)
	assert(has(run(api, p, "B2.belfry", "ring " .. string.lower(code)), "BONG"), "ring refused")
	handIn(api, p, flagIn(run(api, p, "B2.belfry", "cat belfry/flag.txt"), "belfry/flag.txt"))
	return "shift " .. hour
end

-- Web Quarter: the solvers browse the simulated sites with curl, as a player would.
Solvers["11"] = function(api, p)
	useAt(api, p, "11.pos")
	local src = run(api, p, "11.pos", "curl /")
	local a = find(src, "part 1: (%w+)")
	local css = find(src, "href=\"(/[%w%.]+%.css)\"")
	local js = find(src, "src=\"(/[%w%.]+%.js)\"")
	assert(a and css and js, "source has no part 1 or no linked files")
	local b = find(run(api, p, "11.pos", "curl " .. css), "part 2: (%w+)")
	local c = find(run(api, p, "11.pos", "curl " .. js), "part 3: (%w+)")
	assert(b and c, "parts 2 and 3 not found")
	assert(has(run(api, p, "11.pos", "wifi " .. a .. b .. c), "Connected"), "wifi refused")
	handIn(api, p, flagIn(run(api, p, "11.pos", "cat wifi/welcome.txt"), "welcome.txt"))
	return "wifi " .. a .. b .. c
end

Solvers["12"] = function(api, p)
	useAt(api, p, "12.booth")
	local dir = find(run(api, p, "12.booth", "curl /robots.txt"), "Disallow: (/backstage%-%x+/)")
	assert(dir, "robots.txt has no backstage")
	local code = find(run(api, p, "12.booth", "curl " .. dir), "Band pass code: (%a+)")
	assert(code, "no pass code backstage")
	assert(has(run(api, p, "12.booth", "pass " .. code), "nods"), "pass refused")
	handIn(api, p, flagIn(run(api, p, "12.booth", "cat backstage/setlist.txt"), "setlist.txt"))
	return dir
end

Solvers["13"] = function(api, p)
	useAt(api, p, "13.counter")
	run(api, p, "13.counter", "curl /")
	assert(has(run(api, p, "13.counter", "cookies"), "admin=false"), "no admin cookie")
	run(api, p, "13.counter", "setcookie admin true")
	local code = find(run(api, p, "13.counter", "curl /admin"), "Secret recipe code: (%a+)")
	assert(code, "admin page still refuses")
	assert(has(run(api, p, "13.counter", "recipe " .. code), "slides out"), "recipe refused")
	handIn(api, p, flagIn(run(api, p, "13.counter", "cat tray/fortune.txt"), "fortune.txt"))
	return "cookie flipped"
end

Solvers["14"] = function(api, p)
	useAt(api, p, "14.door")
	local js = find(run(api, p, "14.door", "curl /"), "src=\"(/[%w%.]+%.js)\"")
	local code = run(api, p, "14.door", "curl " .. js)
	local first = find(code, "var first = \"(%a+)\"")
	local second = find(code, "var second = \"(%a+)\"")
	local number = find(code, "var number = (%d+)")
	assert(find(code, "second %+ first %+ number"), "check order not as expected")
	local pw = second .. first .. number
	assert(has(run(api, p, "14.door", "door " .. pw), "slides open"), "door refused")
	handIn(api, p, flagIn(run(api, p, "14.door", "cat vip/wristband.txt"), "wristband.txt"))
	return "password " .. pw
end

Solvers["15"] = function(api, p)
	useAt(api, p, "15.bar")
	run(api, p, "15.bar", "cat notice.txt")
	local out = run(api, p, "15.bar", "login \"admin' --\" x")
	assert(has(out, "back room"), "injection refused: " .. joined(out))
	handIn(api, p, flagIn(run(api, p, "15.bar", "cat backroom/safe.txt"), "safe.txt"))
	return "admin' --"
end

Solvers["B3"] = function(api, p)
	useAt(api, p, "B3.console")
	assert(find(run(api, p, "B3.console", "curl /robots.txt"), "Disallow: /old%-sessions/"), "robots.txt lacks the session log")
	local token = find(run(api, p, "B3.console", "curl /old-sessions/"), "admin%s+session=(%x+)")
	local cookie = find(run(api, p, "B3.console", "curl -i /"), "cookie ([%w_]+)")
	assert(token and cookie, "no token or cookie name")
	run(api, p, "B3.console", "setcookie " .. cookie .. " " .. token)
	assert(has(run(api, p, "B3.console", "curl /admin"), "Code search"), "admin panel refused")
	local rows = run(api, p, "B3.console", "curl \"/admin/search?q=x' OR '1'='1' --\"")
	local code
	for _, l in rows do
		local owner, c = string.match(l, "^(%a+)  (%S+)$")
		if owner and owner ~= "staff" then code = c end
	end
	assert(code, "hidden code not listed: " .. joined(rows))
	assert(has(run(api, p, "B3.console", "claim " .. code), "your colour"), "claim refused")
	handIn(api, p, flagIn(run(api, p, "B3.console", "cat spire/flag.txt"), "spire/flag.txt"))
	return "session reused, search injected"
end

-- Harbour: the solvers scan, connect and read captures with the network tools.
Solvers["16"] = function(api, p)
	local ip, port = find(api.read("L16 Port Authority"), "([%d%.]+)  port (%d+)")
	assert(ip, "customs sign not readable")
	useAt(api, p, "16.dock")
	local code = find(run(api, p, "16.dock", "nc " .. ip .. " " .. port), "clearance code is: (%a+)")
	assert(code, "customs gave no code")
	assert(has(run(api, p, "16.dock", "clear " .. code), "cleared"), "clear refused")
	handIn(api, p, flagIn(run(api, p, "16.dock", "cat cargo/manifest.txt"), "manifest.txt"))
	return ip .. ":" .. port
end

Solvers["17"] = function(api, p)
	useAt(api, p, "17.shack")
	local ip = find(run(api, p, "17.shack", "cat readme.txt"), "([%d%.]+%d)")
	local odd
	for _, l in run(api, p, "17.shack", "nmap " .. ip) do
		local port, svc = string.match(l, "^(%d+)/tcp%s+open%s+(%S+)")
		if port and svc ~= "ssh" and svc ~= "http" then odd = port end
	end
	assert(odd, "no unusual port found")
	local code = find(run(api, p, "17.shack", "nc " .. ip .. " " .. odd), "Unlock code: (%a+)")
	assert(has(run(api, p, "17.shack", "unlock " .. code), "pops open"), "unlock refused")
	handIn(api, p, flagIn(run(api, p, "17.shack", "cat vault/radio.txt"), "radio.txt"))
	return "port " .. odd
end

Solvers["18"] = function(api, p)
	useAt(api, p, "18.pier")
	local stream = find(run(api, p, "18.pier", "tcpdump captures/pier.pcap"), "stream (%d+)%s+TCP .-TELNET")
	assert(stream, "no telnet stream")
	local out = run(api, p, "18.pier", "follow captures/pier.pcap " .. stream)
	local user = find(out, "login: (%a+)")
	local pw = find(out, "Password: (%S+)")
	assert(user and pw, "login not in the stream")
	assert(has(run(api, p, "18.pier", "login " .. user .. " " .. pw), "welcome"), "login refused")
	handIn(api, p, flagIn(run(api, p, "18.pier", "cat control/flag.txt"), "control/flag.txt"))
	return "stream " .. stream
end

Solvers["19"] = function(api, p)
	local ship, year = find(api.read("L19 Wi-Fi Ferry"), "MV (%a+)%s+built (%d+)")
	assert(ship, "ship sign not readable")
	useAt(api, p, "19.ferry")
	assert(has(run(api, p, "19.ferry", "aircrack captures/ferry.cap wordlists/common.txt"), "not found"), "common list should fail")
	assert(has(run(api, p, "19.ferry", "cat notes.txt"), "name followed by the year"), "captain's habit missing")
	local key = string.lower(ship) .. year
	assert(has(run(api, p, "19.ferry", "aircrack captures/ferry.cap " .. key), "KEY FOUND"), "guess failed")
	assert(has(run(api, p, "19.ferry", "join " .. key), "Joined"), "join refused")
	handIn(api, p, flagIn(run(api, p, "19.ferry", "cat shared/ticket.txt"), "ticket.txt"))
	return "key " .. key
end

Solvers["20"] = function(api, p)
	useAt(api, p, "20.yard")
	local name = find(run(api, p, "20.yard", "dig dockyard.cc TXT"), "published at ([%w%.%-]+)")
	assert(name, "no pointer in the dockyard TXT")
	local target = find(run(api, p, "20.yard", "dig " .. name), "CNAME%s+([%w%.%-]+)")
	assert(target, "no CNAME")
	local key = find(run(api, p, "20.yard", "dig " .. target .. " TXT"), "crane%-key=(%a+)")
	assert(has(run(api, p, "20.yard", "crane " .. key), "swing"), "crane refused")
	handIn(api, p, flagIn(run(api, p, "20.yard", "cat container/contents.txt"), "contents.txt"))
	return target
end

Solvers["B4"] = function(api, p)
	useAt(api, p, "B4.lamp")
	local ip, port
	local current
	for _, l in run(api, p, "B4.lamp", "nmap 10.0.4.0/24") do
		current = string.match(l, "report for ([%d%.]+)") or current
		local pt = string.match(l, "^(%d+)/tcp%s+open%s+lampd")
		if pt then ip, port = current, pt end
	end
	assert(ip, "lampd not found by the scan")
	local stream = find(run(api, p, "B4.lamp", "tcpdump captures/keeper.pcap"), "stream (%d+)%s+TCP .-LAMPD")
	local pw = find(run(api, p, "B4.lamp", "follow captures/keeper.pcap " .. stream), "^PASS (%S+)")
	assert(pw, "password not in the capture")
	local code = find(run(api, p, "B4.lamp", "nc " .. ip .. " " .. port .. " PASS " .. pw), "LAMP CODE: (%a+)")
	assert(code, "lampd refused the password")
	assert(has(run(api, p, "B4.lamp", "beam " .. code), "blazes"), "beam refused")
	handIn(api, p, flagIn(run(api, p, "B4.lamp", "cat lamp/flag.txt"), "lamp/flag.txt"))
	return "lampd " .. ip .. ":" .. port
end

-- Forensics Lab: the solvers investigate with the evidence tools.
Solvers["21"] = function(api, p)
	useAt(api, p, "21.desk")
	local ip = find(run(api, p, "21.desk", "grep Accepted logs/auth.log"), "Accepted password for root from (%S+)")
	assert(ip, "no root login in the log")
	local fails = tonumber(result(run(api, p, "21.desk", "count " .. ip .. " logs/auth.log")))
	assert(fails and fails > 10, "the root login is not from the guessing address")
	assert(has(run(api, p, "21.desk", "report " .. ip), "Report filed"), "report refused")
	handIn(api, p, flagIn(run(api, p, "21.desk", "cat case/closed.txt"), "closed.txt"))
	return "attacker " .. ip
end

Solvers["22"] = function(api, p)
	useAt(api, p, "22.bench")
	local liar
	for _, l in run(api, p, "22.bench", "ls evidence") do
		for name in string.gmatch(l, "(%S+)") do
			local t = result(run(api, p, "22.bench", "file evidence/" .. name))
			if string.find(t, "Zip archive", 1, true) then liar = name end
		end
	end
	assert(liar, "no disguised archive found")
	local code = find(run(api, p, "22.bench", "unzip evidence/" .. liar), "Case code: (%w+)")
	assert(has(run(api, p, "22.bench", "case " .. code), "accepted"), "case refused")
	handIn(api, p, flagIn(run(api, p, "22.bench", "cat locker/flag.txt"), "locker/flag.txt"))
	return liar .. " is a zip"
end

Solvers["23"] = function(api, p)
	useAt(api, p, "23.plinth")
	local hexv
	for _, l in run(api, p, "23.plinth", "ls gallery") do
		for name in string.gmatch(l, "(%S+)") do
			hexv = hexv or find(run(api, p, "23.plinth", "exif gallery/" .. name), "Comment%s+: price tag %(hex%): (%x+)")
		end
	end
	assert(hexv, "no photo with a hidden price")
	local code = result(run(api, p, "23.plinth", "hex -d " .. hexv))
	assert(has(run(api, p, "23.plinth", "buy " .. code), "Sold"), "buy refused")
	handIn(api, p, flagIn(run(api, p, "23.plinth", "cat purchase/receipt.txt"), "receipt.txt"))
	return "price " .. code
end

Solvers["24"] = function(api, p)
	local title = find(api.read("L24 Stego Studio"), "NOW SHOWING%s+\"(%a+)\"")
	assert(title, "painting title not readable")
	useAt(api, p, "24.easel")
	assert(has(run(api, p, "24.easel", "strings studio/canvas.jpg"), "passphrase is the painting's title"), "no stego hint in strings")
	local code = find(run(api, p, "24.easel", "steghide extract studio/canvas.jpg " .. string.lower(title)), "Signature code: (%a+)")
	assert(code, "extraction failed")
	assert(has(run(api, p, "24.easel", "sign " .. code), "signed"), "sign refused")
	handIn(api, p, flagIn(run(api, p, "24.easel", "cat drawer/flag.txt"), "drawer/flag.txt"))
	return "title " .. title
end

Solvers["25"] = function(api, p)
	useAt(api, p, "25.rig")
	local inode = find(run(api, p, "25.rig", "fls disks/suspect.img"), "^%* r/r (%d+):")
	assert(inode, "no deleted file listed")
	local code = find(run(api, p, "25.rig", "icat disks/suspect.img " .. inode), "Recovery code: (%w+)")
	assert(has(run(api, p, "25.rig", "recover " .. code), "logged"), "recover refused")
	handIn(api, p, flagIn(run(api, p, "25.rig", "cat safe/flag.txt"), "safe/flag.txt"))
	return "inode " .. inode
end

Solvers["B5"] = function(api, p)
	useAt(api, p, "B5.lab")
	local name = find(run(api, p, "B5.lab", "grep upload logs/access.log"), "uploaded /evidence/(%S+)")
	assert(name, "no upload in the log")
	assert(has(run(api, p, "B5.lab", "file evidence/" .. name), "PNG"), "file type not revealed")
	local pass = find(run(api, p, "B5.lab", "exif evidence/" .. name), "steghide passphrase: (%a+)")
	assert(pass, "no passphrase in the metadata")
	local code = find(run(api, p, "B5.lab", "steghide extract evidence/" .. name .. " " .. pass), "LENS CODE: (%w+)")
	assert(has(run(api, p, "B5.lab", "focus " .. code), "focus over the city"), "focus refused")
	handIn(api, p, flagIn(run(api, p, "B5.lab", "cat lens/flag.txt"), "lens/flag.txt"))
	return name
end

-- Factory: the solvers read code and reverse it, as a player would.
local function unscramble(codes: string): string
	local out, i = {}, 0
	for n in string.gmatch(codes, "%d+") do
		table.insert(out, string.char(tonumber(n) - i))
		i += 1
	end
	return table.concat(out)
end

Solvers["26"] = function(api, p)
	useAt(api, p, "26.wheel")
	local key = find(run(api, p, "26.wheel", "strings bin/mill.bin"), "MILL_KEY=(%w+)")
	assert(key, "no key in strings")
	assert(has(run(api, p, "26.wheel", "start " .. key), "turns"), "start refused")
	handIn(api, p, flagIn(run(api, p, "26.wheel", "cat hopper/flag.txt"), "hopper/flag.txt"))
	return "key " .. key
end

Solvers["27"] = function(api, p)
	useAt(api, p, "27.door")
	local src = run(api, p, "27.door", "cat check.py")
	local a, b, c = find(src, "parts = %[\"(%a+)\", \"(%a+)\", \"(%a+)\"%]")
	local n = find(src, "number = (%d+) %* 2")
	assert(find(src, "parts%[2%] %+ parts%[0%] %+ str%(number%)"), "check shape changed")
	local num = result(run(api, p, "27.door", "calc " .. n .. " * 2"))
	local pw = c .. a .. num
	assert(has(run(api, p, "27.door", "unlock " .. pw), "swings open"), "unlock refused for " .. pw)
	handIn(api, p, flagIn(run(api, p, "27.door", "cat vault/flag.txt"), "vault/flag.txt"))
	return "password " .. pw
end

Solvers["28"] = function(api, p)
	useAt(api, p, "28.bench")
	assert(find(run(api, p, "28.bench", "cat gate.py"), "^ 3%s+if hash%(pw%)"), "the check is not on line 3")
	assert(has(run(api, p, "28.bench", "run gate.py guess"), "ACCESS DENIED"), "unpatched gate should refuse")
	run(api, p, "28.bench", "patch gate.py 3 if True:")
	local code = find(run(api, p, "28.bench", "run gate.py x"), "GATE OPEN: code (%a+)")
	assert(code, "patched gate did not open")
	assert(has(run(api, p, "28.bench", "open " .. code), "grinds open"), "open refused")
	handIn(api, p, flagIn(run(api, p, "28.bench", "cat yard/flag.txt"), "yard/flag.txt"))
	return "patched line 3"
end

Solvers["29"] = function(api, p)
	useAt(api, p, "29.line")
	local codes = find(run(api, p, "29.line", "cat scramble.py"), "as character codes: ([%d ]+)")
	assert(codes, "no stored codes")
	local nums, i = {}, 0
	for n in string.gmatch(codes, "%d+") do
		table.insert(nums, tostring(tonumber(n) - i))
		i += 1
	end
	local pw = result(run(api, p, "29.line", "fromcodes " .. table.concat(nums, " ")))
	assert(has(run(api, p, "29.line", "unlock " .. pw), "restarts"), "unlock refused for " .. pw)
	handIn(api, p, flagIn(run(api, p, "29.line", "cat output/flag.txt"), "output/flag.txt"))
	return "password " .. pw
end

Solvers["30"] = function(api, p)
	useAt(api, p, "30.furnace")
	run(api, p, "30.furnace", "cat keygen.py")
	local name = string.lower(find(run(api, p, "30.furnace", "cat licence.txt"), "Licence holder: (%S+)"))
	local total = 0
	for n in string.gmatch(result(run(api, p, "30.furnace", "chars " .. name)), "%d+") do total += tonumber(n) end
	local key = "FOUNDRY-" .. string.upper(string.reverse(name)) .. "-" .. result(run(api, p, "30.furnace", "calc " .. total .. " % 997"))
	assert(has(run(api, p, "30.furnace", "activate " .. key), "Licence accepted"), "key refused: " .. key)
	handIn(api, p, flagIn(run(api, p, "30.furnace", "cat casting/flag.txt"), "casting/flag.txt"))
	return "key " .. key
end

Solvers["B6"] = function(api, p)
	useAt(api, p, "B6.control")
	assert(has(run(api, p, "B6.control", "strings bin/stack.bin"), "vent.py"), "no hidden program named")
	run(api, p, "B6.control", "cat opt/maint/vent.py")
	run(api, p, "B6.control", "patch opt/maint/vent.py 3 if True:")
	local codes = find(run(api, p, "B6.control", "run opt/maint/vent.py"), "STACK CODE %(scrambled codes%): ([%d ]+)")
	assert(codes, "vent did not run")
	local code = unscramble(codes)
	assert(has(run(api, p, "B6.control", "vent " .. code), "steam roars"), "vent refused for " .. code)
	handIn(api, p, flagIn(run(api, p, "B6.control", "cat chimney/flag.txt"), "chimney/flag.txt"))
	return "code " .. code
end

-- Crypto Heights: the solvers do the cryptanalysis with the terminal tools.
local function period(t: string): string
	for k = 1, #t do
		local ok = true
		for i = k + 1, #t do
			if string.sub(t, i, i) ~= string.sub(t, i - k, i - k) then ok = false break end
		end
		if ok then return string.sub(t, 1, k) end
	end
	return t
end

Solvers["31"] = function(api, p)
	useAt(api, p, "31.server")
	local h = find(run(api, p, "31.server", "cat leak/users.db"), "^admin%s+(%x+)")
	assert(h, "no admin hash")
	local pw = find(run(api, p, "31.server", "hashcrack " .. h .. " wordlists/top40.txt"), "MATCH: %x+ = (%S+)")
	assert(pw, "hash not cracked")
	assert(has(run(api, p, "31.server", "login admin " .. pw), "Logged in"), "login refused")
	handIn(api, p, flagIn(run(api, p, "31.server", "cat admin/flag.txt"), "admin/flag.txt"))
	return "admin " .. pw
end

Solvers["32"] = function(api, p)
	useAt(api, p, "32.chair")
	local memo = result(run(api, p, "32.chair", "cat memo.txt"))
	local crib = "GREETINGS AGENT THE SECRET WORD IS "
	local from, to, seen = {}, {}, {}
	for i = 1, #crib do
		local cc, pc = string.sub(memo, i, i), string.sub(crib, i, i)
		if string.match(pc, "%u") and not seen[cc] then
			seen[cc] = true
			table.insert(from, cc)
			table.insert(to, string.lower(pc))
		end
	end
	local plain = result(run(api, p, "32.chair", "subst " .. table.concat(from) .. "=" .. table.concat(to) .. " " .. memo))
	local w = string.match(plain, "(%S+)$")
	assert(w and not string.find(w, "_"), "mapping incomplete: " .. plain)
	assert(has(run(api, p, "32.chair", "style " .. w), "nods"), "style refused")
	handIn(api, p, flagIn(run(api, p, "32.chair", "cat backroom/flag.txt"), "backroom/flag.txt"))
	return "word " .. w
end

Solvers["33"] = function(api, p)
	local name = find(api.read("L33 Vigenere Villa"), "PORTRAIT\n(%a+)")
	assert(name, "portrait not readable")
	useAt(api, p, "33.study")
	local letter = result(run(api, p, "33.study", "cat letter.txt"))
	local code = find(run(api, p, "33.study", "vigenere -d " .. name .. " " .. letter), "CODE IS (%u+)")
	assert(code, "decryption failed")
	assert(has(run(api, p, "33.study", "enter " .. code), "clicks open"), "enter refused")
	handIn(api, p, flagIn(run(api, p, "33.study", "cat safe/flag.txt"), "safe/flag.txt"))
	return "key " .. name
end

Solvers["34"] = function(api, p)
	useAt(api, p, "34.ticker")
	local hexv = result(run(api, p, "34.ticker", "cat ledger.txt"))
	local stream = find(run(api, p, "34.ticker", "xor " .. hexv .. " TRADE"), "^text: (.+)$")
	local key = period(string.sub(stream, 1, 5))
	local code = find(run(api, p, "34.ticker", "xor " .. hexv .. " " .. key), "TRADE CODE (%u+) CONFIRMED")
	assert(code, "decryption failed with key " .. key)
	assert(has(run(api, p, "34.ticker", "settle " .. code), "settled"), "settle refused")
	handIn(api, p, flagIn(run(api, p, "34.ticker", "cat slip/flag.txt"), "slip/flag.txt"))
	return "key " .. key
end

Solvers["35"] = function(api, p)
	useAt(api, p, "35.roof")
	local key = run(api, p, "35.roof", "cat public.key")
	local n, e = find(key, "n = (%d+)"), find(key, "e = (%d+)")
	local c = find(run(api, p, "35.roof", "cat message.enc"), "c = (%d+)")
	local pf, qf = find(run(api, p, "35.roof", "factor " .. n), "= (%d+) x (%d+)")
	local phi = result(run(api, p, "35.roof", "calc (" .. pf .. " - 1) * (" .. qf .. " - 1)"))
	local d = result(run(api, p, "35.roof", "modinv " .. e .. " " .. phi))
	local m = result(run(api, p, "35.roof", "powmod " .. c .. " " .. d .. " " .. n))
	assert(has(run(api, p, "35.roof", "unlock " .. m), "unlocks"), "unlock refused for " .. m)
	handIn(api, p, flagIn(run(api, p, "35.roof", "cat roof/flag.txt"), "roof/flag.txt"))
	return string.format("n=%s, m=%s", n, m)
end

Solvers["B7"] = function(api, p)
	local public = find(api.read("B7 Cipher Spire"), "message 1 %(broadcast%):\n(.+)$")
	assert(public, "status board not readable")
	useAt(api, p, "B7.spire")
	local c1 = result(run(api, p, "B7.spire", "cat intercept1.hex"))
	local c2 = result(run(api, p, "B7.spire", "cat intercept2.hex"))
	local stream = find(run(api, p, "B7.spire", "xor " .. c1 .. " " .. public), "^text: (.+)$")
	local key = period(stream)
	local code = find(run(api, p, "B7.spire", "xor " .. c2 .. " " .. key), "SPIRE CODE IS (%u+)")
	assert(code, "message 2 did not decrypt with " .. key)
	assert(has(run(api, p, "B7.spire", "crown " .. code), "crowns you"), "crown refused")
	handIn(api, p, flagIn(run(api, p, "B7.spire", "cat crown/flag.txt"), "crown/flag.txt"))
	return "key " .. key
end

-- Vault District: each solver chains what the district teaches.
local function convertChar(api, p, sid: string, v: string): string
	if string.match(v, "^'.'$") then return string.sub(v, 2, 2) end
	local ch = find(run(api, p, sid, "convert " .. v), "char (.)$")
	assert(ch, "convert failed for " .. v)
	return ch
end
-- Undo a shuffle by probing it: the probe's letter at i says which position landed at i.
local function unshuffle(api, p, sid: string, stored: string): string
	local alphabet = string.sub("abcdefghijklmnopqrstuvwxyz", 1, #stored)
	local probe = result(run(api, p, sid, "scramble " .. alphabet))
	assert(#probe == #stored, "probe failed: " .. probe)
	local out = table.create(#stored, "?")
	for i = 1, #stored do
		out[string.byte(probe, i) - 96] = string.sub(stored, i, i)
	end
	return table.concat(out)
end

Solvers["36"] = function(api, p)
	useAt(api, p, "36.door")
	local password = ""
	for _, l in run(api, p, "36.door", "cat VaultDoor.java") do
		local body = string.match(l, "^%s*(.-),%s+//")
		if body then
			for v in string.gmatch(body, "[^,%s]+") do password ..= convertChar(api, p, "36.door", v) end
		end
	end
	assert(#password == 16, "read " .. #password .. " bytes")
	assert(has(run(api, p, "36.door", "open " .. password), "swings open"), "open refused for " .. password)
	handIn(api, p, flagIn(run(api, p, "36.door", "cat vault/flag.txt"), "vault/flag.txt"))
	return "password " .. password
end

Solvers["37"] = function(api, p)
	useAt(api, p, "37.safe")
	local stored = find(run(api, p, "37.safe", "cat SafeDoor.java"), 'equals%("(%a+)"%)')
	assert(stored, "no stored string")
	local password = unshuffle(api, p, "37.safe", stored)
	assert(has(run(api, p, "37.safe", "open " .. password), "pops open"), "open refused for " .. password)
	handIn(api, p, flagIn(run(api, p, "37.safe", "cat safe/flag.txt"), "safe/flag.txt"))
	return "password " .. password
end

Solvers["38"] = function(api, p)
	useAt(api, p, "38.stage")
	run(api, p, "38.stage", "cat singer.py")
	local code = find(run(api, p, "38.stage", "sing hey;RETURN 0"), "encore code is (%a+)")
	assert(code, "secret verse not sung")
	assert(has(run(api, p, "38.stage", "encore " .. code), "plays the encore"), "encore refused")
	handIn(api, p, flagIn(run(api, p, "38.stage", "cat backstage/flag.txt"), "backstage/flag.txt"))
	return "code " .. code
end

Solvers["39"] = function(api, p)
	useAt(api, p, "39.teller")
	run(api, p, "39.teller", "cat rules.txt")
	local lo, hi, tries = 1, 1000000, 0
	while true do
		tries += 1
		assert(tries <= 20, "binary search took more than 20 guesses")
		local mid = (lo + hi) // 2
		local out = run(api, p, "39.teller", "guess " .. mid)
		if has(out, "CORRECT") then break end
		if has(out, "HIGHER") then lo = mid + 1 elseif has(out, "LOWER") then hi = mid - 1 else error("no reply: " .. joined(out)) end
	end
	assert(has(run(api, p, "39.teller", "withdraw"), "rolls aside"), "withdraw refused")
	handIn(api, p, flagIn(run(api, p, "39.teller", "cat vault/flag.txt"), "vault/flag.txt"))
	return "found in " .. tries .. " guesses"
end

Solvers["40"] = function(api, p)
	useAt(api, p, "40.gate")
	local b64 = find(run(api, p, "40.gate", "cat intercom.log"), "^%s*([%w%+/]+=*)$")
	assert(b64, "no encoded code in the log")
	local gate = find(run(api, p, "40.gate", "base64 -d " .. b64), "GATE CODE (%d+)")
	assert(has(run(api, p, "40.gate", "gate " .. gate), "swings open"), "gate refused")
	useAt(api, p, "40.study")
	local h = find(run(api, p, "40.study", "cat butler.hash"), "^butler%s+(%x+)")
	assert(h, "no butler hash")
	local pw = find(run(api, p, "40.study", "hashcrack " .. h .. " wordlists/staff.txt"), "MATCH: %x+ = (%S+)")
	assert(pw, "butler hash not cracked")
	assert(has(run(api, p, "40.study", "login butler " .. pw), "Logged in"), "study login refused")
	useAt(api, p, "40.vault")
	local hexv = result(run(api, p, "40.vault", "cat combination.hex"))
	local combo = find(run(api, p, "40.vault", "xor " .. hexv .. " " .. pw), "COMBINATION (%d+)")
	assert(combo, "combination did not decrypt")
	assert(has(run(api, p, "40.vault", "open " .. combo), "swings wide"), "vault refused")
	handIn(api, p, flagIn(run(api, p, "40.vault", "cat vault/flag.txt"), "vault/flag.txt"))
	return string.format("gate %s, butler %s, combo %s", gate, pw, combo)
end

Solvers["B8"] = function(api, p)
	useAt(api, p, "B8.door")
	local list = find(run(api, p, "B8.door", "cat Strongroom.java"), "expected = { (.-) };")
	assert(list, "no expected bytes")
	local stored = ""
	for v in string.gmatch(list, "[^,%s]+") do stored ..= convertChar(api, p, "B8.door", v) end
	local password = unshuffle(api, p, "B8.door", stored)
	assert(has(run(api, p, "B8.door", "unlock " .. password), "grinds open"), "door refused " .. password)
	run(api, p, "B8.door", "cat sign.py")
	local sig = find(run(api, p, "B8.door", "cat transfers/approved.txt"), "signature: (%x+)")
	assert(sig, "no approved signature")
	local forged = find(run(api, p, "B8.door", "forge " .. sig .. " PAY 1000000 TO " .. string.upper(p.Name)), "MATCH after %d+ tries: (.-)   %(sig")
	assert(forged, "forge found nothing")
	assert(has(run(api, p, "B8.door", "transfer " .. forged), "Signature accepted"), "transfer refused: " .. forged)
	handIn(api, p, flagIn(run(api, p, "B8.door", "cat innervault/flag.txt"), "innervault/flag.txt"))
	return "forged " .. forged
end

-- Apex Tower: three terminals, each skill from a different district.
Solvers["F"] = function(api, p)
	local factor = find(api.read("F Apex Lobby"), "safety factor (%d+)")
	assert(factor, "inspection plaque not readable")
	useAt(api, p, "F.lobby")
	local b64 = find(run(api, p, "F.lobby", "grep elevator access.log"), "token=(%S+)")
	assert(b64, "no override in the log")
	local token = result(run(api, p, "F.lobby", "base64 -d " .. b64))
	assert(string.match(token, "^%u+$"), "token did not decode: " .. token)
	assert(has(run(api, p, "F.lobby", "override " .. token), "Override accepted"), "override refused")
	useAt(api, p, "F.lift")
	run(api, p, "F.lift", "cat lift.py")
	local codes = result(run(api, p, "F.lift", "chars " .. token))
	local sum = result(run(api, p, "F.lift", "calc " .. (string.gsub(codes, " ", " + "))))
	local code = result(run(api, p, "F.lift", "calc " .. sum .. " * " .. factor .. " % 9973"))
	assert(has(run(api, p, "F.lift", "ride " .. code), "shoots up"), "ride refused for " .. code)
	useAt(api, p, "F.core")
	local msg = result(run(api, p, "F.core", "cat core.msg"))
	local phrase = find(run(api, p, "F.core", "vigenere -d " .. token .. " " .. msg), "PHRASE IS (%u+)")
	assert(phrase, "message did not decrypt")
	assert(has(run(api, p, "F.core", "shutdown " .. phrase), "Cyber City is free"), "shutdown refused")
	local out = handIn(api, p, flagIn(run(api, p, "F.core", "cat crown/flag.txt"), "crown/flag.txt"))
	assert(has(out, "You beat Cyber City"), "no finale at HQ")
	return string.format("token %s, code %s, phrase %s", token, code, phrase)
end

return function(api)
	local p = api.players()[1]
	assert(p and p.Character, "start a playtest with one player first")
	-- Type at a human pace: the server's rate limit (4 lines a second) drops anything faster.
	local rawType = api.type
	api.type = function(...)
		task.wait(0.3)
		return rawType(...)
	end
	api.waitLoaded(p)
	api.reset(p)
	local report, passed, failed = {}, 0, 0
	for _, id in api.chain() do
		local solve = Solvers[id]
		if solve then
			local ok, res = pcall(solve, api, p)
			if ok then
				passed += 1
				table.insert(report, "PASS " .. id .. ": " .. tostring(res))
			else
				failed += 1
				table.insert(report, "FAIL " .. id .. ": " .. tostring(res))
				break -- later challenges need this one
			end
		end
	end
	local st = api.state(p)
	table.insert(report, 1, string.format("harness: %d passed, %d failed; next challenge %s", passed, failed, tostring(st and st.next)))
	return table.concat(report, "\n")
end
