-- A small simulated network for the Harbour: hosts with open ports and services, DNS records,
-- packet captures and a Wi-Fi handshake. The terminal gets nmap, nc, dig, tcpdump, follow and
-- aircrack. Each level supplies its own network through a function net(ctx, S).
--
-- net(ctx, S) -> {
--   hosts = { [ip]: { name = string, ports = { [port]: { service = string, reply = (ctx, msg) -> string } } } },
--   dns = { [name]: { A = ip?, CNAME = name?, TXT = { string }? } },
--   captures = { [file]: { packets = { string }, streams = { [n]: string } } },
--   handshakes = { [file]: { ssid = string, key = string } },
--   wordlists = { [file]: { string } },
-- }
local NetSim = {}

local function base(path: string?): string
	return string.match(path or "", "([^/]+)$") or ""
end

-- Expands "10.0.4.0/24" to every host the network has in that /24; a plain IP to itself.
local function targets(net, arg: string): { string }
	local prefix = string.match(arg, "^(%d+%.%d+%.%d+)%.0/24$")
	if not prefix then return { arg } end
	local list = {}
	for ip in net.hosts or {} do
		if string.sub(ip, 1, #prefix + 1) == prefix .. "." then table.insert(list, ip) end
	end
	table.sort(list, function(a, b)
		return tonumber(string.match(a, "(%d+)$")) < tonumber(string.match(b, "(%d+)$"))
	end)
	return list
end

function NetSim.tools(netFn)
	local function net(ctx) return netFn(ctx, ctx.shell.deps.Secrets) end
	return {
		nmap = function(ctx, args)
			if not args[1] then ctx:say("usage: nmap <ip>   or   nmap <a.b.c.0/24> to scan a whole network") return end
			local n = net(ctx)
			local list = targets(n, args[1])
			local found = 0
			for _, ip in list do
				local h = n.hosts and n.hosts[ip]
				if h then
					found += 1
					ctx:say("Nmap scan report for " .. ip .. (h.name and (" (" .. h.name .. ")") or ""))
					ctx:say("PORT      STATE  SERVICE")
					local ports = {}
					for port in h.ports do table.insert(ports, port) end
					table.sort(ports)
					for _, port in ports do ctx:say(string.format("%-9s open   %s", port .. "/tcp", h.ports[port].service)) end
				end
			end
			if found == 0 then ctx:say("Nmap done: 0 hosts up.") end
			if n.onScan then n.onScan(ctx, args[1]) end
		end,
		nc = function(ctx, args)
			local ip, port = args[1], tonumber(args[2])
			if not ip or not port then ctx:say("usage: nc <ip> <port> [message]") return end
			local h = net(ctx).hosts[ip]
			local svc = h and h.ports[port]
			if not svc then ctx:say("nc: connect to " .. ip .. " port " .. tostring(port) .. " failed: Connection refused") return end
			local msg = table.concat(args, " ", 3)
			ctx:say(svc.reply(ctx, msg))
		end,
		dig = function(ctx, args)
			local name, kind = args[1], string.upper(args[2] or "A")
			if not name then ctx:say("usage: dig <name> [A|TXT|CNAME]") return end
			local rec = (net(ctx).dns or {})[string.lower(name)]
			ctx:say(";; QUESTION: " .. name .. " " .. kind)
			if not rec then ctx:say(";; status: NXDOMAIN (no such name)") return end
			ctx:say(";; ANSWER:")
			if rec.CNAME then ctx:say(name .. "  CNAME  " .. rec.CNAME) end
			if kind == "A" and rec.A then ctx:say(name .. "  A  " .. rec.A) end
			if kind == "TXT" then
				for _, t in rec.TXT or {} do ctx:say(name .. "  TXT  \"" .. t .. "\"") end
			end
			if rec.onQuery then rec.onQuery(ctx, kind) end
		end,
		tcpdump = function(ctx, args)
			local cap = (net(ctx).captures or {})[base(args[1])]
			if not cap then ctx:say("usage: tcpdump <capture file>   (try ls captures)") return end
			for i, p in cap.packets do ctx:say(string.format("%3d  %s", i, p)) end
			ctx:say("Use follow <file> <stream> to read a whole conversation.")
		end,
		follow = function(ctx, args)
			local cap = (net(ctx).captures or {})[base(args[1])]
			local s = cap and cap.streams[tonumber(args[2] or "") or -1]
			if not s then ctx:say("usage: follow <capture file> <stream number>   (tcpdump shows the stream numbers)") return end
			ctx:say("--- stream " .. args[2] .. " ---")
			ctx:say(type(s) == "function" and s(ctx) or s)
		end,
		aircrack = function(ctx, args)
			local n = net(ctx)
			local hs = (n.handshakes or {})[base(args[1])]
			if not hs or not args[2] then ctx:say("usage: aircrack <handshake file> <wordlist file or a single guess>") return end
			local list = (n.wordlists or {})[base(args[2])] or { args[2] }
			ctx:say("Testing " .. #list .. " key(s) against the handshake for " .. hs.ssid .. " (offline: no lockout, no one notices)...")
			for _, w in list do
				if w == hs.key then
					ctx:say("KEY FOUND! [ " .. w .. " ]")
					if hs.onCrack then hs.onCrack(ctx) end
					return
				end
			end
			ctx:say("Key not found in that list.")
		end,
	}
end

return NetSim
