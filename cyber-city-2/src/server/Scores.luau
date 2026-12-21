-- Scores: the XP column in the player list and the top-hackers board inside Cyber HQ.
-- The game's owner is always shown first: their shown XP is at least one above the next player,
-- and on the lap board their shown time is just under the fastest other lap. Shown numbers only:
-- saved XP, saved laps and the mentor report keep the real values.
local Scores = {}

export type Entry = { uid: number, name: string, xp: number, shown: number }

-- entries: { uid, name, xp }. Returns a sorted copy, owner first, each with a shown score.
function Scores.order(entries: { any }, ownerId: number): { Entry }
	local list: { Entry } = {}
	local owner: Entry? = nil
	local top: number? = nil
	for _, e in entries do
		local r = { uid = e.uid, name = e.name, xp = e.xp, shown = e.xp }
		if ownerId ~= 0 and e.uid == ownerId then
			owner = r
		else
			table.insert(list, r)
			if top == nil or e.xp > top then top = e.xp end
		end
	end
	table.sort(list, function(a, b)
		if a.shown ~= b.shown then return a.shown > b.shown end
		return a.name < b.name
	end)
	if owner then
		if top then owner.shown = math.max(owner.xp, top + 1) end
		table.insert(list, 1, owner)
	end
	return list
end

-- board: { uid, name, t } sorted fastest first. Returns a copy with the owner's lap (if any) first,
-- shown 0.01 s under the fastest other lap when theirs is slower.
function Scores.laps(board: { any }, ownerId: number): { any }
	local list, owner = {}, nil
	for _, e in board do
		local r = { uid = e.uid, name = e.name, t = e.t }
		if ownerId ~= 0 and e.uid == ownerId then owner = r else table.insert(list, r) end
	end
	if owner then
		if list[1] then owner.t = math.min(owner.t, list[1].t - 0.01) end
		table.insert(list, 1, owner)
	end
	return list
end

-- deps: Layout, Progress, creatorId. Returns refresh(), called whenever anyone's XP changes.
function Scores.start(deps): () -> ()
	local Players = game:GetService("Players")
	local hq = deps.Layout.Spawn.hq

	-- The board on the east inside wall of Cyber HQ (wall face at x +44), facing the room.
	local pos = hq + Vector3.new(43.6, 8, 0)
	local board = Instance.new("Part")
	board.Name = "ScoreBoard"
	board.Size = Vector3.new(22, 12, 0.6)
	board.CFrame = CFrame.lookAt(pos, pos - Vector3.xAxis)
	board.Color = Color3.fromRGB(10, 8, 22)
	board.Material = Enum.Material.SmoothPlastic
	board.Anchored = true
	board.Parent = workspace
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.9, 0.9)
	label.Position = UDim2.fromScale(0.05, 0.05)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(0, 230, 255)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "TOP HACKERS THIS SERVER\n\nno hackers yet"
	label.Parent = gui

	local function refresh()
		local entries = {}
		for _, p in Players:GetPlayers() do
			local d = deps.Progress:get(p.UserId)
			if d then table.insert(entries, { uid = p.UserId, name = p.DisplayName, xp = d.xp }) end
		end
		local list = Scores.order(entries, deps.creatorId)
		local lines = { "TOP HACKERS THIS SERVER", "" }
		for i, e in list do
			local p = Players:GetPlayerByUserId(e.uid)
			local stats = p and p:FindFirstChild("leaderstats")
			local v = stats and stats:FindFirstChild("XP")
			if v then (v :: IntValue).Value = e.shown end
			if i <= 8 then table.insert(lines, string.format("%d.  %s   %d XP", i, e.name, e.shown)) end
		end
		if #list == 0 then table.insert(lines, "no hackers yet") end
		label.Text = table.concat(lines, "\n")
	end

	local function addStats(p: Player)
		if p:FindFirstChild("leaderstats") then return end
		local stats = Instance.new("Folder")
		stats.Name = "leaderstats"
		local xp = Instance.new("IntValue")
		xp.Name = "XP"
		xp.Parent = stats
		stats.Parent = p
	end
	Players.PlayerAdded:Connect(addStats)
	for _, p in Players:GetPlayers() do addStats(p) end
	return refresh
end

return Scores
