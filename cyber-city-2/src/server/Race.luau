--!strict
-- Cyber Circuit lap timing. The server samples each driver 10 times a second. A lap counts only
-- while the player sits in a city hover car, passes every checkpoint in order and takes at least
-- MIN_LAP seconds; anything else is ignored (and an impossible lap is logged). Best laps are saved
-- with the player's progress and shown on the board at the start line.
local Race = {}

Race.CHECKPOINTS = 10
Race.RADIUS = 26 -- studs from a checkpoint's centre that count as passing it
Race.MIN_LAP = 12 -- seconds; faster than any car can drive the 2,040-stud lap

export type Lap = { nextCp: number, t0: number }

-- Pure step for one sample. cps[1] is the start line. Returns the new state and, when a lap
-- finishes, its time.
function Race.step(st: Lap?, pos: Vector3, now: number, cps: { Vector3 }, radius: number): (Lap?, number?)
	local function near(i: number): boolean
		local c = cps[i]
		return Vector3.new(pos.X - c.X, 0, pos.Z - c.Z).Magnitude <= radius
	end
	if not st then
		if near(1) then return { nextCp = 2, t0 = now }, nil end
		return nil, nil
	end
	if st.nextCp <= #cps then
		if near(st.nextCp) then st.nextCp += 1 end
		return st, nil
	end
	if near(1) then
		return { nextCp = 2, t0 = now }, now - st.t0
	end
	return st, nil
end

function Race.checkpoints(Layout): { Vector3 }
	local cps = {}
	local len = Layout.circuitLength()
	for i = 0, Race.CHECKPOINTS - 1 do
		table.insert(cps, (Layout.circuitAt(i * len / Race.CHECKPOINTS)))
	end
	return cps
end

-- deps: Layout, send, Progress, CheatLog, Scores, creatorId
function Race.start(deps)
	local Players = game:GetService("Players")
	local cps = Race.checkpoints(deps.Layout)
	local laps: { [Player]: Lap } = {}
	local board: { { uid: number, name: string, t: number } } = {}

	local function drawBoard()
		local city = workspace:FindFirstChild("City")
		local part = city and city:FindFirstChild("Circuit") and city.Circuit:FindFirstChild("LapBoard")
		local label = part and part:FindFirstChild("LabelFront") and part.LabelFront:FindFirstChild("Text")
		if not label then return end
		local lines = { "BEST LAPS THIS SERVER", "" }
		for i, e in deps.Scores.laps(board, deps.creatorId) do
			if i > 5 then break end
			table.insert(lines, string.format("%d.  %s   %.2f s", i, e.name, e.t))
		end
		if #board == 0 then table.insert(lines, "no laps yet") end
		label.Text = table.concat(lines, "\n")
	end

	local function finish(p: Player, t: number)
		if t < Race.MIN_LAP then
			deps.CheatLog.add(p, "race", string.format("impossible lap %.2f s", t))
			return
		end
		t = math.floor(t * 100 + 0.5) / 100
		local d = deps.Progress:get(p.UserId)
		local best = d and d.bestLap
		local isBest = d ~= nil and (best == nil or t < best)
		if isBest and d then
			d.bestLap = t
			deps.Progress:mark(p.UserId)
		end
		local found = false
		for _, e in board do
			if e.uid == p.UserId then
				found = true
				if t < e.t then e.t = t end
			end
		end
		if not found then table.insert(board, { uid = p.UserId, name = p.DisplayName, t = t }) end
		table.sort(board, function(a, b) return a.t < b.t end)
		drawBoard()
		deps.send(p, "toast", string.format("Lap %.2f s%s", t, isBest and "   NEW PERSONAL BEST" or string.format("   (best %.2f s)", best or t)))
	end

	Players.PlayerRemoving:Connect(function(p) laps[p] = nil end)
	task.spawn(function()
		while true do
			task.wait(0.1)
			local now = time()
			for _, p in Players:GetPlayers() do
				local char = p.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local seat = hum and hum.SeatPart
				local inCar = seat ~= nil and seat:IsA("VehicleSeat") and seat.Parent ~= nil and seat.Parent:GetAttribute("CC2Car") == true
				local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				if not inCar or not root then
					laps[p] = nil
				else
					local st, lap = Race.step(laps[p], root.Position, now, cps, Race.RADIUS)
					laps[p] = st
					if lap then finish(p, lap) end
				end
			end
		end
	end)
end

return Race
