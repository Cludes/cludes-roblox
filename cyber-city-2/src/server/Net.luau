--!strict
-- Remote input checks: types, lengths, characters and per-player rate limits.
-- Clients only ever send a line of text or a small request; everything else is decided here
-- and in the modules that act on it. Pure apart from the remotes Net.setup creates.
local Net = {}

Net.MAX_LINE = 160 -- longest terminal line accepted

-- A terminal line: a string of printable ASCII, 1..MAX_LINE long after trimming.
function Net.cleanLine(v: any): string?
	if type(v) ~= "string" then return nil end
	if #v == 0 or #v > Net.MAX_LINE then return nil end
	if string.find(v, "[^\32-\126]") then return nil end
	local t = string.match(v, "^%s*(.-)%s*$") :: string
	if #t == 0 then return nil end
	return t
end

-- A short identifier from a fixed set (station ids, stop keys, request kinds).
function Net.cleanKey(v: any, maxLen: number?): string?
	if type(v) ~= "string" then return nil end
	if #v == 0 or #v > (maxLen or 32) then return nil end
	if not string.match(v, "^[%w_%-]+$") then return nil end
	return v
end

-- Token bucket per player and channel. clock is injectable for tests.
export type Limiter = { rate: number, burst: number, clock: () -> number, buckets: { [any]: { t: number, tokens: number } } }

function Net.limiter(rate: number, burst: number, clock: (() -> number)?): Limiter
	return { rate = rate, burst = burst, clock = clock or os.clock, buckets = {} }
end

function Net.allow(l: Limiter, who: any): boolean
	local now = l.clock()
	local b = l.buckets[who]
	if not b then
		b = { t = now, tokens = l.burst }
		l.buckets[who] = b
	end
	b.tokens = math.min(l.burst, b.tokens + (now - b.t) * l.rate)
	b.t = now
	if b.tokens >= 1 then
		b.tokens -= 1
		return true
	end
	return false
end

function Net.forget(l: Limiter, who: any)
	l.buckets[who] = nil
end

-- Creates (or reuses) the remotes under ReplicatedStorage.CC2Remotes.
-- Cmd   client -> server: (stationId: string, line: string) a terminal line
-- Req   client -> server: (kind: string, arg: string?) close terminal, metro ride, map refresh
-- Out   server -> client: (kind: string, data: any) terminal output, open/close, menus, state
function Net.setup(): { Cmd: RemoteEvent, Req: RemoteEvent, Out: RemoteEvent }
	local RS = game:GetService("ReplicatedStorage")
	local folder = RS:FindFirstChild("CC2Remotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "CC2Remotes"
		folder.Parent = RS
	end
	local function ev(name: string): RemoteEvent
		local e = folder:FindFirstChild(name)
		if not e then
			e = Instance.new("RemoteEvent")
			e.Name = name
			e.Parent = folder
		end
		return e :: RemoteEvent
	end
	return { Cmd = ev("Cmd"), Req = ev("Req"), Out = ev("Out") }
end

return Net
