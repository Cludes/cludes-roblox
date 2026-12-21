-- Cyber City 2 server entry point: wires progress, secrets, the shell, terminals, metro,
-- the movement guard and the per-player state the client uses for the map, beacons and waypoint.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")

local CC2 = script.Parent
local Layout = require(ReplicatedStorage:WaitForChild("CC2"):WaitForChild("Layout"))
local Rules = require(CC2.Rules)
local Secrets = require(CC2.Secrets)
local Net = require(CC2.Net)
local Progress = require(CC2.Progress)
local CheatLog = require(CC2.CheatLog)
local Guard = require(CC2.Guard)
local Shell = require(CC2.Shell)
local Terminals = require(CC2.Terminals)
local Metro = require(CC2.Metro)
local Cars = require(CC2.Cars)
local Race = require(CC2.Race)
local Caches = require(CC2.Caches)
local Drones = require(CC2.Drones)
local Suit = require(CC2.Suit)
local Scores = require(CC2.Scores)
local Daily = require(CC2.Daily)
local Badges = require(CC2.Badges)

local levels = {}
for _, m in CC2.Levels:GetChildren() do
	if m:IsA("ModuleScript") then
		local lvl = require(m)
		levels[lvl.id] = lvl
	end
end

local secrets = Secrets.new()
local store, storeName = Progress.liveStore()
local progress = Progress.new(store)
local cheatStore = DataStoreService:GetDataStore(RunService:IsStudio() and "CyberCity2_cheatlog_test" or "CyberCity2_cheatlog_v1")
local remotes = Net.setup()
local creatorId = game.CreatorType == Enum.CreatorType.User and game.CreatorId or 0
local scores: any = nil

-- Every server-to-client message goes through send, so the Studio test harness can read what a
-- player would see.
local tap: ((Player, string, any) -> ())? = nil
local function send(player: Player, kind: string, data: any)
	remotes.Out:FireClient(player, kind, data)
	if tap then tap(player, kind, data) end
end

local function pushState(uid: number)
	local player = Players:GetPlayerByUserId(uid)
	local d = progress:get(uid)
	if not player or not d then return end
	local status = {}
	for _, id in Rules.Chain do status[id] = Rules.status(id, d) end
	send(player, "state", { status = status, xp = d.xp, rank = Rules.rank(d.xp), next = Rules.next(d), saved = progress.loaded[uid] == true })
	if scores then scores.refresh() end
	Badges.check(player, d)
end

local shell = Shell.new({
	Rules = Rules,
	Secrets = secrets,
	Progress = progress,
	CheatLog = CheatLog,
	Levels = levels,
	Weeks = Layout.Weeks,
	Layout = Layout,
	creatorId = creatorId,
	Daily = Daily,
	cheatStore = cheatStore,
	onChange = pushState,
})

-- Per-server clue text in the world (shared secrets only; per-player ones stay in terminals).
for id, lvl in levels do
	if lvl.setup then
		local ok, err = pcall(lvl.setup, workspace:WaitForChild("City"), secrets)
		if not ok then warn("[CC2] setup failed for " .. id .. ": " .. tostring(err)) end
	end
end

local function onJoin(player: Player)
	local ok = progress:load(player.UserId)
	if not ok then
		send(player, "toast", "Your save could not be loaded, so progress this visit will not be saved. Rejoin later to try again.")
	end
	pushState(player.UserId)
end
Players.PlayerAdded:Connect(onJoin)
for _, p in Players:GetPlayers() do task.spawn(onJoin, p) end

Players.PlayerRemoving:Connect(function(player)
	progress:save(player.UserId)
	if scores then scores.push(player.UserId) end
	progress:release(player.UserId)
	shell:forget(player)
	if scores then scores.refresh() end
end)

task.spawn(function()
	while true do
		task.wait(60)
		for _, p in Players:GetPlayers() do progress:save(p.UserId) end
		if scores then scores.pushAll() end
		CheatLog.flush(cheatStore)
	end
end)

game:BindToClose(function()
	for _, p in Players:GetPlayers() do
		task.spawn(function() progress:save(p.UserId, true) end)
	end
	CheatLog.flush(cheatStore)
	task.wait(2)
end)

-- Input Action System context for the client's map key (M on keyboard, Select on gamepad;
-- touch uses the HUD button).
if not ReplicatedStorage:FindFirstChild("CC2Inputs") then
	local folder = Instance.new("Folder")
	folder.Name = "CC2Inputs"
	local context = Instance.new("InputContext")
	context.Name = "CityContext"
	context.Parent = folder
	local action = Instance.new("InputAction")
	action.Name = "MapAction"
	action.Type = Enum.InputActionType.Bool
	action.Parent = context
	for _, key in { Enum.KeyCode.M, Enum.KeyCode.ButtonSelect } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	folder.Parent = ReplicatedStorage
end

