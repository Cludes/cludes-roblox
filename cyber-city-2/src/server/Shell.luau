--!strict
-- The terminal engine. Runs entirely on the server: the client sends a line of text and gets lines
-- back. Each station (a screen in the world) belongs to a challenge and has its own filesystem and
-- commands, defined in a level module. Dependencies are injected so tests can drive it with fake
-- players (tables with UserId and Name) without any remotes.
--
-- deps: { Rules, Secrets (an instance), Progress (an instance), CheatLog, Levels ({[id]: module}),
--         creatorId: number, onChange: ((uid) -> ())? }
local Shell = {}
Shell.__index = Shell

local MAX_OUT = 120 -- lines per command

function Shell.new(deps)
	local self = setmetatable({}, Shell)
	self.deps = deps
	self.stations = {} :: { [string]: any }
	self.sessions = {} :: { [number]: any }
	-- Lockouts and wrong-answer counts survive leaving and rejoining this server, so a rejoin
	-- cannot reset a trap. Steps and proof do not: those must be earned again.
	self.penalties = {} :: { [number]: { lockUntil: { [string]: number }, strikes: { [string]: number } } }
	for id, lvl in deps.Levels do
		for key, st in lvl.stations or {} do
			local sid = id .. "." .. key
			self.stations[sid] = { id = sid, level = lvl, key = key, def = st }
		end
	end
	return self
end

-- Per-player state for this server session. Steps and proof live only here, so they must be
-- earned again in a new session; found/handed persist in Progress.
function Shell.session(self: any, player: any)
	local uid = player.UserId
	local s = self.sessions[uid]
	if not s then
		local pen = self.penalties[uid]
		if not pen then
			pen = { lockUntil = {}, strikes = {} }
			self.penalties[uid] = pen
		end
		s = { player = player, steps = {}, revealed = {}, shells = {}, lockUntil = pen.lockUntil, strikes = pen.strikes }
		self.sessions[uid] = s
	end
	return s
end

-- Test fixture only (Studio): clears a player's lockouts and strike counts.
function Shell.clearPenalties(self: any, player: any)
	self.penalties[player.UserId] = nil
	local s = self.sessions[player.UserId]
	if s then
		s.lockUntil = {}
		s.strikes = {}
		self.penalties[player.UserId] = { lockUntil = s.lockUntil, strikes = s.strikes }
	end
end

function Shell.forget(self: any, player: any)
	self.sessions[player.UserId] = nil
end

function Shell.isOwner(self: any, player: any): boolean
	return self.deps.creatorId ~= 0 and player.UserId == self.deps.creatorId
end

-- Paths ---------------------------------------------------------------------------------------
local function split(path: string): { string }
	local parts = {}
	for p in string.gmatch(path, "[^/]+") do table.insert(parts, p) end
	return parts
end

local function resolve(cwd: { string }, path: string?): { string }
	local out = (path and string.sub(path, 1, 1) == "/") and {} or table.clone(cwd)
	for _, p in split(path or "") do
		if p == ".." then
			if #out > 0 then table.remove(out) end
		elseif p ~= "." then
			table.insert(out, p)
		end
	end
	return out
end

local function walk(root: any, parts: { string }): any
	local node = root
	for _, p in parts do
		if type(node) ~= "table" or node.read then return nil end
		node = node[p]
		if node == nil then return nil end
	end
	return node
end

local function isDir(node: any): boolean
	return type(node) == "table" and node.read == nil
end

-- A context handed to level code: who, where, and helpers for steps, proof and output.
local Ctx = {}
Ctx.__index = Ctx

function Ctx.say(self: any, text: string)
	for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
		if #self.out < MAX_OUT then table.insert(self.out, line) end
	end
end

-- Steps: earned by this player, this session.
function Ctx.done(self: any, step: string)
	self.sess.steps[self.id] = self.sess.steps[self.id] or {}
	self.sess.steps[self.id][step] = true
end

function Ctx.has(self: any, step: string): boolean
	local t = self.sess.steps[self.id]
	return t ~= nil and t[step] == true
end

-- Refuses (and logs) when a needed earlier step was skipped. Returns true when allowed.
function Ctx.need(self: any, step: string, message: string?): boolean
	if self:has(step) then return true end
	self:say(message or "ACCESS DENIED: something has to happen before this.")
	self.shell.deps.CheatLog.add(self.player, "skipped step", string.format("%s needs '%s' first", self.station, step))
	return false
end

