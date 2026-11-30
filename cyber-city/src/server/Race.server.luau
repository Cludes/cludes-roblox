-- Race: time-trial laps on Cyber Circuit. Drive any DriveCar over the start line, pass the seven
-- checkpoints in order and cross the line again. Best laps go on the pit board and in an OrderedDataStore.
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local DSS = game:GetService("DataStoreService")
local RS = game:GetService("ReplicatedStorage")

local remotes = RS:WaitForChild("CyberCityRemotes")
local track = workspace:WaitForChild("CyberCity"):WaitForChild("Track")
local rows = track:WaitForChild("LapBoard").SurfaceGui.BG.Rows
local N = 8
local MIN_LAP = 12000 -- ms; a flat-out rocket car lap is about 18 s
local gates = {}
for i = 0, N - 1 do gates[i] = track.Gates["Gate" .. i] end

local store
pcall(function() store = DSS:GetOrderedDataStore("CyberCity_laps_v1") end)
local best = {}  -- userId -> { name, ms }
local state = {} -- player -> { next, t0, inside }

local function fmt(ms) return string.format("%d:%06.3f", ms // 60000, (ms % 60000) / 1000) end

local function refresh()
	local list = {}
	for _, e in best do table.insert(list, e) end
	table.sort(list, function(a, b) return a.ms < b.ms end)
	local out = {}
	for i = 1, math.min(8, #list) do table.insert(out, string.format("%d. %-16s %s", i, list[i].name, fmt(list[i].ms))) end
	rows.Text = #out > 0 and table.concat(out, "\n") or "No laps yet. Drive through the start line!"
end

task.spawn(function()
	if store then
		pcall(function()
			for _, e in store:GetSortedAsync(true, 8):GetCurrentPage() do
				local id = tonumber((e.key:gsub("^u", "")))
				if id and not best[id] then
					local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, id)
					best[id] = { name = ok and name or ("#" .. id), ms = e.value }
				end
			end
		end)
	end
	refresh()
end)

-- returns: personal best?, track record?
local function record(p, ms)
	local isRecord = true
	for _, e in best do if e.ms <= ms then isRecord = false break end end
	local mine = best[p.UserId]
	if mine and mine.ms <= ms then return false, false end
	best[p.UserId] = { name = p.Name, ms = ms }
	refresh()
	if store then
		task.spawn(pcall, function()
			store:UpdateAsync("u" .. p.UserId, function(old) if old and old <= ms then return nil end return ms end)
		end)
	end
	return true, isRecord
end

local function carOf(p)
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if seat and seat:IsA("VehicleSeat") and CS:HasTag(seat.Parent, "DriveCar") then return seat.Parent end
	return nil
end

local function inside(gate, pos)
	local r = gate.CFrame:PointToObjectSpace(pos)
	return math.abs(r.X) < gate.Size.X / 2 and math.abs(r.Y) < gate.Size.Y / 2 and math.abs(r.Z) < gate.Size.Z / 2
end

local function step(p)
	local car = carOf(p)
	if not car then
		if state[p] then state[p] = nil; remotes.Race:FireClient(p, "stop") end
		return
	end
	local st = state[p] or {}
	state[p] = st
	local pos = car.PrimaryPart.Position
	local hit
	for i = 0, N - 1 do if inside(gates[i], pos) then hit = i break end end
	if hit == st.inside then return end
	st.inside = hit
	if hit == 0 then
		local now = os.clock()
		local ms = st.t0 and math.floor((now - st.t0) * 1000 + 0.5)
		if ms and st.next == 0 and ms < MIN_LAP then
			-- faster than the supercar can physically go: a teleported car, not a lap
			remotes.Toast:FireClient(p, "Lap not counted. Drive the whole track!", "alarm")
			remotes.Race:FireClient(p, "start")
		elseif ms and st.next == 0 then
			local pb, rec = record(p, ms)
			remotes.Race:FireClient(p, "lap", ms, best[p.UserId].ms)
			if rec then
				for _, o in Players:GetPlayers() do remotes.Toast:FireClient(o, "TRACK RECORD! " .. p.Name .. " lapped Cyber Circuit in " .. fmt(ms), "rank") end
			elseif pb then
				remotes.Toast:FireClient(p, "Personal best: " .. fmt(ms), "ok")
			end
		else
			remotes.Race:FireClient(p, "start")
		end
		st.t0, st.next = now, 1
	elseif hit and st.t0 and hit == st.next then
		st.next = (hit + 1) % N
		remotes.Race:FireClient(p, "cp", hit, N - 1)
	end
end

Players.PlayerRemoving:Connect(function(p) state[p] = nil end)
while true do
	for _, p in Players:GetPlayers() do step(p) end
	task.wait(0.05)
end
