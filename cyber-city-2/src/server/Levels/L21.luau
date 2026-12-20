-- Level 21: Log Office (Forensics Lab, week 6). An SSH log: one address failed again and again,
-- then got in. Find it with grep and count.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)

local function ips(S)
	local list = {}
	for i = 1, 6 do table.insert(list, string.format("10.%d.%d.%d", S:int(0, "l21a" .. i, 1, 250), S:int(0, "l21b" .. i, 1, 250), S:int(0, "l21c" .. i, 2, 250))) end
	return list, list[S:int(0, "l21who", 1, 6)]
end

local function case(_, S)
	local list, attacker = ips(S)
	local lines = {}
	local t = 0
	local function add(text)
		t += 7
		table.insert(lines, string.format("Dec 20 03:%02d:%02d sshd: %s", math.floor(t / 60) % 60, t % 60, text))
	end
	add("Accepted password for alice from " .. list[(table.find(list, attacker) :: number) % 6 + 1])
	for i = 1, 34 do
		if i % 5 == 0 then
			local other = list[(i % 6) + 1]
			if other ~= attacker then add("Failed password for bob from " .. other) end
		end
		add("Failed password for root from " .. attacker)
	end
	add("Accepted password for root from " .. attacker)
	add("Accepted password for carol from " .. list[(table.find(list, attacker) :: number) % 6 + 1])
	return {
		files = {
			["auth.log"] = { text = table.concat(lines, "\n"), listing = "(log file: search it with grep and count)", on = { grep = function(ctx) ctx:done("grep") end } },
		},
	}
end

local tools = F.tools(case)
return P.level({
	id = "21", slug = "logs", title = "Log Office", week = 6,
	objective = "Find an attacker in a log file by searching and counting.",
	briefing = "Someone broke into the server overnight. The SSH log saw everything. Which address got in?",
	lesson = "Logs record every login attempt. A long run of failures from one address followed by a success is the classic sign of a password-guessing attack that worked.",
	hints = {
		"cat logs/auth.log is long. grep <text> logs/auth.log shows only matching lines.",
		"grep Failed logs/auth.log shows the failures; grep Accepted logs/auth.log shows who got in. count <ip> logs/auth.log counts an address.",
		"The attacker failed many times as root, then was Accepted as root. report <that ip>",
	},
	station = "desk", user = "analyst",
	banner = "LOG OFFICE  |  incident desk\nThe server log is in logs/auth.log. Tools: grep, count",
	help = "grep <text> <file> shows matching lines, count <text> <file> counts them. report <ip> names the attacker.",
	commands = { grep = tools.grep, count = tools.count },
	files = function(ctx, S)
		local c = case(ctx, S)
		return { logs = { ["auth.log"] = c.files["auth.log"].text } }
	end,
	answer = {
		cmd = "report", usage = "report <ip>", need = "grep", needMsg = "Search the log with grep before you accuse anyone.",
		check = function(S, _, args)
			local _, attacker = ips(S)
			return args[1] == attacker
		end,
		ok = "Report filed. The case folder opens. Type ls.",
		fail = "That address did nothing wrong.",
	},
	prize = { path = "case/closed.txt", text = "Case closed. Evidence tag: a flag." },
	answers = function(S, uid)
		local _, attacker = ips(S)
		return { "report " .. attacker, "flag: " .. S:flag(uid, "21", "logs") }
	end,
})
