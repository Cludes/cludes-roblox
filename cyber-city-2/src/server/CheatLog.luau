--!strict
-- The cheat log: copied flags, skipped steps, impossible movement, owner commands tried by others,
-- bad remote input. It flags, it never punishes. The owner reads it in game with `cheatlog`.
-- Kept in memory (last 200) and appended to a DataStore key every 60 s so it survives restarts.
local CheatLog = {}

export type Entry = { t: number, uid: number, name: string, kind: string, detail: string }

local entries: { Entry } = {}
local pending: { Entry } = {}
local MAX = 200

function CheatLog.add(player: any, kind: string, detail: string)
	local e = {
		t = os.time(),
		uid = player and player.UserId or 0,
		name = player and player.Name or "?",
		kind = kind,
		detail = string.sub(detail, 1, 120),
	}
	table.insert(entries, e)
	if #entries > MAX then table.remove(entries, 1) end
	table.insert(pending, e)
end

function CheatLog.list(): { Entry }
	return entries
end

function CheatLog.count(kind: string?, uid: number?): number
	local n = 0
	for _, e in entries do
		if (kind == nil or e.kind == kind) and (uid == nil or e.uid == uid) then n += 1 end
	end
	return n
end

function CheatLog.format(e: Entry): string
	return string.format("%s  %s (%d)  %s: %s", os.date("!%d %b %H:%M", e.t), e.name, e.uid, e.kind, e.detail)
end

function CheatLog.clearForTests()
	table.clear(entries)
	table.clear(pending)
end

-- Persist pending entries into the store (keeps the newest MAX). Safe to call often.
function CheatLog.flush(store: any)
	if #pending == 0 or not store then return end
	local batch = table.clone(pending)
	table.clear(pending)
	local ok = pcall(function()
		store:UpdateAsync("log", function(old)
			local list = type(old) == "table" and old or {}
			for _, e in batch do table.insert(list, e) end
			while #list > MAX do table.remove(list, 1) end
			return list
		end)
	end)
	if not ok then
		for _, e in batch do table.insert(pending, e) end
	end
end

-- Older entries from earlier servers, for the owner's `cheatlog all`.
function CheatLog.loadSaved(store: any): { Entry }
	local ok, list = pcall(function() return store:GetAsync("log") end)
	if ok and type(list) == "table" then return list end
	return {}
end

return CheatLog
