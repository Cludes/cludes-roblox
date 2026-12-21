--!strict
-- Saved progress per player. DataStore "CyberCity2_v1" live, "CyberCity2_test" in Studio, so tests
-- never touch real saves. Keys are "User_<userId>" and every write passes the userId, so Roblox
-- can delete the data on a right-to-be-forgotten request.
-- Safety: a player whose load failed is never saved (that would overwrite real data with an
-- empty record); loads and saves retry with backoff; autosave every 60 s; BindToClose saves all.
local Progress = {}
Progress.__index = Progress

export type Data = {
	v: number,
	xp: number,
	found: { [string]: boolean },
	handed: { [string]: boolean },
	hints: { [string]: number },
	bonus: { [string]: boolean },
	bestLap: number?, -- Cyber Circuit best lap in seconds
	daily: number?, -- UTC day number of the last daily mission solved
	streak: number?, -- consecutive days of daily missions
}

function Progress.blank(): Data
	return { v = 1, xp = 0, found = {}, handed = {}, hints = {}, bonus = {} }
end

-- Fills missing fields and drops unknown ones, so old or damaged records load safely.
function Progress.normalise(raw: any): Data
	local d = Progress.blank()
	if type(raw) ~= "table" then return d end
	if type(raw.xp) == "number" and raw.xp >= 0 and raw.xp < 1e7 then d.xp = math.floor(raw.xp) end
	for _, k in { "found", "handed", "bonus" } do
		if type(raw[k]) == "table" then
			for id, v in raw[k] do
				if type(id) == "string" and #id <= 16 and v == true then (d :: any)[k][id] = true end
			end
		end
	end
	if type(raw.bestLap) == "number" and raw.bestLap >= 10 and raw.bestLap < 3600 then d.bestLap = math.floor(raw.bestLap * 100 + 0.5) / 100 end
	if type(raw.daily) == "number" and raw.daily >= 0 and raw.daily < 1e6 then d.daily = math.floor(raw.daily) end
	if type(raw.streak) == "number" and raw.streak >= 1 and raw.streak < 1e5 then d.streak = math.floor(raw.streak) end
	if type(raw.hints) == "table" then
		for id, n in raw.hints do
			if type(id) == "string" and #id <= 16 and type(n) == "number" and n >= 0 and n <= 3 then d.hints[id] = math.floor(n) end
		end
	end
	return d
end

-- store: anything with GetAsync/UpdateAsync (a DataStore, or a fake in tests).
-- wait: injectable delay (task.wait live, a no-op in tests).
function Progress.new(store: any, wait: ((number) -> ())?)
	local self = setmetatable({}, Progress)
	self.store = store
	self.wait = wait or function(s) task.wait(s) end
	self.data = {} :: { [number]: Data }
	self.loaded = {} :: { [number]: boolean } -- true only after a successful load
	self.dirty = {} :: { [number]: boolean }
	return self
end

local function key(uid: number): string
	return "User_" .. tostring(uid)
end
Progress.key = key

function Progress.retry(self: any, f: () -> any, tries: number): (boolean, any)
	local ok, res = false, nil
	for i = 1, tries do
		ok, res = pcall(f)
		if ok then return true, res end
		if i < tries then self.wait(math.min(2 ^ i, 8)) end
	end
	return false, res
end

-- Returns true when the player's data is ready to use and safe to save.
function Progress.load(self: any, uid: number): boolean
	local ok, raw = self:retry(function()
		return self.store:GetAsync(key(uid))
	end, 4)
	if not ok then
		self.data[uid] = Progress.blank() -- playable, but never saved
		self.loaded[uid] = false
		return false
	end
	self.data[uid] = Progress.normalise(raw)
	self.loaded[uid] = true
	return true
end

function Progress.get(self: any, uid: number): Data?
	return self.data[uid]
end

function Progress.mark(self: any, uid: number)
	self.dirty[uid] = true
end

-- Saves if loaded and dirty (or forced). Returns "saved", "skipped" or "failed".
function Progress.save(self: any, uid: number, force: boolean?): string
	local d = self.data[uid]
	if not d or not self.loaded[uid] then return "skipped" end
	if not force and not self.dirty[uid] then return "skipped" end
	local ok = self:retry(function()
		return self.store:UpdateAsync(key(uid), function(_old)
			return d, { uid }
		end)
	end, 4)
	if ok then
		self.dirty[uid] = false
		return "saved"
	end
	return "failed"
end

function Progress.release(self: any, uid: number)
	self.data[uid] = nil
	self.loaded[uid] = nil
	self.dirty[uid] = nil
end

-- The live store for this place.
function Progress.liveStore()
	local name = game:GetService("RunService"):IsStudio() and "CyberCity2_test" or "CyberCity2_v1"
	return game:GetService("DataStoreService"):GetDataStore(name), name
end

return Progress
