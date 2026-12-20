-- Level 17: Scan Shack (Harbour, week 2). The port is unknown: scan the host with nmap, then
-- connect to the unusual service.
local P = require(script.Parent.Parent.Puzzle)
local NetSim = require(script.Parent.Parent.NetSim)
local Secrets = require(script.Parent.Parent.Secrets)

local IP = "10.0.17.9"
local function secret(S)
	return S:int(0, "l17port", 10000, 60000), S:pick(0, "l17code", Secrets.Words)
end

local function net(_, S)
	local port, code = secret(S)
	return {
		hosts = {
			[IP] = { name = "shack", ports = {
				[22] = { service = "ssh", reply = function() return "SSH-2.0-OpenSSH (a password would be needed)" end },
				[80] = { service = "http", reply = function() return "<html><body>Scan Shack: we sell radios.</body></html>" end },
				[port] = { service = "shack-vault", reply = function(ctx)
					ctx:done("nc")
					return "SHACK VAULT v0.1 (nobody will find this port)\nUnlock code: " .. code
				end },
			} },
		},
	}
end

local tools = NetSim.tools(net)
return P.level({
	id = "17", slug = "nmap", title = "Scan Shack", week = 2,
	objective = "Find an unknown service by scanning a host's ports with nmap.",
	briefing = "The Scan Shack hides a vault service on a random port. Nobody told you which one.",
	lesson = "Hiding a service on an odd port is not security: a port scan finds every open door in seconds. Only expose what must be exposed, and protect it properly.",
	hints = {
		"You know the host (" .. IP .. ") but not the port. A port scanner lists every open port.",
		"nmap " .. IP .. " shows the open ports and what runs on them. One of them is not a normal service.",
		"nc " .. IP .. " <the odd port>, then: unlock <code>",
	},
	station = "shack", user = "visitor",
	banner = "SCAN SHACK  |  radio bench\nThe shack's server is " .. IP .. ". Tools: nmap, nc",
	help = "nmap <ip> lists open ports. nc <ip> <port> connects. unlock <code> opens the vault.",
	commands = { nmap = tools.nmap, nc = tools.nc },
	files = function() return { ["readme.txt"] = "The shack server is " .. IP .. "." } end,
	answer = {
		cmd = "unlock", usage = "unlock <code>", need = "nc", needMsg = "You have not talked to the vault service yet.",
		check = function(S, _, args)
			local _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The vault drawer pops open. Type ls.",
		fail = "Wrong unlock code.",
	},
	prize = { path = "vault/radio.txt", text = "An old radio, tuned to a flag." },
	answers = function(S, uid)
		local port, code = secret(S)
		return { "nmap " .. IP .. " -> port " .. port .. "; unlock " .. code, "flag: " .. S:flag(uid, "17", "nmap") }
	end,
})
