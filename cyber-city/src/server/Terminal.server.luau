-- Terminal: the in-game hacking shell. The client only sends a line of text; every command,
-- file, password and flag lives here on the server.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")

local Levels = require(script.Parent:WaitForChild("Levels"))
local C = require(script.Parent:WaitForChild("Cipher"))
local Progress = require(script.Parent:WaitForChild("Progress"))
local World = require(script.Parent:WaitForChild("World"))
local Tower = require(script.Parent:WaitForChild("Tower"))
local Taxi = require(script.Parent:WaitForChild("Taxi"))
local Chase = require(script.Parent:WaitForChild("Chase"))
local remotes = RS:WaitForChild("CyberCityRemotes")

World.toast = function(p, text, kind) remotes.Toast:FireClient(p, text, kind) end
Progress.init(remotes)

local HELP = table.concat({
	"help                       this list",
	"missions                   your missions and progress",
	"hint                       a hint for this device",
	"ls  /  cat <file>          list and read files",
	"scan                       find other devices on this network",
	"connect <device>           jump to a device ('disconnect' to come back)",
	"login <user> <password>    log in to this device",
	"unlock <code>              enter a code on a lock",
	"decode b64|rot13|hex|bin <text>",
	"caesar <shift> <text>      shift every letter (try negative numbers)",
	"hash <text>                one-way hash of some text",
	"access                     scan your agent badge on a badge reader",
	"cut <colour>               cut a wire (careful...)",
	"curl <path>                fetch a page from this device's web server",
	"cookie <name>=<value>      set a cookie that curl sends from now on",
	"grep <word> <file>         show only the lines of a file containing a word",
	"sniff  /  replay <code>    listen to radio key fobs / send a code again",
	"stops  /  ride <stop>      the self-driving taxi ('turbo on' for techs)",
	"nmap  /  nc <port> [pass]  scan for open ports / talk to one",
	"peel b64|hex|rot13|bin     unwrap one layer of a parcel ('peel reset')",
	"file / strings / unzip <f> what a file really is / its text / open a zip",
	"pcap  /  follow <n>        list captured packets / show one",
	"exif <img>  /  steghide <img> <pass>   photo details / hidden message",
	"guess <number>             guess the vault's number",
	"vigenere <key> <text>      decrypt a Vigenere cipher",
	"submit <FLAG{...}>         hand in a flag (Cyber HQ only)",
	"whoami  /  clear  /  exit",
}, "\n")

local sessions = {}

local function words(line)
	local t = {}
	for w in line:gmatch("%S+") do table.insert(t, w) end
	return t
end

local function after(line, n)
	-- everything after the first n words, spaces kept
	local pattern = "^%s*" .. string.rep("%S+%s+", n) .. "(.*)$"
	return line:match(pattern)
end

