-- Boss 4: Lighthouse (Harbour, week 2). Scan the lighthouse network, find the lamp controller,
-- read the keeper's password from a capture of an earlier session, and get the lamp code.
local P = require(script.Parent.Parent.Puzzle)
local NetSim = require(script.Parent.Parent.NetSim)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return S:int(0, "b4port", 20000, 40000), S:pick(0, "b4pw", Secrets.Words) .. S:digits(0, "b4d", 3), S:pick(0, "b4code", Secrets.Words)
end

local function net(_, S)
	local port, pw, code = secret(S)
	return {
		hosts = {
			["10.0.4.1"] = { name = "gateway", ports = { [80] = { service = "http", reply = function() return "Lighthouse gateway. Nothing to see." end } } },
			["10.0.4.7"] = { name = "lamp-ctl", ports = { [port] = { service = "lampd", reply = function(ctx, msg)
				local given = string.match(msg, "^PASS (%S+)$")
				if not given then return "LAMPD ready. Authenticate with: PASS <password>" end
				if given ~= pw then return "LAMPD: bad password." end
				ctx:done("lamp")
				return "LAMPD: welcome, keeper. LAMP CODE: " .. code
			end } } },
			["10.0.4.12"] = { name = "keeper-pc", ports = { [22] = { service = "ssh", reply = function() return "SSH-2.0 (key login only)" end } } },
		},
		captures = {
			["keeper.pcap"] = {
				packets = {
					"stream 1  TCP 10.0.4.12:41000 -> 10.0.4.1:80      HTTP GET /",
					"stream 2  TCP 10.0.4.12:41022 -> 10.0.4.7:" .. port .. "  LAMPD (plain text)",
					"stream 2  TCP 10.0.4.7:" .. port .. " -> 10.0.4.12:41022  LAMPD (plain text)",
				},
				streams = {
					[1] = "GET / HTTP/1.1\n\nLighthouse gateway. Nothing to see.",
					[2] = "LAMPD ready. Authenticate with: PASS <password>\nPASS " .. pw .. "\nLAMPD: welcome, keeper. LAMP CODE: (redacted from this capture)",
				},
			},
		},
	}
end

local tools = NetSim.tools(net)
return P.level({
	id = "B4", slug = "lighthouse", title = "Lighthouse", week = 2,
	objective = "Chain the Harbour: scan a network, read a password from a capture, talk to a service with nc.",
	briefing = "The lighthouse lamp is controlled over the network at 10.0.4.0/24. Find the controller, the keeper's password and the lamp code.",
	lesson = "Attackers chain small weaknesses: an open port found by a scan, a password sent in plain text, a service that trusts it. Fixing any one link breaks the chain.",
	hints = {
		"nmap 10.0.4.0/24 scans the whole lighthouse network. One host runs lampd.",
		"The lamp wants a password. The keeper used it before: tcpdump and follow captures/keeper.pcap.",
		"nc 10.0.4.7 <port> PASS <password> gives the lamp code, then: beam <code>",
	},
	station = "lamp", user = "visitor",
	banner = "LIGHTHOUSE  |  keeper's office\nThe lighthouse network is 10.0.4.0/24. Tools: nmap, nc, tcpdump, follow",
	help = "nmap <ip or a.b.c.0/24>, nc <ip> <port> [message], tcpdump <file>, follow <file> <stream>. beam <code> lights the lamp.",
	commands = tools,
	files = function() return { captures = { ["keeper.pcap"] = "(binary capture: open it with tcpdump)" } } end,
	answer = {
		cmd = "beam", usage = "beam <code>", need = "lamp", needMsg = "The lamp controller has not given you a code yet.",
		check = function(S, _, args)
			local _, _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The great lamp turns and blazes over the harbour. Type ls.",
		fail = "Wrong lamp code.",
	},
	prize = { path = "lamp/flag.txt", text = "Etched on the lamp's lens: a flag. The Harbour is yours." },
	answers = function(S, uid)
		local port, pw, code = secret(S)
		return { "lampd on 10.0.4.7:" .. port .. ", PASS " .. pw .. ", beam " .. code, "flag: " .. S:flag(uid, "B4", "lighthouse") }
	end,
})
