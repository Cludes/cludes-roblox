-- Progress: XP, ranks and captured flags, saved in a DataStore.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local Levels = require(script.Parent:WaitForChild("Levels"))

local P = {}
P.RANKS = { { 0, "Script Kiddie" }, { 300, "Apprentice" }, { 1200, "Hacker" }, { 2800, "Elite" }, { 5450, "Cyber Legend" } }
P.Changed = Instance.new("BindableEvent")

local store
pcall(function() store = DSS:GetDataStore("CyberCity_v1") end)
local data = {}
local remotes

function P.rankOf(xp)
	local r = P.RANKS[1][2]
	for _, x in P.RANKS do if xp >= x[1] then r = x[2] end end
	return r
end
local function nextRank(xp)
	for _, x in P.RANKS do if xp < x[1] then return x[2], x[1] end end
	return nil, nil
end

function P.xp(p) return data[p] and data[p].xp or 0 end
function P.has(p, id) return data[p] ~= nil and data[p].flags[id] == true end
function P.missing(p, ids)
	local out = {}
	for _, id in ids do
		if not P.has(p, id) then
			for _, m in Levels.missions do if m.id == id then table.insert(out, m.name) end end
		end
	end
	return out
end
function P.rank(p) return P.rankOf(P.xp(p)) end

local function count(d) local n = 0 for _ in d.flags do n += 1 end return n end

local function publicMissions(d)
	local out = {}
	for _, m in Levels.missions do
		table.insert(out, { id = m.id, name = m.name, topic = m.topic, xp = m.xp, where = m.where, brief = m.brief, done = d.flags[m.id] == true })
	end
	return out
end

