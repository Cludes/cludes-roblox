-- Scores: the XP column in the player list, the all-time ordered store, and the top-hackers
-- board inside Cyber HQ (this server and all time).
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

-- deps: Layout, Progress, creatorId, allTime (an OrderedDataStore, or nil to skip all-time).
-- Returns { refresh (redraw after any XP change), push (write one player's all-time score),
-- pushAll (every loaded player; call from the autosave loop) }.
function Scores.start(deps)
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
	-- Fixed text sizes (scaled text made each column a different size). 660 x 360 pixels.
	local function text(name: string, x: number, y: number, w: number, h: number, color: Color3, size: number): TextLabel
		local l = Instance.new("TextLabel")
		l.Name = name
		l.Position = UDim2.fromScale(x, y)
		l.Size = UDim2.fromScale(w, h)
		l.BackgroundTransparency = 1
		l.TextColor3 = color
		l.Font = Enum.Font.GothamBold
		l.TextSize = size
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.Parent = gui
		return l
	end
	text("Title", 0.05, 0.04, 0.9, 0.14, Color3.fromRGB(255, 60, 200), 44).Text = "TOP HACKERS"
	local here = text("Here", 0.04, 0.22, 0.44, 0.74, Color3.fromRGB(0, 230, 255), 24)
	local ever = text("AllTime", 0.52, 0.22, 0.44, 0.74, Color3.fromRGB(0, 230, 255), 24)
	here.Text = "THIS SERVER\n\nno hackers yet"
	ever.Text = "ALL TIME\n\nloading..."

	local function column(title: string, list: { Entry }, empty: string): string
		local lines = { title, "" }
		for i, e in list do
			if i > 8 then break end
			table.insert(lines, string.format("%d. %s  %d", i, string.sub(e.name, 1, 12), e.shown))
		end
		if #list == 0 then table.insert(lines, empty) end
		return table.concat(lines, "\n")
	end

	local function refresh()
		local entries = {}
		for _, p in Players:GetPlayers() do
			local d = deps.Progress:get(p.UserId)
			if d then table.insert(entries, { uid = p.UserId, name = p.DisplayName, xp = d.xp }) end
		end
		local list = Scores.order(entries, deps.creatorId)
		for _, e in list do
			local p = Players:GetPlayerByUserId(e.uid)
			local stats = p and p:FindFirstChild("leaderstats")
			local v = stats and stats:FindFirstChild("XP")
			if v then (v :: IntValue).Value = e.shown end
		end
		here.Text = column("THIS SERVER", list, "no hackers yet")
	end

	-- All time: one integer per player, keyed by UserId, in an ordered store (Roblox's Global
	-- leaderboard tab can read the same store). The owner's entry is kept above everyone else's.
	local store = deps.allTime
	local pushed: { [number]: number } = {}
	local ownerStored = 0
	local topOther = 0
	local names: { [number]: string } = {}
	local function nameOf(uid: number): string
		local p = Players:GetPlayerByUserId(uid)
		if p then return p.DisplayName end
		if not names[uid] then
			local ok, n = pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
			names[uid] = ok and n or "hacker"
		end
		return names[uid]
	end
	local function raiseOwner(atLeast: number)
		if deps.creatorId == 0 or atLeast <= ownerStored then return end
		local ok, v = pcall(function()
			return store:UpdateAsync(tostring(deps.creatorId), function(old)
				return math.max(old or 0, atLeast)
			end)
		end)
		if ok and v then ownerStored = v end
	end
	local function push(uid: number): boolean
		local d = deps.Progress:get(uid)
		-- Only real loaded records: a failed load is a blank record and would write 0 over a score.
		if not store or not d or deps.Progress.loaded[uid] ~= true then return false end
		if uid == deps.creatorId then
			if pushed[uid] == d.xp then return false end
			raiseOwner(math.max(d.xp, topOther + 1))
			pushed[uid] = d.xp
			return true
		end
		if pushed[uid] == d.xp then return false end
		local ok = pcall(function() store:SetAsync(tostring(uid), d.xp) end)
		if not ok then return false end
		pushed[uid] = d.xp
		if d.xp > topOther then topOther = d.xp end
		raiseOwner(d.xp + 1)
		return true
	end
	local readTop: () -> ()
	local function pushAll()
		local wrote = false
		for _, p in Players:GetPlayers() do
			if push(p.UserId) then wrote = true end
		end
		if wrote then readTop() end
	end
	function readTop()
		if not store then ever.Text = "ALL TIME\n\nnot available" return end
		local ok, page = pcall(function() return store:GetSortedAsync(false, 10):GetCurrentPage() end)
		if not ok then return end
		local entries = {}
		for _, item in page do
			local uid = tonumber(item.key)
			if uid then
				table.insert(entries, { uid = uid, name = nameOf(uid), xp = item.value })
				if uid == deps.creatorId then
					ownerStored = math.max(ownerStored, item.value)
				elseif item.value > topOther then
					topOther = item.value
				end
			end
		end
		raiseOwner(topOther + 1)
		ever.Text = column("ALL TIME", Scores.order(entries, deps.creatorId), "no scores yet")
	end
	task.spawn(function()
		while true do
			readTop()
			task.wait(120)
		end
	end)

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
	return { refresh = refresh, push = push, pushAll = pushAll, readTop = readTop }
end

return Scores
