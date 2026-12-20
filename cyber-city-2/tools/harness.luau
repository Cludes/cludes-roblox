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
local function find(lines: { string }, pattern: string): string?
	for _, l in lines do
		local m = string.match(l, pattern)
		if m then return m end
	end
	return nil
end
local function joined(lines: { string }): string
	return table.concat(lines, " | ")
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

return function(api)
	local p = api.players()[1]
	assert(p and p.Character, "start a playtest with one player first")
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
