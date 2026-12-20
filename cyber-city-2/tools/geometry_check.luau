-- Geometry checks for Cyber City 2. Run in Studio with execute_luau (Edit). Returns a report.
-- 1. Roads: nothing solid stands on any road or junction (driving clearance up to 14 studs).
-- 2. Doors: the doorway and 6 studs either side of it, inside and out, are clear for walking.
-- 3. Overlaps: no solid part of one model intersects a solid part of another model
--    (buildings, towers, gates, boards, lamps, signs, trees, benches, shelters).
-- 4. Walkways: sidewalk bands have no solid obstacle wider than a lamp pole.
local city = workspace:FindFirstChild("City")
assert(city, "no City")
local report = {}
local problems = 0
local perCat = {}
local function bad(msg)
	problems += 1
	local cat = string.match(msg, "^(%u+)") or "OTHER"
	perCat[cat] = (perCat[cat] or 0) + 1
	if perCat[cat] <= 15 then table.insert(report, msg) end
end

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { city }
params.RespectCanCollide = true

local function solidsIn(cf: CFrame, size: Vector3, ignore: { [Instance]: boolean }?)
	local out = {}
	for _, p in workspace:GetPartBoundsInBox(cf, size, params) do
		if not (ignore and ignore[p]) then table.insert(out, p) end
	end
	return out
end

local function isFloorLike(p: BasePart): boolean
	-- Flat things you walk or drive on: their top is at most 1 stud above ground level.
	local top = p.Position.Y + p.Size.Y / 2
	return p.Size.Y <= 1.05 and top <= 1.2
end

-- 1. Roads.
local streets = city:FindFirstChild("Streets")
local roads = streets and streets:FindFirstChild("Roads")
local nRoads = 0
for _, r in roads:GetDescendants() do
	if r:IsA("BasePart") then
		nRoads += 1
		local top = r.Position.Y + r.Size.Y / 2
		local size = Vector3.new(r.Size.X - 0.4, 14, r.Size.Z - 0.4)
		for _, p in solidsIn(CFrame.new(r.Position.X, top + 7.05, r.Position.Z), size) do
			-- The boulevard median and its trees are an island on purpose.
			if not isFloorLike(p) and not (streets:FindFirstChild("Median") and streets.Median:IsAncestorOf(p)) then
				bad(string.format("ROAD %s blocked by %s at (%.0f, %.0f)", r.Parent.Name, p:GetFullName(), p.Position.X, p.Position.Z))
			end
		end
	end
end

-- 2. Doors: every Entrance marker (3 studs in front of a door).
local nDoors = 0
for _, e in city:GetDescendants() do
	if e:IsA("BasePart") and e.Name == "Entrance" then
		nDoors += 1
		local shell = e.Parent
		local cf = e.CFrame -- looks away from the building (outwards)
		-- Outside: 9 wide, from the facade out 8 studs. Inside: 9 wide, 8 deep. Height 1.3..10.
		for _, box in { { cf * CFrame.new(0, 2.7, -1), Vector3.new(9, 7.6, 8) }, { cf * CFrame.new(0, 2.7, 7.5), Vector3.new(9, 7.6, 8) } } do
			for _, p in solidsIn(box[1], box[2]) do
				if not isFloorLike(p) then
					bad(string.format("DOOR %s blocked by %s", shell.Parent:GetFullName(), p:GetFullName()))
				end
			end
		end
	end
end