Guard.start(CheatLog)
local metroRide = Metro.start({ send = send, Guard = Guard, CheatLog = CheatLog, Layout = Layout })
Cars.start({ Layout = Layout })
scores = Scores.start({
	Layout = Layout,
	Progress = progress,
	creatorId = creatorId,
	allTime = DataStoreService:GetOrderedDataStore(RunService:IsStudio() and "CyberCity2_xp_test" or "CyberCity2_xp_v1"),
})
Race.start({ Layout = Layout, send = send, Progress = progress, CheatLog = CheatLog, Scores = Scores, creatorId = creatorId })
Caches.start({ Progress = progress, send = send, onChange = pushState })
Drones.start({ Layout = Layout, Progress = progress, Guard = Guard, send = send })
Suit.start({ Layout = Layout, Progress = progress, send = send })
Terminals.start({
	Shell = shell,
	Net = Net,
	Rules = Rules,
	Progress = progress,
	CheatLog = CheatLog,
	remotes = remotes,
	send = send,
	pushState = pushState,
	onReq = { metro = metroRide },
})

-- Studio only: a hook the solve harness and the cheat suite use to run inside this script's
-- context. It does not exist on live servers, and clients can never reach ServerStorage.
-- The solve harness gets only what a player has: terminals, the world's visible text, the metro,
-- and moving its own character. It cannot reach the secrets. The cheat suite gets everything,
-- because its job is to attack the internals.
if RunService:IsStudio() then
	local function capture(player: Player, f: () -> ()): { any }
		local got = {}
		local old = tap
		tap = function(p, kind, data)
			if p == player then table.insert(got, { kind = kind, data = data }) end
		end
		local ok, err = pcall(f)
		tap = old
		if not ok then error(err, 0) end
		return got
	end
	local function lines(msgs: { any }): { string }
		local out = {}
		for _, m in msgs do
			if type(m.data) == "table" and m.data.lines then
				for _, l in m.data.lines do table.insert(out, l) end
			elseif type(m.data) == "string" then
				table.insert(out, "[" .. m.kind .. "] " .. m.data)
			elseif type(m.data) == "table" and m.data.reason then
				table.insert(out, "[" .. m.kind .. "] " .. m.data.reason)
			end
		end
		return out
	end
	local function playerApi()
		return {
			Layout = Layout,
			players = function() return Players:GetPlayers() end,
			-- Press E on a terminal: returns what the screen shows.
			use = function(player: Player, sid: string) return lines(capture(player, function() Terminals.open(player, sid) end)) end,
			-- Type a line into the open terminal: returns the output lines.
			type = function(player: Player, sid: string, line: string) return lines(capture(player, function() Terminals.onCmd(player, sid, line) end)) end,
			-- Walk up to a station's screen (moved directly; the guard is told, like a long walk).
			walkTo = function(player: Player, sid: string)
				local part = Terminals.screens[sid]
				assert(part, "no station " .. sid)
				Guard.allow(player, 2)
				player.Character:PivotTo(part.CFrame * CFrame.new(0, 0, -4) * CFrame.Angles(0, math.pi, 0))
				task.wait(0.1)
			end,
			-- All text visible on in-world signs and screens under a model or part name.
			read = function(name: string): { string }
				local out = {}
				for _, inst in workspace:GetDescendants() do
					if inst.Name == name then
						for _, t in inst:GetDescendants() do
							if t:IsA("TextLabel") then table.insert(out, t.Text) end
						end
					end
				end
				return out
			end,
			ride = function(player: Player, stop: string) return lines(capture(player, function() metroRide(player, stop) end)) end,
			chain = function() return Rules.Chain end,
			-- Waits for the player's first save load to finish (it retries for a while in Studio).
			waitLoaded = function(player: Player)
				local waited = 0
				while progress.loaded[player.UserId] == nil and waited < 40 do
					waited += task.wait(0.2)
				end
			end,
			-- Test fixture: start the player from a blank record. Studio test store only.
			reset = function(player: Player)
				assert(storeName == "CyberCity2_test", "reset only works on the Studio test store")
				progress.data[player.UserId] = Progress.blank()
				progress.loaded[player.UserId] = true
				progress:mark(player.UserId)
				shell:forget(player)
				shell:clearPenalties(player)
				pushState(player.UserId)
			end,
			stations = function()
				local list = {}
				for sid in Terminals.screens do table.insert(list, sid) end
				table.sort(list)
				return list
			end,
			-- The map/beacon state the client receives.
			state = function(player: Player)
				local msgs = capture(player, function() pushState(player.UserId) end)
				return msgs[1] and msgs[1].data
			end,
		}
	end
	local hook = Instance.new("BindableFunction")
	hook.Name = "CC2TestHook"
	hook.OnInvoke = function(which: string)
		local tests = ServerStorage:FindFirstChild("CC2Tests")
		local mod = tests and tests:FindFirstChild(which)
		if not mod then return "no test module " .. tostring(which) end
		local api = playerApi()
		if which ~= "harness" then
			api.internals = {
				Shell = shell, Terminals = Terminals, Progress = progress, CheatLog = CheatLog, Guard = Guard,
				Rules = Rules, Net = Net, levels = levels, storeName = storeName, capture = capture, lines = lines,
			}
		end
		local copy = mod:Clone()
		copy.Parent = tests
		local ok, res = pcall(function() return require(copy)(api) end)
		copy:Destroy()
		return ok and res or ("error: " .. tostring(res))
	end
	hook.Parent = ServerStorage
end

print(string.format("[CC2] server ready: %d challenges, store %s", (function()
	local n = 0
	for _ in levels do n += 1 end
	return n
end)(), storeName))