local function run(p, s, line)
	local h = Levels.hosts[s.host]
	local a = words(line)
	local cmd = (a[1] or ""):lower()
	if cmd == "replay" then
		if not h.sniff then return "replay: there is no radio here." end
		a = { "unlock", ((after(line, 1) or ""):gsub("%s+", ""):lower()) }
		if a[2] == "" then return "usage: replay <code>   e.g. replay 1234 abcd" end
		cmd = "unlock"
	end

	if cmd == "help" then
		return HELP
	elseif cmd == "whoami" then
		return p.Name .. "  |  " .. Progress.rank(p) .. "  |  " .. Progress.xp(p) .. " XP"
	elseif cmd == "missions" then
		return Progress.missionText(p)
	elseif cmd == "hint" then
		return h.hint or "No hint for this device."
	elseif cmd == "ls" then
		local names = {}
		for n in h.files or {} do table.insert(names, n) end
		for n in (s.extracted and s.extracted[s.host]) or {} do table.insert(names, n) end
		if h.protectedFiles then
			if s.auth[s.host] then
				for n in h.protectedFiles do table.insert(names, n) end
			else
				table.insert(names, "(more files hidden: login required)")
			end
		end
		table.sort(names)
		return #names > 0 and table.concat(names, "\n") or "(no files)"
	elseif cmd == "cat" then
		local f = a[2]
		if not f then return "usage: cat <file>" end
		local body = (h.files or {})[f] or ((s.extracted and s.extracted[s.host]) or {})[f]
		if not body and h.protectedFiles and h.protectedFiles[f] then
			if not s.auth[s.host] then return "Permission denied. Log in first." end
			body = h.protectedFiles[f]
		end
		if body and h.bomb and f == "bomb.txt" then body = body .. "\n\n" .. Tower.arm(p) end
		return body or ("cat: " .. f .. ": no such file")
	elseif cmd == "scan" then
		local base = Levels.hosts[s.base]
		if not base.network then return "Scanning... no other devices found." end
		local out = { "Scanning the local network ..." }
		for _, n in base.network do
			table.insert(out, string.format("  %-15s %s", Levels.hosts[n].ip or "?", n))
		end
		table.insert(out, "Try: connect <device>")
		return table.concat(out, "\n")
	elseif cmd == "connect" then
		local base = Levels.hosts[s.base]
		local target = a[2] and a[2]:lower()
		if target and base.network and table.find(base.network, target) then
			s.host = target
			local t = Levels.hosts[target]
			return "Connected to " .. t.title .. "\n" .. t.banner
		end
		return "connect: no route to that device. Try 'scan'."
	elseif cmd == "disconnect" then
		s.host = s.base
		return "Back on " .. Levels.hosts[s.base].title
	elseif cmd == "login" and h.sql then
		-- the bank builds its SQL query straight from what you type (that's the bug)
		local u, pw = a[2], after(line, 2)
		if not u or not pw or pw == "" then return "usage: login <username> <password>" end
		local query = "SELECT * FROM users WHERE username='" .. u .. "' AND password='" .. pw .. "'"
		local q = query:lower()
		local text = "Running: " .. query .. "\n"
		if q:find("'%s*or%s*'?1'?%s*=%s*'?1") or q:find("'%s*%-%-") or q:find("'%s*#") then
			s.auth[s.host] = true
			return text .. "1 row returned.\n" .. h.successText
		end
		return text .. "0 rows returned. Login failed."
	elseif cmd == "login" or cmd == "unlock" then
		local isLogin = cmd == "login"
		if isLogin and not h.users then return "This device has no login." end
		if not isLogin and not h.code then return "There is no lock here." end
		if os.clock() < (s.lock[s.host] or 0) then
			return "LOCKED OUT. Try again in " .. math.ceil(s.lock[s.host] - os.clock()) .. "s."
		end
		if not isLogin and h.trapCodes and a[2] and table.find(h.trapCodes, a[2]) then
			task.defer(Tower.trap, h.trapCodeTrap, p)
			return "Code accepted... wait. That's not the lift. The vents are hissing!"
		end
		local ok
		if isLogin then
			if not a[2] or not a[3] then return "usage: login <user> <password>" end
			ok = h.users[a[2]] ~= nil and h.users[a[2]] == a[3]
		else
			if not a[2] then return "usage: unlock <code>" end
			ok = a[2] == h.code
		end
		if ok then
			s.auth[s.host] = true
			s.fails[s.host] = 0
			if h.onSuccess then World.action(h.onSuccess, p) end
			return (isLogin and ("Access granted. Welcome, " .. a[2] .. ".") or "Click. Unlocked.") .. (h.successText and ("\n" .. h.successText) or "")
		end
		s.fails[s.host] = (s.fails[s.host] or 0) + 1
		if s.fails[s.host] >= 3 then
			s.fails[s.host] = 0
			s.lock[s.host] = os.clock() + 20
			if h.trap then task.defer(World.trap, h.trap, p) end
			return "Access denied. Three strikes: LOCKOUT for 20 seconds."
		end
		return "Access denied. (" .. s.fails[s.host] .. "/3 before lockout)"
	elseif cmd == "decode" then
		local kind = (a[2] or ""):lower()
		local text = after(line, 2)
		if not text or text == "" then return "usage: decode b64|rot13|hex <text>" end
		if kind == "b64" or kind == "base64" then return C.b64dec(text) end
		if kind == "rot13" then return C.rot13(text) end
		if kind == "hex" then return C.hexdec(text) end
		if kind == "bin" or kind == "binary" then return C.bindec(text) end
		return "decode: unknown type '" .. kind .. "' (b64, rot13, hex, bin)"
	elseif cmd == "caesar" then
		local n = tonumber(a[2])
		local text = after(line, 2)
		if not n or not text or text == "" then return "usage: caesar <shift> <text>   e.g. caesar -3 khoor" end
		return C.caesar(text, n)
	elseif cmd == "hash" then
		local text = after(line, 1)
		if not text or text == "" then return "usage: hash <text>" end
		return C.hash(text)
	elseif cmd == "access" then
		if not h.requires then return "There is no badge reader here." end
		local missing = Progress.missing(p, h.requires)
		if #missing > 0 then return "ACCESS DENIED. Clear these first: " .. table.concat(missing, ", ") end
		s.auth[s.host] = true
		if h.onSuccess then World.action(h.onSuccess, p) end
		return "Badge accepted." .. (h.successText and ("\n" .. h.successText) or "")
	elseif cmd == "cut" then
		if not h.bomb then return "There is nothing to cut here." end
		local colour = (a[2] or ""):lower()
		if colour == "" then return "usage: cut <colour>" end
		local ok, msg = Tower.cut(p, colour, h.bomb)
		if ok == nil then return msg end
		if not ok then return "*** BOOM ***" end
		s.auth[s.host] = true
		if h.onSuccess then World.action(h.onSuccess, p) end
		return "Snip. The timer stops. Bomb defused!" .. (h.successText and ("\n" .. h.successText) or "")
	elseif cmd == "curl" then
		if not h.pages then return "curl: there is no web server on this device." end
		local path = (a[2] or "/"):gsub("^https?://[^/]+", "")
		if path == "" then path = "/" end
		local page = h.pages[path]
		if not page then return "404 Not Found: " .. path end
		if type(page) == "table" then
			local jar = (s.cookies and s.cookies[s.host]) or {}
			if page.cookie and jar[page.cookie[1]] ~= page.cookie[2] then return page.denied end
			return page.body
		end
		return page
	elseif cmd == "cookie" then
		if not h.pages then return "cookie: there is no website here." end
		local k, v = (a[2] or ""):match("^([%w_]+)=([%w_]+)$")
		if not k then return "usage: cookie <name>=<value>   e.g. cookie theme=dark" end
		s.cookies = s.cookies or {}
		s.cookies[s.host] = s.cookies[s.host] or {}
		s.cookies[s.host][k] = v
		return "Cookie set: " .. k .. "=" .. v .. "  (curl sends it from now on)"
	elseif cmd == "grep" then
		local word, f = a[2], a[3]
		if not word or not f then return "usage: grep <word> <file>" end
		local body = (h.files or {})[f]
		if not body then return "grep: " .. f .. ": no such file" end
		local hits = {}
		for ln in (body .. "\n"):gmatch("(.-)\n") do
			if ln:lower():find(word:lower(), 1, true) then table.insert(hits, ln) end
		end
		return #hits > 0 and table.concat(hits, "\n") or "(no matches)"
	elseif cmd == "nmap" then
		if not h.ports then return "nmap: nothing to scan on this device." end
		local list = {}
		for port in h.ports do table.insert(list, port) end
		table.sort(list)
		local out = { "Scanning " .. (h.ip or "this device") .. " ...", "PORT     STATE  SERVICE" }
		for _, port in list do table.insert(out, string.format("%-8s open   %s", port, h.ports[port].name)) end
		return table.concat(out, "\n")
	elseif cmd == "nc" then
		if not h.ports then return "nc: nothing to connect to here." end
		local port = tonumber(a[2])
		local svc = port and h.ports[port]
		if not svc then return "nc: connection refused" end
		if svc.password then
			if not a[3] then return svc.banner end
			if a[3] ~= svc.password then return "Wrong password. Connection closed." end
			return svc.success
		end
		return svc.banner
	elseif cmd == "peel" then
		if not h.parcel then return "There's no parcel here." end
		s.parcels = s.parcels or {}
		local kind = (a[2] or ""):lower()
		if kind == "reset" then s.parcels[s.host] = nil return "The wrapping is back on:\n" .. h.parcel end
		local fn = ({ b64 = C.b64dec, base64 = C.b64dec, hex = C.hexdec, rot13 = C.rot13, bin = C.bindec, binary = C.bindec })[kind]
		if not fn then return "usage: peel b64|hex|rot13|bin   (or: peel reset)" end
		local out = fn(s.parcels[s.host] or h.parcel)
		s.parcels[s.host] = out
		return out
	elseif cmd == "file" or cmd == "strings" or cmd == "unzip" then
		local f = a[2]
		if not f then return "usage: " .. cmd .. " <name>" end
		local mine = (s.extracted and s.extracted[s.host]) or {}
		local exists = (h.files and h.files[f]) or mine[f]
		if not exists then return cmd .. ": " .. f .. ": no such file" end
		if cmd == "file" then return f .. ": " .. ((h.kinds and h.kinds[f]) or "ASCII text") end
		if cmd == "strings" then return (h.strings and h.strings[f]) or exists end
		local zip = h.zips and h.zips[f]
		if not zip then return "unzip: " .. f .. ": not a zip archive" end
		s.extracted = s.extracted or {}
		s.extracted[s.host] = s.extracted[s.host] or {}
		local names = {}
		for name, body in zip do s.extracted[s.host][name] = body table.insert(names, "  inflating: " .. name) end
		table.sort(names)
		return "Archive: " .. f .. "\n" .. table.concat(names, "\n")
	elseif cmd == "pcap" then
		if not h.pcap then return "pcap: no capture on this device." end
		local out = { "No.  Info" }
		for i, pk in h.pcap do table.insert(out, string.format("%-4d %s", i, pk[1])) end
		table.insert(out, "Try: follow <number>")
		return table.concat(out, "\n")
	elseif cmd == "follow" then
		if not h.pcap then return "follow: no capture on this device." end
		local pk = h.pcap[tonumber(a[2]) or 0]
		return pk and pk[2] or "usage: follow <packet number>"
	elseif cmd == "exif" then
		if not h.exif then return "exif: no images here." end
		return (a[2] and h.exif[a[2]]) or "usage: exif <image>"
	elseif cmd == "steghide" then
		if not h.steg then return "steghide: no images here." end
		if not a[2] or not a[3] then return "usage: steghide <image> <passphrase>" end
		if not (h.exif and h.exif[a[2]]) then return "steghide: " .. a[2] .. ": no such image" end
		if a[2] ~= h.steg.file then return "steghide: could not extract any data with that passphrase!" end
		if a[3]:lower() ~= h.steg.pass:lower() then return "steghide: could not extract any data with that passphrase!" end
		return h.steg.text
	elseif cmd == "guess" then
		local g = h.guess
		if not g then return "There's nothing to guess here." end
		local n = tonumber(a[2])
		if not n then return "usage: guess <number>" end
		s.guesses = s.guesses or {}
		local st = s.guesses[s.host]
		if not st then st = { target = math.random(1, g.max), left = g.tries } s.guesses[s.host] = st end
		st.left -= 1
		if n == st.target then
			s.guesses[s.host] = nil
			s.auth[s.host] = true
			return h.successText
		end
		local dir = n < st.target and "HIGHER" or "LOWER"
		if st.left <= 0 then
			s.guesses[s.host] = nil
			return dir .. ". Out of guesses! The vault scrambles to a NEW number. Start again."
		end
		return dir .. "   (" .. st.left .. " guesses left)"
	elseif cmd == "vigenere" then
		local key, text = a[2], after(line, 2)
		if not key or not text or text == "" then return "usage: vigenere <key> <text>" end
		return C.vigenere(text, key, true)
	elseif cmd == "sniff" then
		return h.sniff or "sniff: there is no radio here."
	elseif cmd == "stops" or cmd == "ride" or cmd == "turbo" then
		if not h.taxi then return "There's no taxi here." end
		if cmd == "stops" then return Taxi.stopsText() end
		if cmd == "ride" then return Taxi.ride(p, a[2]) end
		if not s.auth[s.host] then return "turbo: service technicians only. Log in first." end
		return Taxi.turbo(a[2])
	elseif cmd == "secrets" and p.UserId == game.CreatorId then
		-- the place owner only: this server's random answers
		return Levels.secretsText()
	elseif cmd == "submit" then
		if not h.hq then return "Flags are handed in at Cyber HQ." end
		if not a[2] then return "usage: submit FLAG{...}" end
		return Progress.submit(p, a[2])
	end
	return "Unknown command '" .. cmd .. "'. Type 'help'."
end

local function near(p, part)
	local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and (root.Position - part.Position).Magnitude < 16
end

for _, t in CS:GetTagged("Terminal") do
	local host = t:GetAttribute("Host")
	local info = Levels.hosts[host]
	if info then
		local pr = Instance.new("ProximityPrompt")
		pr.ActionText = t:GetAttribute("PromptText") or "Use terminal"
		pr.ObjectText = info.title
		pr.MaxActivationDistance = 8
		pr.RequiresLineOfSight = false
		pr.Parent = t
		pr.Triggered:Connect(function(p)
			sessions[p] = sessions[p] or { auth = {}, fails = {}, lock = {}, last = 0 }
			local s = sessions[p]
			-- each step has to be earned in order: a device after a locked door ignores anyone who skipped the door
			if info.after and not s.auth[info.after] then
				remotes.Toast:FireClient(p, "This device ignores you. Get in the proper way first.", "alarm")
				return
			end
			s.base, s.host, s.part = host, host, t
			remotes.OpenTerminal:FireClient(p, info.title, info.banner)
		end)
	end
end

remotes.Terminal.OnServerInvoke = function(p, line)
	if typeof(line) ~= "string" or #line > 200 then return "Input too long." end
	local s = sessions[p]
	if not s or not s.part or not near(p, s.part) then return "Connection lost. Walk back to the terminal." end
	if os.clock() - s.last < 0.15 then return "Slow down." end
	s.last = os.clock()
	local ok, out = pcall(run, p, s, line)
	if ok and type(out) == "string" and not Levels.hosts[s.host].hq then
		Progress.notice(p, out)
		if out:find("FLAG{", 1, true) then Chase.flagSeen(p, out, s.part) end
	end
	return ok and out or "Error running that command."
end

Players.PlayerRemoving:Connect(function(p) sessions[p] = nil end)