-- 3. Overlaps between different top-level models (stage > group > model).
-- The unit we compare between: City > Stage > Group > Unit (Towers: City > Towers > Unit).
local function ownerOf(p: Instance): Instance
	local chain = {}
	local cur = p
	while cur and cur ~= city do
		table.insert(chain, 1, cur)
		cur = cur.Parent
	end
	local depth = (chain[1] and chain[1].Name == "Towers") and 2 or 3
	return chain[math.min(depth, #chain)]
end
local checked, nPairs = 0, 0
local seen = {}
for _, p in city:GetDescendants() do
	if p:IsA("BasePart") and p.CanCollide and not isFloorLike(p) then
		checked += 1
		local me = ownerOf(p)
		for _, q in solidsIn(p.CFrame, p.Size - Vector3.new(0.1, 0.1, 0.1)) do
			if q ~= p and not isFloorLike(q) then
				local other = ownerOf(q)
				if other ~= me and not me:IsAncestorOf(q) and not other:IsAncestorOf(p) then
					local key = me:GetFullName() < other:GetFullName() and (me:GetFullName() .. "|" .. other:GetFullName()) or (other:GetFullName() .. "|" .. me:GetFullName())
					if not seen[key] then
						seen[key] = true
						nPairs += 1
						bad(string.format("OVERLAP %s (%s) x %s (%s)", me:GetFullName(), p.Name, other:GetFullName(), q.Name))
					end
				end
			end
		end
		if checked % 400 == 0 then task.wait() end
	end
end

-- 4. Walkways: obstacles on sidewalk bands thicker than 1.6 studs.
local ground = city:FindFirstChild("Ground")
local nWalk = 0
for _, w in ground:GetDescendants() do
	if w:IsA("BasePart") and w.Name == "Walk" then
		nWalk += 1
		local top = w.Position.Y + w.Size.Y / 2
		for _, p in solidsIn(CFrame.new(w.Position.X, top + 4, w.Position.Z), Vector3.new(w.Size.X - 0.2, 7.8, w.Size.Z - 0.2)) do
			if not isFloorLike(p) and math.min(p.Size.X, p.Size.Z) > 1.6 and not (p.Name == "Pole" or p.Name == "Trunk") then
				bad(string.format("WALK blocked by %s at (%.0f, %.0f)", p:GetFullName(), p.Position.X, p.Position.Z))
			end
		end
	end
end

-- 5. Sight lines: door signs from 10 studs in front at eye height, front number signs from the
--    middle of the street, rooftop numbers from at least one of eight street spots 90 studs away.
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { city }
local function sees(eye: Vector3, target: BasePart): boolean
	local dir = target.Position - eye
	local hit = workspace:Raycast(eye, dir * 1.01, rp)
	return hit ~= nil and hit.Instance == target
end
local nSigns = 0
for _, p in city:GetDescendants() do
	if p:IsA("BasePart") and p.Parent then
		local look = p.CFrame.LookVector
		if p.Name == "Panel" and p.Parent.Name == "DoorSign" then
			nSigns += 1
			local eye = Vector3.new(p.Position.X, 5.8, p.Position.Z) + look * 10
			if not sees(eye, p) then bad("SIGHT door sign " .. p.Parent.Parent:GetFullName()) end
		elseif p.Name == "FrontSign" then
			nSigns += 1
			local eye = Vector3.new(p.Position.X, 5.8, p.Position.Z) + look * 30
			if not sees(eye, p) then bad("SIGHT front sign " .. p.Parent:GetFullName()) end
		elseif p.Name == "RoofSign" then
			nSigns += 1
			local ok = false
			for _, side in { 1, -1 } do
				for _, off in { 60, 90, 120, 150 } do
					-- Along the street the building faces, on the far kerb.
					local right = p.CFrame.RightVector
					local eye = Vector3.new(p.Position.X, 5.8, p.Position.Z) + look * 52 + right * side * off
					if sees(eye, p) then ok = true break end
				end
				if ok then break end
			end
			if not ok then bad("SIGHT roof sign " .. p.Parent:GetFullName()) end
		elseif string.sub(p.Name, 1, 5) == "Clue_" or p.Name == "Notice" then
			-- In-world clues: readable from 6 studs in front, a little above (a standing player).
			nSigns += 1
			local eye = p.Position + look * 6 + Vector3.new(0, 1.5, 0)
			if not sees(eye, p) then bad("SIGHT clue " .. p:GetFullName()) end
		end
	end
end
table.insert(report, 1, "signs checked " .. nSigns)

local cats = {}
for k, v in perCat do table.insert(cats, k .. "=" .. v) end
table.sort(cats)
table.insert(report, 1, string.format("roads %d, doors %d, solids %d, walk bands %d, problems %d (%s)", nRoads, nDoors, checked, nWalk, problems, table.concat(cats, ", ")))
return table.concat(report, "\n")
