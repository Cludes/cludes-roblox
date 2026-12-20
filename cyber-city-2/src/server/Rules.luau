--!strict
-- Progression rules, pure (no Roblox services), so they are unit-testable.
-- Challenge ids: "1".."40" levels, "B1".."B8" district bosses, "F" Apex Tower.
-- The chain is linear: L1..L5, B1, L6..L10, B2, ... L36..L40, B8, F. A challenge is available once
-- the one before it is handed in. Bosses also need their five levels, Apex all eight bosses
-- (checked explicitly too, as a second line of defence).
local Rules = {}

local chain = {}
for district = 1, 8 do
	for k = 1, 5 do
		table.insert(chain, tostring((district - 1) * 5 + k))
	end
	table.insert(chain, "B" .. district)
end
table.insert(chain, "F")
Rules.Chain = chain

local index = {}
for i, id in chain do index[id] = i end

function Rules.isId(id: any): boolean
	return type(id) == "string" and index[id] ~= nil
end

function Rules.kind(id: string): string
	if id == "F" then return "final" end
	if string.sub(id, 1, 1) == "B" then return "boss" end
	return "level"
end

-- District number (1..8) a level or boss belongs to; 0 for F.
function Rules.district(id: string): number
	if id == "F" then return 0 end
	if string.sub(id, 1, 1) == "B" then return tonumber(string.sub(id, 2)) :: number end
	return math.floor((tonumber(id) :: number - 1) / 5) + 1
end

export type Progress = { handed: { [string]: boolean }, found: { [string]: boolean } }

function Rules.prereqsMet(id: string, p: Progress): boolean
	local i = index[id]
	if not i then return false end
	if i > 1 and not p.handed[chain[i - 1]] then return false end
	local k = Rules.kind(id)
	if k == "boss" then
		local d = Rules.district(id)
		for n = (d - 1) * 5 + 1, d * 5 do
			if not p.handed[tostring(n)] then return false end
		end
	elseif k == "final" then
		for b = 1, 8 do
			if not p.handed["B" .. b] then return false end
		end
	end
	return true
end

-- "locked" | "available" | "found" | "handed"
function Rules.status(id: string, p: Progress): string
	if p.handed[id] then return "handed" end
	if not Rules.prereqsMet(id, p) then return "locked" end
	if p.found[id] then return "found" end
	return "available"
end

-- XP for handing in: levels grow inside a district and across districts; hints cost 10% each,
-- never below half the reward.
function Rules.reward(id: string, hintsUsed: number): number
	local k = Rules.kind(id)
	local base
	if k == "final" then
		base = 3000
	elseif k == "boss" then
		base = 400 + 50 * Rules.district(id)
	else
		local n = tonumber(id) :: number
		base = 100 + 10 * ((n - 1) % 5) + 20 * (Rules.district(id) - 1)
	end
	local cut = math.min(hintsUsed, 5) * 0.1
	return math.floor(base * (1 - cut) + 0.5)
end

Rules.Ranks = {
	{ xp = 0, name = "Script Kiddie" },
	{ xp = 600, name = "Packet Pusher" },
	{ xp = 1800, name = "Code Breaker" },
	{ xp = 3600, name = "Shell Runner" },
	{ xp = 6000, name = "Root Hunter" },
	{ xp = 9000, name = "Zero Day" },
	{ xp = 12500, name = "Apex Legend" },
}

function Rules.rank(xp: number): string
	local name = Rules.Ranks[1].name
	for _, r in Rules.Ranks do
		if xp >= r.xp then name = r.name end
	end
	return name
end

-- The next challenge the player should do, or nil when everything is handed in.
function Rules.next(p: Progress): string?
	for _, id in chain do
		if not p.handed[id] then return id end
	end
	return nil
end

return Rules