function P.push(p)
	local d = data[p]
	if not d then return end
	local ls = p:FindFirstChild("leaderstats")
	if ls then
		ls.XP.Value = d.xp
		ls.Rank.Value = P.rankOf(d.xp)
		ls.Flags.Value = count(d)
	end
	local nr, nx = nextRank(d.xp)
	local prevXp = 0
	for _, x in P.RANKS do if d.xp >= x[1] then prevXp = x[1] end end
	if remotes then
		remotes.Progress:FireClient(p, { xp = d.xp, rank = P.rankOf(d.xp), nextRank = nr, nextXp = nx, prevXp = prevXp, flags = count(d), total = #Levels.missions, missions = publicMissions(d) })
	end
	P.Changed:Fire()
end

function P.missionText(p)
	local d = data[p]
	local out = {}
	for _, m in Levels.missions do
		table.insert(out, string.format("[%s] %s  (%d XP)\n      %s\n      Where: %s", d.flags[m.id] and "DONE" or "    ", m.name, m.xp, m.brief, m.where))
	end
	return table.concat(out, "\n")
end

-- never save a player whose progress failed to load (that would overwrite it with zero);
-- retry a failed save, and leave it marked dirty for the autosave if it still fails
local function save(p)
	local d = data[p]
	if not d or not store or not d.loaded then return end
	d.dirty = false
	local value = { xp = d.xp, flags = d.flags, bonus = d.bonus, keys = d.keys, found = d.found }
	for attempt = 1, 3 do
		if pcall(function() store:SetAsync("u" .. p.UserId, value) end) then return end
		task.wait(2 * attempt)
	end
	d.dirty = true
	warn("[CyberCity] could not save progress for " .. p.Name)
end

-- flags only count once the player has uncovered them in the level (so a flag copied from
-- somewhere else is refused at HQ). Terminal shows every output line to notice(); a level is
-- found once all of its proof lines (default: the flag itself) have appeared on that player's screen.
function P.earn(p, id)
	local d = data[p]
	if not d or d.found[id] then return end
	d.found[id] = true
	task.spawn(save, p)
end
function P.notice(p, text)
	local d = data[p]
	if not d then return end
	for _, m in Levels.missions do
		if not d.found[m.id] then
			d.seen[m.id] = d.seen[m.id] or {}
			local all = true
			for i, line in m.proof or { m.flag } do
				if text:find(line, 1, true) then d.seen[m.id][i] = true end
				if not d.seen[m.id][i] then all = false end
			end
			if all then P.earn(p, m.id) end
		end
	end
end

-- car keys won in a level (the supercar), kept even before the flag is handed in
function P.giveKey(p, name)
	p:SetAttribute("CarKey_" .. name, true)
	local d = data[p]
	if d and not d.keys[name] then
		d.keys[name] = true
		task.spawn(save, p)
	end
end

function P.submit(p, flag)
	local d = data[p]
	for _, m in Levels.missions do
		if flag == m.flag then
			if d.flags[m.id] then return "Already captured: " .. m.name end
			if not d.found[m.id] then
				return "Nice try! HQ only accepts flags you've uncovered yourself. Go and find it in " .. m.name .. "."
			end
			local before = P.rankOf(d.xp)
			d.flags[m.id] = true
			d.xp += m.xp
			P.push(p)
			task.spawn(save, p)
			if remotes then
				remotes.Toast:FireClient(p, "FLAG CAPTURED  +" .. m.xp .. " XP", "ok")
				if P.rankOf(d.xp) ~= before then remotes.Toast:FireClient(p, "RANK UP: " .. P.rankOf(d.xp), "rank") end
			end
			return "CORRECT! " .. m.name .. " complete. +" .. m.xp .. " XP"
		end
	end
	return "That flag is not valid. Flags are case sensitive and include FLAG{ }."
end

-- one-off bonus XP (getaways), keyed so it can only be earned once
function P.hasBonus(p, key) return data[p] ~= nil and data[p].bonus[key] == true end
function P.bonus(p, key, xp)
	local d = data[p]
	if not d or d.bonus[key] then return false end
	local before = P.rankOf(d.xp)
	d.bonus[key] = true
	d.xp += xp
	P.push(p)
	task.spawn(save, p)
	if remotes and P.rankOf(d.xp) ~= before then remotes.Toast:FireClient(p, "RANK UP: " .. P.rankOf(d.xp), "rank") end
	return true
end

local function onJoin(p)
	local ls = Instance.new("Folder"); ls.Name = "leaderstats"; ls.Parent = p
	local xp = Instance.new("IntValue"); xp.Name = "XP"; xp.Parent = ls
	local rank = Instance.new("StringValue"); rank.Name = "Rank"; rank.Parent = ls
	local flags = Instance.new("IntValue"); flags.Name = "Flags"; flags.Parent = ls
	local saved, ok = nil, false
	if store then
		for attempt = 1, 3 do
			ok = pcall(function() saved = store:GetAsync("u" .. p.UserId) end)
			if ok then break end
			task.wait(2 * attempt)
		end
	end
	if not p.Parent then return end
	data[p] = { xp = saved and saved.xp or 0, flags = saved and saved.flags or {}, bonus = saved and saved.bonus or {},
		keys = saved and saved.keys or {}, found = saved and saved.found or {}, seen = {}, loaded = ok }
	for name in data[p].keys do p:SetAttribute("CarKey_" .. name, true) end
	P.push(p)
	if not ok and remotes and not RunService:IsStudio() then
		remotes.Toast:FireClient(p, "Couldn't load your saved progress, so this visit won't be saved. Rejoin to try again.", "alarm")
	end
end

function P.init(r)
	remotes = r
	for _, p in Players:GetPlayers() do task.spawn(onJoin, p) end
	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(function(p) save(p); data[p] = nil end)
	-- on shutdown, save everyone at once and wait (Roblox allows about 30 s)
	game:BindToClose(function()
		local pending = 0
		for p in data do
			pending += 1
			task.spawn(function() save(p); pending -= 1 end)
		end
		local t0 = os.clock()
		while pending > 0 and os.clock() - t0 < 25 do task.wait(0.2) end
	end)
	-- autosave: retry anything that failed to save
	task.spawn(function()
		while true do
			task.wait(60)
			for p, d in data do if d.dirty then task.spawn(save, p) end end
		end
	end)
end

function P.top(n)
	local list = {}
	for p, d in data do table.insert(list, { name = p.Name, xp = d.xp }) end
	table.sort(list, function(a, b) return a.xp > b.xp end)
	local out = {}
	for i = 1, math.min(n, #list) do out[i] = list[i] end
	return out
end

return P