-- Shows the flag to this player and records the proof that they uncovered it.
function Ctx.reveal(self: any)
	local lvl = self.level
	local flag = self.shell.deps.Secrets:flag(self.uid, lvl.id, lvl.slug)
	self.sess.revealed[lvl.id] = true
	local P = self.shell.deps.Progress
	local d = P:get(self.uid)
	if d and not d.found[lvl.id] then
		d.found[lvl.id] = true
		P:mark(self.uid)
	end
	self:say("")
	self:say("*** FLAG FOUND: " .. flag .. " ***")
	self:say("Hand it in at Cyber HQ: walk in and type  submit " .. flag)
	if self.shell.deps.onChange then self.shell.deps.onChange(self.uid) end
	return flag
end

-- Built-in commands -----------------------------------------------------------------------------
local Builtins = {}

Builtins.help = function(ctx, _args)
	ctx:say("Commands here:")
	local names = {}
	for name, f in Builtins do
		if not (ctx.station == "hq.desk" and (name == "hint" or name == "brief")) then table.insert(names, name) end
	end
	for name in ctx.def.commands or {} do table.insert(names, name) end
	table.sort(names)
	ctx:say("  " .. table.concat(names, "  "))
	if ctx.def.help then ctx:say(ctx.def.help) end
	ctx:say("Tip: Up/Down recalls commands, Tab completes, Esc closes the terminal.")
end

