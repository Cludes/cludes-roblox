-- Level 16: Port Authority (Harbour, week 2). Talk to a network service with nc: the sign on the
-- wall gives the address and port.
local P = require(script.Parent.Parent.Puzzle)
local NetSim = require(script.Parent.Parent.NetSim)
local World = require(script.Parent.Parent.World)
local Secrets = require(script.Parent.Parent.Secrets)

local IP = "10.0.16.5"
local function secret(S)
	return S:int(0, "l16port", 2000, 9999), S:pick(0, "l16code", Secrets.Words)
end

local function net(_, S)
	local port, code = secret(S)
	return {
		hosts = {
			[IP] = { name = "customs", ports = {
				[port] = { service = "customs", reply = function(ctx)
					ctx:done("nc")
					return "PORT AUTHORITY CUSTOMS SERVICE\nWelcome, captain. Your clearance code is: " .. code
				end },
			} },
		},
	}
end

return P.level({
	id = "16", slug = "netcat", title = "Port Authority", week = 2,
	objective = "Connect to a network service with nc (netcat).",
	briefing = "The customs service runs on the harbour network. The sign on the wall says where. Connect and get your clearance code.",
	lesson = "Computers offer services on numbered ports. nc (netcat) is the simplest way to talk to one: an address plus a port is all you need to knock on the door.",
	hints = {
		"The sign on the wall gives an IP address and a port.",
		"nc <ip> <port> connects to a service and shows what it says.",
		"nc " .. IP .. " <port from the sign>, then: clear <code>",
	},
	station = "dock", user = "captain",
	banner = "PORT AUTHORITY  |  harbour terminal\nTools: nc",
	help = "nc <ip> <port> connects to a service. clear <code> clears customs.",
	commands = { nc = NetSim.tools(net).nc },
	setup = function(city, S)
		local port = secret(S)
		World.set(city, "L16 Port Authority", "Clue_Sign", "CUSTOMS SERVICE\n" .. IP .. "  port " .. port)
	end,
	files = function() return { ["readme.txt"] = "Customs is on the harbour network. Check the sign for its address." } end,
	answer = {
		cmd = "clear", usage = "clear <code>", need = "nc", needMsg = "Customs has not given you a code yet. Connect to it first.",
		check = function(S, _, args)
			local _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "Customs cleared. A cargo manifest appears. Type ls.",
		fail = "Customs does not recognise that code.",
	},
	prize = { path = "cargo/manifest.txt", text = "Cargo manifest, line 1: one flag, declared." },
	answers = function(S, uid)
		local port, code = secret(S)
		return { "nc " .. IP .. " " .. port .. "; clear " .. code, "flag: " .. S:flag(uid, "16", "netcat") }
	end,
})
