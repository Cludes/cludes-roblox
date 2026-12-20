-- Level 20: DNS Dockyard (Harbour, week 2). The crane key is in a DNS TXT record, one CNAME hop
-- away from where the dockyard's own record points.
local P = require(script.Parent.Parent.Puzzle)
local NetSim = require(script.Parent.Parent.NetSim)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return "sched-" .. S:hex(0, "l20host", 6) .. ".dockyard.cc", S:pick(0, "l20key", Secrets.Words)
end

local function net(_, S)
	local host, key = secret(S)
	return {
		dns = {
			["dockyard.cc"] = { A = "10.0.20.1", TXT = { "v=spf1 -all", "crane schedules are published at cranes.dockyard.cc" } },
			["cranes.dockyard.cc"] = { CNAME = host },
			[host] = { A = "10.0.20.44", TXT = { "crane-key=" .. key }, onQuery = function(ctx, kind)
				if kind == "TXT" then ctx:done("dns") end
			end },
		},
	}
end

return P.level({
	id = "20", slug = "dns", title = "DNS Dockyard", week = 2,
	objective = "Follow DNS records (TXT and CNAME) to find published information.",
	briefing = "The dockyard publishes its crane schedule in DNS. Follow the records to the crane key.",
	lesson = "DNS turns names into addresses, but it also holds text records anyone can look up. Companies leak more there than they think.",
	hints = {
		"dig dockyard.cc TXT shows the dockyard's text records.",
		"cranes.dockyard.cc is a CNAME: an alias for another name. dig that other name.",
		"dig <the sched-... name> TXT shows crane-key=..., then: crane <key>",
	},
	station = "yard", user = "docker",
	banner = "DNS DOCKYARD  |  crane office\nTools: dig",
	help = "dig <name> [A|TXT|CNAME] looks up DNS records. crane <key> starts the cranes.",
	commands = { dig = NetSim.tools(net).dig },
	files = function() return { ["readme.txt"] = "Everything about the dockyard is in DNS. Start with: dig dockyard.cc TXT" } end,
	answer = {
		cmd = "crane", usage = "crane <key>", need = "dns", needMsg = "You have not found the crane record in DNS yet.",
		check = function(S, _, args)
			local _, key = secret(S)
			return string.lower(args[1]) == key
		end,
		ok = "The cranes swing into action. A container opens. Type ls.",
		fail = "Wrong crane key.",
	},
	prize = { path = "container/contents.txt", text = "Inside container 7: a flag on a pallet." },
	answers = function(S, uid)
		local host, key = secret(S)
		return { "dig cranes.dockyard.cc -> " .. host .. " TXT; crane " .. key, "flag: " .. S:flag(uid, "20", "dns") }
	end,
})
