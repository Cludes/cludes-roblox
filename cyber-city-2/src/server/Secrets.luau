--!strict
-- Secrets, rolled fresh for every server. Nothing secret is stored in a script, an attribute,
-- the repo or anything the client can read: values are derived on demand from a server seed that
-- only exists in this module's memory. Per-player values mix in the UserId, so two players get
-- different answers and cannot share them.
local Secrets = {}
Secrets.__index = Secrets

-- FNV-1a 32-bit. Not cryptographic, but the seed never leaves the server, so players cannot
-- reproduce the outputs.
local function fnv(s: string): number
	local h = 0x811C9DC5
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (h * 0x193 + bit32.band(h, 0xFF) * 0x1000000) % 4294967296
	end
	return h
end
Secrets.fnv = fnv

export type Secrets = typeof(setmetatable({} :: { seed: string }, Secrets))

-- seed: optional (tests pass a fixed one); live servers combine a GUID and Random entropy.
function Secrets.new(seed: string?): Secrets
	local s = seed
	if not s then
		local guid = game:GetService("HttpService"):GenerateGUID(false)
		s = guid .. ":" .. tostring(Random.new():NextInteger(0, 2 ^ 30))
	end
	return setmetatable({ seed = s :: string }, Secrets)
end

-- A stream of 32-bit numbers for (userId, key): uid 0 means "shared by everyone on this server".
function Secrets.word32(self: Secrets, uid: number, key: string, i: number?): number
	return fnv(self.seed .. "|" .. tostring(uid) .. "|" .. key .. "|" .. tostring(i or 0))
end

function Secrets.hex(self: Secrets, uid: number, key: string, n: number): string
	local out = {}
	local i = 0
	while #table.concat(out) < n do
		table.insert(out, string.format("%08x", self:word32(uid, key, i)))
		i += 1
	end
	return string.sub(table.concat(out), 1, n)
end

function Secrets.int(self: Secrets, uid: number, key: string, lo: number, hi: number): number
	return lo + self:word32(uid, key) % (hi - lo + 1)
end

function Secrets.pick<T>(self: Secrets, uid: number, key: string, list: { T }): T
	return list[self:word32(uid, key) % #list + 1]
end

-- Digits as a string, e.g. a PIN: leading zeros kept.
function Secrets.digits(self: Secrets, uid: number, key: string, n: number): string
	local out = {}
	for i = 1, n do
		table.insert(out, tostring(self:word32(uid, key, i) % 10))
	end
	return table.concat(out)
end

-- The flag for a challenge, per player: CC2{slug_8hex}.
function Secrets.flag(self: Secrets, uid: number, id: string, slug: string): string
	return "CC2{" .. slug .. "_" .. self:hex(uid, "flag:" .. id, 8) .. "}"
end

-- Invented words for passwords and names. Nothing here belongs to a real person.
Secrets.Words = {
	"falcon", "maple", "comet", "pickle", "rocket", "walrus", "cactus", "noodle", "pixel", "turbo",
	"marble", "biscuit", "tornado", "pepper", "glacier", "banjo", "nebula", "waffle", "otter", "lantern",
	"quartz", "mango", "zeppelin", "badger", "cobalt", "pretzel", "meteor", "kayak", "sprocket", "tundra",
}
Secrets.Pets = { "Biscuit", "Nugget", "Pickles", "Waffles", "Sprocket", "Mochi", "Gizmo", "Pixel", "Turbo", "Noodle" }

return Secrets
