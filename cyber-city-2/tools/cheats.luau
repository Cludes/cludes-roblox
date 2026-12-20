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
	api.waitLoaded(p)
	-- The log keeps only the newest 200 entries; once full, a count can no longer rise, so start empty.
	I.CheatLog.clearForTests()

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

	-- Downtown. Fixture: mark everything before a challenge as handed in, so its terminal opens.
	local function unlockUpTo(id: string)
		fresh()
		local d = I.Progress:get(p.UserId)
		for _, c in I.Rules.Chain do
			if c == id then break end
			d.handed[c] = true
		end
		api.state(p)
	end
	local function useAt(sid: string)
		api.walkTo(p, sid)
		return api.use(p, sid)
	end

	-- 14. A locked level's terminal does not open, and typing into it is refused.
	fresh()
	local opened = useAt("2.pc")
	before = I.CheatLog.count("terminal not open", p.UserId)
	out = api.type(p, "2.pc", "ls")
	check("locked level terminal does not open", has(opened, "locked for you") and #out == 0)
	check("typing into a locked terminal is logged", logged("terminal not open", before))

	-- 15. Level 2: no flag before login; 3 wrong passwords lock the PC; the lock survives a rejoin.
	unlockUpTo("2")
	useAt("2.pc")
	out = api.type(p, "2.pc", "cat flag.txt")
	check("L2 flag is not readable before login", not has(out, "CC2{"))
	local user2 = string.match(I.levels["2"].answers(I.Shell.deps.Secrets, p.UserId)[1], "^login (%S+)")
	for i = 1, 3 do api.type(p, "2.pc", "login " .. user2 .. " wrong" .. i) task.wait(0.3) end
	out = api.type(p, "2.pc", "ls")
	check("L2 locks after 3 wrong passwords", has(out, "LOCKED OUT"))
	I.Shell:forget(p) -- as if the player left and rejoined this server
	useAt("2.pc")
	out = api.type(p, "2.pc", "ls")
	check("L2 lockout survives a rejoin", has(out, "LOCKED OUT"))

	-- 16. Level 3: no config (and no flag) before login.
	unlockUpTo("3")
	useAt("3.router")
	out = api.type(p, "3.router", "cat config.txt")
	check("L3 config is hidden before login", not has(out, "CC2{"))

	-- 17. Level 4: 5 wrong PINs jam the locker, and the second jam is twice as long.
	unlockUpTo("4")
	useAt("4.locker")
	local answer4 = string.match(I.levels["4"].answers(I.Shell.deps.Secrets, p.UserId)[1], "PIN (%d+)")
	local wrongPin = answer4 == "0000" and "1111" or "0000"
	for i = 1, 5 do out = api.type(p, "4.locker", "unlock " .. wrongPin) task.wait(0.3) end
	local first60 = has(out, "jammed for 60 seconds")
	I.Shell:session(p).lockUntil["4.locker"] = nil -- skip the wait, keep the jam count
	for i = 1, 5 do out = api.type(p, "4.locker", "unlock " .. wrongPin) task.wait(0.3) end
	check("L4 jams after 5 wrong PINs, then doubles", first60 and has(out, "jammed for 120 seconds"))

	-- 18. Level 5: answering before starting a reset is refused and logged; a wrong answer cancels.
	unlockUpTo("5")
	useAt("5.desk")
	before = I.CheatLog.count("skipped step", p.UserId)
	out = api.type(p, "5.desk", "answer anything")
	check("L5 answer before reset is refused and logged", has(out, "Start a reset") and logged("skipped step", before))
	local user5 = string.match(I.levels["5"].answers(I.Shell.deps.Secrets, p.UserId)[1], "^reset (%S+);")
	api.type(p, "5.desk", "reset " .. user5)
	out = api.type(p, "5.desk", "answer definitely wrong")
	local cancelled = has(out, "reset is cancelled")
	I.Shell:session(p).lockUntil["5.desk"] = nil
	out = api.type(p, "5.desk", "newpass whatever123")
	check("L5 wrong answer cancels the reset", cancelled and not has(out, "Password changed"))

	-- 19. Boss 1: locked until Level 5 is handed in; admin login needs the directory step; verify
	--     needs the password step; an old two-factor code is refused.
	unlockUpTo("5")
	opened = useAt("B1.admin")
	check("B1 is locked until Level 5 is handed in", has(opened, "locked for you"))
	unlockUpTo("B1")
	useAt("B1.admin")
	local creds = I.levels["B1"].answers(I.Shell.deps.Secrets, p.UserId)[1]
	local u, pw = string.match(creds, "login (%S+) (%S+);")
	before = I.CheatLog.count("skipped step", p.UserId)
	out = api.type(p, "B1.admin", "login " .. u .. " " .. pw)
	check("B1 admin login needs the staff directory first", not has(out, "Password accepted") and logged("skipped step", before))
	out = api.type(p, "B1.admin", "verify 123456")
	check("B1 verify needs the password first", has(out, "login first"))
	useAt("B1.lobby")
	api.type(p, "B1.lobby", "cat staff/directory.txt")
	useAt("B1.admin")
	api.type(p, "B1.admin", "login " .. u .. " " .. pw)
	local S = I.Shell.deps.Secrets
	local stale = S:digits(0, "b1otp:" .. (math.floor(os.time() / 30) - 3), 6)
	out = api.type(p, "B1.admin", "verify " .. stale)
	check("B1 rejects an expired two-factor code", has(out, "Wrong or expired") and not has(out, "accepted"))

	-- 20. Every puzzle level from Old Town on: the answer command before its reading step is refused
	--     and logged, and the wrong answer three times locks the station.
	local puzzles = {
		{ "6", "6.oven", "bake x" }, { "7", "7.till", "checkout x" }, { "8", "8.counter", "collect 1 x" },
		{ "9", "9.doll", "open x" }, { "10", "10.key", "send x" }, { "B2", "B2.belfry", "ring x" },
		{ "11", "11.pos", "wifi x" }, { "12", "12.booth", "pass x" }, { "13", "13.counter", "recipe x" },
		{ "14", "14.door", "door x" }, { "15", "15.bar", "login a b" }, { "B3", "B3.console", "claim x" },
		{ "16", "16.dock", "clear x" }, { "17", "17.shack", "unlock x" }, { "18", "18.pier", "login a b" },
		{ "19", "19.ferry", "join x" }, { "20", "20.yard", "crane x" }, { "B4", "B4.lamp", "beam x" },
		{ "21", "21.desk", "report 1.2.3.4" }, { "22", "22.bench", "case x" }, { "23", "23.plinth", "buy x" },
		{ "24", "24.easel", "sign x" }, { "25", "25.rig", "recover x" }, { "B5", "B5.lab", "focus x" },
		{ "26", "26.wheel", "start x" }, { "27", "27.door", "unlock x" }, { "28", "28.bench", "open x" },
		{ "29", "29.line", "unlock x" }, { "30", "30.furnace", "activate x" }, { "B6", "B6.control", "vent x" },
		{ "31", "31.server", "login a b" }, { "32", "32.chair", "style x" }, { "33", "33.study", "enter x" },
		{ "34", "34.ticker", "settle x" }, { "35", "35.roof", "unlock 1" }, { "B7", "B7.spire", "crown x" },
		{ "36", "36.door", "open x" }, { "37", "37.safe", "open x" }, { "38", "38.stage", "encore x" },
		{ "39", "39.teller", "withdraw" }, { "40", "40.vault", "open 1" }, { "B8", "B8.door", "transfer x" },
		{ "F", "F.core", "shutdown x" },
	}
	for _, pz in puzzles do
		unlockUpTo(pz[1])
		useAt(pz[2])
		I.CheatLog.clearForTests()
		before = I.CheatLog.count("skipped step", p.UserId)
		task.wait(0.3)
		out = api.type(p, pz[2], pz[3])
		check(pz[1] .. " answer before the clue is refused and logged", not has(out, "Type ls") and logged("skipped step", before))
	end
	unlockUpTo("6")
	useAt("6.oven")
	api.type(p, "6.oven", "cat order.txt")
	for i = 1, 3 do task.wait(0.3) out = api.type(p, "6.oven", "bake sawdust") end
	check("6 locks after 3 wrong answers", has(out, "burned"))

	-- Vault District: the Mansion's study refuses a login before the gate is open, and the Binary
	-- Search Bank's guesses are not restored by leaving and rejoining.
	unlockUpTo("40")
	useAt("40.study")
	I.CheatLog.clearForTests()
	before = I.CheatLog.count("skipped step", p.UserId)
	task.wait(0.3)
	out = api.type(p, "40.study", "login butler x")
	check("40 study login before the gate is refused and logged", not has(out, "Logged in") and logged("skipped step", before))
	unlockUpTo("F")
	useAt("F.lift")
	I.CheatLog.clearForTests()
	before = I.CheatLog.count("skipped step", p.UserId)
	task.wait(0.3)
	out = api.type(p, "F.lift", "ride 1")
	check("F lift ride before the override is refused and logged", not has(out, "shoots up") and logged("skipped step", before))
	unlockUpTo("39")
	useAt("39.teller")
	task.wait(0.3)
	api.type(p, "39.teller", "guess 2")
	I.Shell:forget(p)
	useAt("39.teller")
	task.wait(0.3)
	out = api.type(p, "39.teller", "guess 3")
	check("39 guesses are not restored by a rejoin", has(out, "18 guesses left"))

	-- 21. Web Quarter: an admin page is refused without the cookie, and the Spire's panel refuses a
	--     guessed session token.
	unlockUpTo("13")
	useAt("13.counter")
	api.type(p, "13.counter", "curl /")
	task.wait(0.3)
	out = api.type(p, "13.counter", "curl /admin")
	check("13 admin page refuses the default cookie", has(out, "403"))
	unlockUpTo("B3")
	useAt("B3.console")
	api.type(p, "B3.console", "setcookie spire_session 0000000000000000")
	task.wait(0.3)
	out = api.type(p, "B3.console", "curl /admin")
	check("B3 refuses a guessed session token", has(out, "401"))

	-- 22. Harbour: the lamp controller refuses a wrong password over nc.
	unlockUpTo("B4")
	useAt("B4.lamp")
	local lampLine = I.levels["B4"].answers(I.Shell.deps.Secrets, p.UserId)[1]
	local lampPort = string.match(lampLine, "10%.0%.4%.7:(%d+)")
	task.wait(0.3)
	out = api.type(p, "B4.lamp", "nc 10.0.4.7 " .. lampPort .. " PASS guessing")
	check("B4 lampd refuses a wrong password", has(out, "bad password") and not has(out, "LAMP CODE"))

	-- 23. Forensics: steghide refuses a wrong passphrase.
	unlockUpTo("24")
	useAt("24.easel")
	task.wait(0.3)
	out = api.type(p, "24.easel", "steghide extract studio/canvas.jpg wrongpass")
	check("24 steghide refuses a wrong passphrase", has(out, "could not extract") and not has(out, "Signature code"))

	-- 24. Factory: a keygen key made for another name is refused (keys are per player).
	unlockUpTo("30")
	useAt("30.furnace")
	api.type(p, "30.furnace", "cat keygen.py")
	task.wait(0.3)
	out = api.type(p, "30.furnace", "activate FOUNDRY-BOBTSET-540")
	check("30 rejects a key made for someone else", has(out, "Invalid licence") and not has(out, "accepted"))

	fresh()
	table.insert(results, 1, string.format("cheat suite: %d passed, %d failed", passed, failed))
	return table.concat(results, "\n")
end