Builtins.ls = function(ctx, args)
	local parts = resolve(ctx.cwd, args[1])
	local node = walk(ctx.fs, parts)
	if node == nil then ctx:say("ls: no such file or directory: " .. (args[1] or "")) return end
	if not isDir(node) then ctx:say(parts[#parts]) return end
	local names = {}
	for name, v in node do
		if string.sub(name, 1, 1) ~= "." or args[2] == "-a" or args[1] == "-a" then
			table.insert(names, isDir(v) and (name .. "/") or name)
		end
	end
	table.sort(names)
	if #names == 0 then ctx:say("(empty)") else ctx:say(table.concat(names, "   ")) end
end

Builtins.cd = function(ctx, args)
	local parts = resolve(ctx.cwd, args[1] or "/")
	local node = walk(ctx.fs, parts)
	if not isDir(node) then ctx:say("cd: not a directory: " .. (args[1] or "")) return end
	ctx.term.cwd = parts
end

Builtins.pwd = function(ctx, _args)
	ctx:say("/" .. table.concat(ctx.cwd, "/"))
end

Builtins.cat = function(ctx, args)
	if not args[1] then ctx:say("usage: cat <file>") return end
	local parts = resolve(ctx.cwd, args[1])
	local node = walk(ctx.fs, parts)
	if node == nil then ctx:say("cat: no such file: " .. args[1]) return end
	if isDir(node) then ctx:say("cat: " .. args[1] .. " is a directory (try: cd " .. args[1] .. ")") return end
	if type(node) == "string" then ctx:say(node) return end
	local text = node.read(ctx)
	if text then ctx:say(text) end
end

Builtins.whoami = function(ctx, _args)
	ctx:say(ctx.term.user or "guest")
end

Builtins.clear = function(ctx, _args)
	ctx.clear = true
end

-- The job's briefing and goal (also shown the first time one of its terminals opens).
local function briefing(ctx)
	local lvl = ctx.level
	if not lvl.briefing then return false end
	local weeks = ctx.shell.deps.Weeks
	local week = lvl.week and weeks and weeks[lvl.week]
	ctx:say(string.format("MISSION: %s%s", lvl.title or lvl.id, week and string.format("   (course week %d: %s)", lvl.week, week) or ""))
	ctx:say(lvl.briefing)
	if lvl.objective then ctx:say("Goal: " .. lvl.objective) end
	return true
end

Builtins.brief = function(ctx, _args)
	if not briefing(ctx) then ctx:say("No briefing here.") end
end

Builtins.hint = function(ctx, _args)
	local lvl = ctx.level
	local hints = lvl.hints or {}
	if #hints == 0 then ctx:say("No hints here.") return end
	local P = ctx.shell.deps.Progress
	local d = P:get(ctx.uid)
	local used = d and d.hints[lvl.id] or 0
	if d and d.handed[lvl.id] then
		ctx:say("You have finished this one. Hints:")
		for i, h in hints do ctx:say(string.format("  %d. %s", i, h)) end
		return
	end
	if used >= #hints then
		ctx:say("That was the last hint. Here they all are again:")
		for i, h in hints do ctx:say(string.format("  %d. %s", i, h)) end
		return
	end
	used += 1
	if d then
		d.hints[lvl.id] = used
		P:mark(ctx.uid)
	end
	for i = 1, used do ctx:say(string.format("Hint %d of %d: %s", i, #hints, hints[i])) end
	ctx:say(string.format("(Each hint takes 10%% off this level's XP. Reward now: %d XP.)", ctx.shell.deps.Rules.reward(lvl.id, used)))
end

-- The daily mission (any terminal): `daily` shows today's puzzle, `daily <answer>` solves it.
Builtins.daily = function(ctx, args)
	local Daily = ctx.shell.deps.Daily
	local d = ctx.shell.deps.Progress:get(ctx.uid)
	if not Daily or not d then ctx:say("The daily mission is not available right now.") return end
	local day = Daily.day(os.time())
	if args[1] then
		for _, line in Daily.claim(d, ctx.uid, day, args[1]) do ctx:say(line) end
		if d.daily == day then
			ctx.shell.deps.Progress:mark(ctx.uid)
			if ctx.shell.deps.onChange then ctx.shell.deps.onChange(ctx.uid) end
		end
		return
	end
	if d.daily == day then
		for _, line in Daily.claim(d, ctx.uid, day, "") do ctx:say(line) end
		return
	end
	local text, tip = Daily.puzzle(ctx.uid, day)
	ctx:say("DAILY MISSION: decode this to get the password.")
	ctx:say("  " .. text)
	ctx:say("Tip: " .. tip)
	ctx:say(string.format("Answer with:  daily <password>   (streak now: %d)", Daily.streak(d, day)))
end

-- Owner-only commands (game.CreatorId). Anyone else trying them is logged.
local Owner = {}

Owner.secrets = function(ctx, args)
	local who = ctx.player
	local target = args[1]
	if target then
		who = nil
		for _, s in ctx.shell.sessions do
			if string.lower(s.player.Name) == string.lower(target) then who = s.player end
		end
		if not who then ctx:say("No player called " .. target .. " on this server.") return end
	end
	ctx:say("Secrets on this server for " .. who.Name .. ":")
	local ids = {}
	for id in ctx.shell.deps.Levels do table.insert(ids, id) end
	table.sort(ids, function(a, b)
		return (table.find(ctx.shell.deps.Rules.Chain, a) or 999) < (table.find(ctx.shell.deps.Rules.Chain, b) or 999)
	end)
	for _, id in ids do
		local lvl = ctx.shell.deps.Levels[id]
		if lvl.answers then
			for _, line in lvl.answers(ctx.shell.deps.Secrets, who.UserId) do
				ctx:say(string.format("  [%s] %s", id, line))
			end
		end
	end
end

Owner.cheatlog = function(ctx, args)
	local list = ctx.shell.deps.CheatLog.list()
	if args[1] == "all" and ctx.shell.deps.cheatStore then
		list = ctx.shell.deps.CheatLog.loadSaved(ctx.shell.deps.cheatStore)
	end
	if #list == 0 then ctx:say("Cheat log is empty.") return end
	local from = math.max(1, #list - 40)
	for i = from, #list do ctx:say(ctx.shell.deps.CheatLog.format(list[i])) end
end

-- The mentor's view of a player: progress by district, hints used, bonus finds, best lap and the
-- cheat log count. With no name, one line per player on the server.
local function report(ctx, player)
	local deps = ctx.shell.deps
	local d = deps.Progress:get(player.UserId)
	if not d then ctx:say(player.Name .. ": no data loaded.") return end
	local done = 0
	for _, id in deps.Rules.Chain do if d.handed[id] then done += 1 end end
	ctx:say(string.format("%s: %d XP (%s), %d of %d handed in, next %s", player.Name, d.xp, deps.Rules.rank(d.xp), done, #deps.Rules.Chain, tostring(deps.Rules.next(d))))
	local Layout = deps.Layout
	if Layout then
		for i, dist in Layout.Districts do
			local n = 0
			for k = dist.first, dist.first + 4 do if d.handed[tostring(k)] then n += 1 end end
			local boss = d.handed["B" .. i] and "boss beaten" or (d.found["B" .. i] and "boss flag found" or "boss not yet")
			ctx:say(string.format("  %-15s %d of 5, %s", dist.name, n, boss))
		end
		ctx:say("  Apex Tower: " .. (d.handed.F and "beaten" or (d.found.F and "flag found" or "not yet")))
	end
	local hints = {}
	for _, id in deps.Rules.Chain do
		if (d.hints[id] or 0) > 0 then table.insert(hints, string.format("%s x%d", id, d.hints[id])) end
	end
	ctx:say("  hints used: " .. (#hints > 0 and table.concat(hints, ", ") or "none"))
	local found = {}
	for _, id in deps.Rules.Chain do
		if d.found[id] and not d.handed[id] then table.insert(found, id) end
	end
	ctx:say("  found, not handed in: " .. (#found > 0 and table.concat(found, " ") or "none"))
	local caches = 0
	for _ in d.bonus do caches += 1 end
	ctx:say(string.format("  data caches: %d of 9   best lap: %s   daily streak: %d", caches, d.bestLap and string.format("%.2f s", d.bestLap) or "none", deps.Daily and deps.Daily.streak(d, deps.Daily.day(os.time())) or 0))
	ctx:say(string.format("  cheat log entries this server: %d", deps.CheatLog.count(nil, player.UserId)))
end

Owner.progress = function(ctx, args)
	local name = args[1]
	if not name then
		local any = false
		for _, s in ctx.shell.sessions do
			any = true
			local d = ctx.shell.deps.Progress:get(s.player.UserId)
			if d then
				local done = 0
				for _, id in ctx.shell.deps.Rules.Chain do if d.handed[id] then done += 1 end end
				ctx:say(string.format("%s: %d XP, %d handed in, next %s", s.player.Name, d.xp, done, tostring(ctx.shell.deps.Rules.next(d))))
			end
		end
		if not any then ctx:say("Nobody else is on this server.") end
		ctx:say("progress <player> shows the full report.")
		return
	end
	for _, s in ctx.shell.sessions do
		if string.lower(s.player.Name) == string.lower(name) then
			report(ctx, s.player)
			return
		end
	end
	ctx:say("No player called " .. name .. " on this server.")
end

-- Tokenise: words separated by spaces, double quotes group words.
function Shell.tokens(line: string): { string }
	local out = {}
	local i = 1
	while i <= #line do
		local c = string.sub(line, i, i)
		if c == " " then
			i += 1
		elseif c == '"' then
			local j = string.find(line, '"', i + 1, true) or (#line + 1)
			table.insert(out, string.sub(line, i + 1, j - 1))
			i = j + 1
		else
			local j = string.find(line, " ", i, true) or (#line + 1)
			table.insert(out, string.sub(line, i, j - 1))
			i = j
		end
	end
	return out
end

-- Opens (or resumes) a station's shell for a player. Returns the banner lines.
function Shell.open(self: any, player: any, sid: string): { string }
	local st = self.stations[sid]
	assert(st, "unknown station " .. sid)
	local sess = self:session(player)
	local term = sess.shells[sid]
	if not term then
		term = { cwd = {}, user = st.def.user or "guest" }
		sess.shells[sid] = term
	end
	local ctx = self:ctx(player, st, term, sess)
	sess.briefed = sess.briefed or {}
	if not sess.briefed[st.level.id] and briefing(ctx) then
		sess.briefed[st.level.id] = true
		ctx:say("")
	end
	if st.def.banner then ctx:say(st.def.banner) end
	ctx:say("Type help to see the commands. brief shows the mission again.")
	return ctx.out
end

function Shell.ctx(self: any, player: any, st: any, term: any, sess: any)
	local ctx = setmetatable({
		shell = self, player = player, uid = player.UserId, station = st.id, level = st.level,
		id = st.level.id, def = st.def, term = term, sess = sess, cwd = term.cwd, out = {}, clear = false,
	}, Ctx)
	ctx.fs = st.def.fs and st.def.fs(ctx) or {}
	return ctx
end

-- Runs one line for a player at a station. Returns (lines, clear).
-- Callers (Terminals) have already checked: the station is open for this player, they stand
-- next to it, the line is clean and within the rate limit.
function Shell.exec(self: any, player: any, sid: string, line: string): ({ string }, boolean)
	local st = self.stations[sid]
	if not st then return { "No such terminal." }, false end
	local sess = self:session(player)
	local term = sess.shells[sid]
	if not term then
		self:open(player, sid)
		term = sess.shells[sid]
	end
	local ctx = self:ctx(player, st, term, sess)
	local lock = sess.lockUntil[sid]
	if lock and lock > os.clock() then
		ctx:say(string.format("LOCKED OUT for %d more seconds. (A wrong answer triggered the lock.)", math.ceil(lock - os.clock())))
		return ctx.out, false
	end
	local args = Shell.tokens(line)
	local name = string.lower(table.remove(args, 1) or "")
	if name == "" then return ctx.out, false end
	ctx:say("> " .. line)
	local f = (st.def.commands and st.def.commands[name]) or Builtins[name]
	if not f and Owner[name] then
		if self:isOwner(player) then
			f = Owner[name]
		else
			self.deps.CheatLog.add(player, "owner command", name .. " at " .. sid)
			ctx:say(name .. ": permission denied.")
			return ctx.out, false
		end
	end
	if not f then
		ctx:say(name .. ": command not found. Type help.")
		return ctx.out, false
	end
	local ok, err = pcall(f, ctx, args)
	if not ok then
		warn("[CC2] command error at " .. sid .. ": " .. tostring(err))
		ctx:say("The terminal glitched. Try again.")
	end
	return ctx.out, ctx.clear
end

-- Locks a station for a player for some seconds (a fair trap: the message says why and for how long).
function Shell.lock(self: any, player: any, sid: string, seconds: number)
	self:session(player).lockUntil[sid] = os.clock() + seconds
end

return Shell
