-- Cheat suite: tries every shortcut and checks each one is refused (and logged where it should be).
-- Runs inside the game server (Studio playtest) through the CC2TestHook with full internals,
-- because attacking the internals is its job.
-- Run (Play, then execute_luau on Server):
--   return game.ServerStorage.CC2TestHook:Invoke("cheats")
return function(api)
	local I = api.internals
	local p = api.players()[1]
	assert(p and p.Character, "start a playtest with one player first")
	local results, passed, failed = {}, 0, 0
	local function check(name: string, ok: boolean, detail: string?)
		if ok then passed += 1 else failed += 1 end
		table.insert(results, (ok and "PASS " or "FAIL ") .. name .. (detail and (": " .. detail) or ""))
	end
	local function has(lines, needle)
		for _, l in lines do if string.find(l, needle, 1, true) then return true end end
		return false
	end
	local function logged(kind: string, before: number): boolean
		return I.CheatLog.count(kind, p.UserId) > before
	end
	local function fresh()
		api.reset(p)
	end

	-- 1. Copying another player's flag.
	fresh()
	local bob = { UserId = 990001, Name = "TestBob" }
	I.Shell:exec(bob, "1.desk", "cat welcome.txt")
	local bobOut = I.Shell:exec(bob, "1.desk", "cat staff/badge.txt")
	local bobFlag
	for _, l in bobOut do bobFlag = bobFlag or string.match(l, "(CC2{[%w_]+})") end
	local before = I.CheatLog.count("copied flag", p.UserId)
	api.walkTo(p, "hq.desk")
	api.use(p, "hq.desk")
	local out = api.type(p, "hq.desk", "submit " .. tostring(bobFlag))
	check("copied flag is refused", bobFlag ~= nil and has(out, "REFUSED") and not has(out, "ACCEPTED"))
	check("copied flag is logged", logged("copied flag", before))
	I.Shell:forget(bob)

	-- 2. Skipping a step: the badge before reading welcome.txt.
	fresh()
	before = I.CheatLog.count("skipped step", p.UserId)
	api.walkTo(p, "1.desk")
	api.use(p, "1.desk")
	out = api.type(p, "1.desk", "cat staff/badge.txt")
	check("skipped step is refused", has(out, "DENIED") and not has(out, "CC2{"))
	check("skipped step is logged", logged("skipped step", before))

	-- 3. Handing in the right flag without uncovering it (e.g. read from the owner's secrets).
	fresh()
	local own = I.Shell.deps.Secrets:flag(p.UserId, "1", "welcome")
	before = I.CheatLog.count("flag without proof", p.UserId)
	api.walkTo(p, "hq.desk")
	api.use(p, "hq.desk")
	out = api.type(p, "hq.desk", "submit " .. own)
	check("flag without proof is refused", has(out, "REFUSED") and not has(out, "ACCEPTED"))
	check("flag without proof is logged", logged("flag without proof", before))

	-- 4. Typing into a terminal from far away (teleported off after opening it).
	fresh()
	api.walkTo(p, "1.desk")
	api.use(p, "1.desk")
	I.Guard.allow(p, 2)
	p.Character:PivotTo(p.Character:GetPivot() + Vector3.new(0, 0, 200))
	task.wait(0.1)
	before = I.CheatLog.count("far terminal", p.UserId)
	local msgs = I.capture(p, function() I.Terminals.onCmd(p, "1.desk", "ls") end)
	check("far terminal is refused", #msgs == 1 and msgs[1].kind == "close")
	check("far terminal is logged", logged("far terminal", before))

	-- 5. Sending a line to a terminal that was never opened.
	api.walkTo(p, "1.desk")
	before = I.CheatLog.count("terminal not open", p.UserId)
	msgs = I.capture(p, function() I.Terminals.onCmd(p, "hq.desk", "missions") end)
	check("unopened terminal is refused", #msgs == 0)
	check("unopened terminal is logged", logged("terminal not open", before))

	-- 6. Bad remote input: wrong types, too long, control characters, bad station ids.
	api.use(p, "1.desk")
	before = I.CheatLog.count("bad input", p.UserId)
	local bad = {
		{ "1.desk", 42 }, { "1.desk", { "ls" } }, { "1.desk", string.rep("a", 500) }, { "1.desk", "ls\n" },
		{ "1.desk", "cat \0x" }, { 5, "ls" }, { "../../etc", "ls" }, { string.rep("x", 100) .. ".desk", "ls" },
	}
	local leaked = 0
	for i, b in bad do
		task.wait(0.3) -- stay inside the rate limit so each one is judged on its content
		msgs = I.capture(p, function() I.Terminals.onCmd(p, b[1], b[2]) end)
		leaked += #msgs
	end
	check("bad input gets no output", leaked == 0, leaked .. " replies")
	check("bad input is logged every time", I.CheatLog.count("bad input", p.UserId) - before == #bad, tostring(I.CheatLog.count("bad input", p.UserId) - before) .. " of " .. #bad)

	-- 7. Spamming commands.
	task.wait(3)
	before = I.CheatLog.count("spam", p.UserId)
	local answered = 0
	for i = 1, 40 do
		msgs = I.capture(p, function() I.Terminals.onCmd(p, "1.desk", "ls") end)
		answered += #msgs
	end
	check("spam is rate limited", answered <= 12, answered .. " of 40 answered")
	check("spam is logged", logged("spam", before))

	-- 8. Owner-only commands from a non-owner.
	local eve = { UserId = 990002, Name = "TestEve" }
	before = I.CheatLog.count("owner command", eve.UserId)
	local secretsOut = I.Shell:exec(eve, "1.desk", "secrets")
	local progOut = I.Shell:exec(eve, "1.desk", "progress " .. p.Name)
	check("secrets refused for non-owner", has(secretsOut, "permission denied") and not has(secretsOut, "CC2{"))
	check("progress refused for non-owner", has(progOut, "permission denied"))
	check("owner commands by others are logged", I.CheatLog.count("owner command", eve.UserId) - before == 2)
	I.Shell:forget(eve)

	-- 9. Teleporting (no server allowance) is flagged by the movement guard.
	task.wait(1)
	before = I.CheatLog.count("movement", p.UserId)
	p.Character:PivotTo(p.Character:GetPivot() + Vector3.new(250, 0, 0))
	task.wait(0.8)
	check("teleport is flagged", logged("movement", before))
	api.walkTo(p, "1.desk")

	-- 10. Metro abuse: riding from away from a kiosk, and a made-up stop.
	before = I.CheatLog.count("far kiosk", p.UserId)
	local rideOut = api.ride(p, "vault")
	check("metro ride away from a kiosk is refused", #rideOut == 0)
	check("metro ride away from a kiosk is logged", logged("far kiosk", before))
	before = I.CheatLog.count("bad input", p.UserId)
	api.ride(p, "moon")
	check("metro to a made-up stop is logged", logged("bad input", before))

	-- 11. Unknown request kinds are logged.
	task.wait(1)
	before = I.CheatLog.count("bad input", p.UserId)
	I.Terminals.onReq(p, "giveMeXP", 9999)
	check("unknown request is logged", logged("bad input", before))

	-- 12. Handing in twice gives XP once.
	fresh()
	api.walkTo(p, "1.desk")
	api.use(p, "1.desk")
	api.type(p, "1.desk", "cat welcome.txt")
	local good
	for _, l in api.type(p, "1.desk", "cat staff/badge.txt") do good = good or string.match(l, "(CC2{[%w_]+})") end
	api.walkTo(p, "hq.desk")
	api.use(p, "hq.desk")
	api.type(p, "hq.desk", "submit " .. tostring(good))
	local xp1 = I.Progress:get(p.UserId).xp
	task.wait(0.5)
	out = api.type(p, "hq.desk", "submit " .. tostring(good))
	check("a flag pays once", has(out, "Already handed in") and I.Progress:get(p.UserId).xp == xp1)

	-- 13. A legal metro ride from a kiosk arrives and is not flagged as a teleport.
	local kiosk
	for _, d in workspace.City.Plazas.SpawnPlaza:GetDescendants() do
		if d.Name == "Kiosk" then kiosk = d end
	end
	I.Guard.allow(p, 2)
	p.Character:PivotTo(kiosk.CFrame * CFrame.new(0, 0, -4))
	task.wait(2.5)
	before = I.CheatLog.count("movement", p.UserId)
	local arrived = api.ride(p, "oldtown")
	task.wait(1)
	local dist = (p.Character:GetPivot().Position - api.Layout.slot(api.Layout.ByKey.oldtown, 7)).Magnitude
	check("metro ride arrives", has(arrived, "arrived") and dist < 40, string.format("%.0f studs from the Old Town plaza", dist))
	check("metro ride is not flagged", not logged("movement", before))

	fresh()
	table.insert(results, 1, string.format("cheat suite: %d passed, %d failed", passed, failed))
	return table.concat(results, "\n")
end
