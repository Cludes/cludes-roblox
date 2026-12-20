-- Level 18: Packet Pier (Harbour, week 6). A packet capture of a telnet login: unencrypted, so
-- following the stream shows the harbourmaster's password.
local P = require(script.Parent.Parent.Puzzle)
local NetSim = require(script.Parent.Parent.NetSim)
local Secrets = require(script.Parent.Parent.Secrets)

local function pw(S)
	return S:pick(0, "l18pw", Secrets.Words) .. S:digits(0, "l18d", 2)
end

local function net(_, S)
	return {
		captures = {
			["pier.pcap"] = {
				packets = {
					"stream 1  TCP 10.0.18.2:51022 -> 10.0.18.9:80    HTTP GET /weather",
					"stream 1  TCP 10.0.18.9:80 -> 10.0.18.2:51022    HTTP 200 OK",
					"stream 2  TCP 10.0.18.4:50114 -> 10.0.18.9:23    TELNET (login prompt)",
					"stream 2  TCP 10.0.18.4:50114 -> 10.0.18.9:23    TELNET data",
					"stream 2  TCP 10.0.18.9:23 -> 10.0.18.4:50114    TELNET data",
					"stream 3  UDP 10.0.18.2:5353 -> 224.0.0.251:5353 MDNS query",
				},
				streams = {
					[1] = "GET /weather HTTP/1.1\nHost: pier\n\nHTTP/1.1 200 OK\nWind 12 knots, calm.",
					[2] = function(ctx)
						ctx:done("follow")
						return "Pier control login: harbourmaster\nPassword: " .. pw(ctx.shell.deps.Secrets) .. "\nWelcome to pier control. Last login: yesterday."
					end,
					[3] = "MDNS query: who has printer.local?",
				},
			},
		},
	}
end

local tools = NetSim.tools(net)
return P.level({
	id = "18", slug = "packets", title = "Packet Pier", week = 6,
	objective = "Read a password out of a network capture of an unencrypted login.",
	briefing = "Someone captured the pier's network traffic. The harbourmaster logged in with telnet, which sends everything as plain text.",
	lesson = "Old protocols like telnet and plain HTTP send passwords as readable text. Anyone who can capture the traffic can read them, which is why logins must use encryption (SSH, HTTPS).",
	hints = {
		"ls captures, then tcpdump captures/pier.pcap lists the packets.",
		"One stream is TELNET, a plain text login. follow captures/pier.pcap <that stream number>",
		"Use what you read: login harbourmaster <password>",
	},
	station = "pier", user = "analyst",
	banner = "PACKET PIER  |  capture station\nA capture is in the captures folder. Tools: tcpdump, follow",
	help = "tcpdump <file> lists packets, follow <file> <stream> shows a conversation. login <user> <password> logs into pier control.",
	commands = { tcpdump = tools.tcpdump, follow = tools.follow },
	files = function() return { captures = { ["pier.pcap"] = "(binary capture: open it with tcpdump)" } } end,
	answer = {
		cmd = "login", usage = "login <user> <password>", args = 2, need = "follow", needMsg = "Whose login? Read the capture first.",
		check = function(S, _, args)
			return string.lower(args[1]) == "harbourmaster" and args[2] == pw(S)
		end,
		ok = "Pier control: welcome, harbourmaster. Type ls.",
		fail = "Login incorrect.",
	},
	prize = { path = "control/flag.txt", text = "Pier control console, pinned note: a flag." },
	answers = function(S, uid)
		return { "follow stream 2; login harbourmaster " .. pw(S), "flag: " .. S:flag(uid, "18", "packets") }
	end,
})
