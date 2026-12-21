--!strict
-- Life: client-only ambience that makes the city feel lived in. Nothing here is gameplay. Every
-- part exists only on this player's screen and cannot be touched, collided with or raycast, so it
-- cannot block, help or be used to cheat. Ground traffic on both ring roads, flying traffic in
-- the canyons above them, metro trains on the elevated line, patrol drones over the plazas,
-- people on the high streets, rain around the camera and flickering holo signs. Everything moves
-- in one BulkMoveTo per frame.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage:WaitForChild("CC2"):WaitForChild("Layout"))

local camera = workspace.CurrentCamera
local folder = Instance.new("Folder")
folder.Name = "CC2Life"
folder.Parent = workspace
local rng = Random.new()
-- Phones and tablets get half of everything, so weaker devices stay smooth.
local LITE = UserInputService.PreferredInput == Enum.PreferredInput.Touch
local function count(n: number): number
	return LITE and math.max(1, math.floor(n / 2)) or n
end

local NEON = {
	Color3.fromRGB(0, 230, 255), Color3.fromRGB(255, 40, 200), Color3.fromRGB(150, 80, 255),
	Color3.fromRGB(255, 200, 40), Color3.fromRGB(60, 255, 140),
}
local PAINT = {
	Color3.fromRGB(24, 26, 34), Color3.fromRGB(40, 44, 60), Color3.fromRGB(90, 20, 40),
	Color3.fromRGB(20, 50, 70), Color3.fromRGB(180, 180, 190), Color3.fromRGB(60, 30, 80),
}
local function pick<T>(list: { T }): T
	return list[rng:NextInteger(1, #list)]
end

local function part(size: Vector3, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Parent = folder
	return p
end

-- A closed route through points (Vector3). at(s) gives the position and heading s studs along it.
type Route = { pts: { Vector3 }, cum: { number }, total: number }
local function route(pts: { Vector3 }): Route
	local cum, total = { 0 }, 0
	for i = 1, #pts do
		total += (pts[i % #pts + 1] - pts[i]).Magnitude
		cum[i + 1] = total
	end
	return { pts = pts, cum = cum, total = total }
end
local function at(r: Route, s: number): (Vector3, Vector3)
	s = s % r.total
	local i = 1
	while r.cum[i + 1] < s do i += 1 end
	local a, b = r.pts[i], r.pts[i % #r.pts + 1]
	local dir = (b - a).Unit
	return a + dir * (s - r.cum[i]), dir
end
-- A square loop of half-size h around the centre, clockwise or not, at height y.
local function square(h: number, y: number, clockwise: boolean): Route
	local pts = { Vector3.new(-h, y, -h), Vector3.new(h, y, -h), Vector3.new(h, y, h), Vector3.new(-h, y, h) }
	if not clockwise then
		pts = { pts[1], pts[4], pts[3], pts[2] }
	end
	return route(pts)
end

-- Entities: a set of parts with offsets from a moving frame.
type Entity = {
	parts: { BasePart }, offsets: { CFrame }, r: Route, s: number, speed: number,
	pose: ((e: Entity, t: number) -> ())?, bob: number, phase: number, far: boolean,
}
local entities: { Entity } = {}
local function add(e: Entity)
	table.insert(entities, e)
end

-- Ground cars: body, cabin, headlights, tail lights and a neon underglow.
local function car(r: Route, s: number, speed: number)
	local glow = pick(NEON)
	local parts, offsets = {}, {}
	local function put(p: BasePart, cf: CFrame)
		table.insert(parts, p)
		table.insert(offsets, cf)
	end
	put(part(Vector3.new(5, 1.6, 10), pick(PAINT), Enum.Material.Metal), CFrame.new(0, 1.5, 0))
	put(part(Vector3.new(4.4, 1.4, 5), Color3.fromRGB(10, 12, 18), Enum.Material.Glass), CFrame.new(0, 2.9, 0.6))
	put(part(Vector3.new(4.2, 0.4, 0.2), Color3.fromRGB(255, 250, 230), Enum.Material.Neon), CFrame.new(0, 1.7, -5.05))
	put(part(Vector3.new(4.2, 0.4, 0.2), Color3.fromRGB(255, 30, 40), Enum.Material.Neon), CFrame.new(0, 1.7, 5.05))
	local under = part(Vector3.new(4.6, 0.15, 9), glow, Enum.Material.Neon)
	put(under, CFrame.new(0, 0.55, 0))
	if rng:NextNumber() < 0.35 then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = glow, 12, 1.5
		l.Parent = under
	end
	add({ parts = parts, offsets = offsets, r = r, s = s, speed = speed, bob = 0, phase = 0, far = false })
end

-- Flying cars: a slimmer body, engine glows and a light trail.
local function flyer(r: Route, s: number, speed: number)
	local glow = pick(NEON)
	local parts, offsets = {}, {}
	local function put(p: BasePart, cf: CFrame)
		table.insert(parts, p)
		table.insert(offsets, cf)
	end
	local body = part(Vector3.new(5.5, 1.3, 11), pick(PAINT), Enum.Material.Metal)
	put(body, CFrame.new())
	put(part(Vector3.new(4, 1, 4.5), Color3.fromRGB(10, 14, 22), Enum.Material.Glass), CFrame.new(0, 1.1, -0.5))
	put(part(Vector3.new(5, 0.2, 10), glow, Enum.Material.Neon), CFrame.new(0, -0.75, 0))
	for _, x in { -2.2, 2.2 } do
		put(part(Vector3.new(1.4, 1.4, 1.4), glow, Enum.Material.Neon, Enum.PartType.Ball), CFrame.new(x, 0, 5.4))
	end
	put(part(Vector3.new(4.6, 0.3, 0.2), Color3.fromRGB(255, 30, 40), Enum.Material.Neon), CFrame.new(0, 0.3, 5.55))
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = Vector3.new(0, 0.4, 5.5), Vector3.new(0, -0.4, 5.5)
	a0.Parent, a1.Parent = body, body
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a0, a1
	trail.Lifetime = 0.5
	trail.Color = ColorSequence.new(glow)
	trail.LightEmission = 1
	trail.Transparency = NumberSequence.new(0.4, 1)
	trail.Parent = body
	add({ parts = parts, offsets = offsets, r = r, s = s, speed = speed, bob = 1.2, phase = rng:NextNumber() * 6, far = false })
end

-- Drones: a body, four rotor discs, a blinking beacon and a searchlight pointing down.
local function drone(centre: Vector3, radius: number, s: number, speed: number)
	local pts = {}
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		table.insert(pts, centre + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius))
	end
	local parts, offsets = {}, {}
	local function put(p: BasePart, cf: CFrame)
		table.insert(parts, p)
		table.insert(offsets, cf)
	end
	local body = part(Vector3.new(2.4, 0.7, 2.4), Color3.fromRGB(30, 32, 40), Enum.Material.Metal)
	put(body, CFrame.new())
	for _, o in { Vector3.new(1.6, 0.3, 1.6), Vector3.new(-1.6, 0.3, 1.6), Vector3.new(1.6, 0.3, -1.6), Vector3.new(-1.6, 0.3, -1.6) } do
		local rotor = part(Vector3.new(0.1, 1.8, 1.8), Color3.fromRGB(120, 130, 150), Enum.Material.Glass, Enum.PartType.Cylinder)
		rotor.Transparency = 0.6
		put(rotor, CFrame.new(o) * CFrame.Angles(0, 0, math.pi / 2))
	end
	local beacon = part(Vector3.new(0.5, 0.5, 0.5), Color3.fromRGB(255, 30, 40), Enum.Material.Neon, Enum.PartType.Ball)
	put(beacon, CFrame.new(0, 0.6, 0))
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Bottom
	spot.Angle, spot.Range, spot.Brightness = 35, 40, 3
	spot.Color = Color3.fromRGB(200, 230, 255)
	spot.Parent = body
	local e: Entity = { parts = parts, offsets = offsets, r = route(pts), s = s, speed = speed, bob = 1.5, phase = rng:NextNumber() * 6, far = false }
	e.pose = function(_, t)
		beacon.Transparency = (t * 1.5 + e.phase) % 1 < 0.15 and 0 or 0.9
	end
	add(e)
end

-- People: block figures with swinging legs; some carry a neon-rimmed umbrella.
local SKIN = { Color3.fromRGB(255, 220, 190), Color3.fromRGB(200, 150, 110), Color3.fromRGB(140, 95, 60), Color3.fromRGB(90, 60, 40) }
local function person(r: Route, s: number, speed: number)
	local jacket, trim = pick(PAINT), pick(NEON)
	local parts, offsets = {}, {}
	local function put(p: BasePart, cf: CFrame)
		table.insert(parts, p)
		table.insert(offsets, cf)
	end
	put(part(Vector3.new(2, 2, 1), jacket), CFrame.new(0, 3.9, 0))
	put(part(Vector3.new(2.05, 0.2, 1.05), trim, Enum.Material.Neon), CFrame.new(0, 4.75, 0))
	put(part(Vector3.new(1.2, 1.2, 1.2), pick(SKIN)), CFrame.new(0, 5.5, 0))
	local legL = part(Vector3.new(0.9, 2.2, 0.9), Color3.fromRGB(22, 24, 30))
	local legR = part(Vector3.new(0.9, 2.2, 0.9), Color3.fromRGB(22, 24, 30))
	put(legL, CFrame.new(-0.5, 1.9, 0))
	put(legR, CFrame.new(0.5, 1.9, 0))
	local hasUmbrella = rng:NextNumber() < 0.4
	if hasUmbrella then
		put(part(Vector3.new(0.15, 2.4, 0.15), Color3.fromRGB(30, 30, 30)), CFrame.new(0.9, 5.9, -0.3))
		local canopy = part(Vector3.new(0.3, 5, 5), Color3.fromRGB(20, 20, 28), Enum.Material.Glass, Enum.PartType.Cylinder)
		canopy.Transparency = 0.2
		put(canopy, CFrame.new(0.9, 7.1, -0.3) * CFrame.Angles(0, 0, math.pi / 2))
		local rim = part(Vector3.new(0.12, 5.2, 5.2), trim, Enum.Material.Neon, Enum.PartType.Cylinder)
		put(rim, CFrame.new(0.9, 6.95, -0.3) * CFrame.Angles(0, 0, math.pi / 2))
	end
	local e: Entity = { parts = parts, offsets = offsets, r = r, s = s, speed = speed, bob = 0, phase = rng:NextNumber() * 6, far = false }
	local legIdx = 4
	e.pose = function(_, t)
		local swing = math.sin(t * speed * 1.3 + e.phase) * 0.6
		e.offsets[legIdx] = CFrame.new(-0.5, 3, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1.1, 0)
		e.offsets[legIdx + 1] = CFrame.new(0.5, 3, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -1.1, 0)
	end
	add(e)
end

-- Populate. Ground traffic keeps left: the inner lane runs one way, the outer lane the other.
local ROAD_Y = Layout.ROAD_TOP
for _, ring in { { h = 200, n = count(7) }, { h = 600, n = count(18) } } do
	for _, lane in { { off = -4, cw = true }, { off = 4, cw = false } } do
		local r = square(ring.h + lane.off, ROAD_Y, lane.cw)
		for i = 1, ring.n do
			car(r, r.total * (i + rng:NextNumber() * 0.5) / ring.n, rng:NextNumber(38, 55))
		end
	end
end
for _, lane in { { h = 200, y = 46, cw = true, n = 6 }, { h = 200, y = 58, cw = false, n = 6 }, { h = 600, y = 52, cw = false, n = 12 }, { h = 600, y = 70, cw = true, n = 12 } } do
	local r = square(lane.h, lane.y, lane.cw)
	local n = count(lane.n)
	for i = 1, n do
		flyer(r, r.total * (i + rng:NextNumber() * 0.5) / n, rng:NextNumber(70, 110))
	end
end
-- The metro: two five-car trains on the elevated line (build stage Rail), half a loop apart.
local rail = route(Layout.railPoints())
local function trainCar(s: number, front: boolean, back: boolean)
	local parts, offsets = {}, {}
	local function put(p: BasePart, cf: CFrame)
		table.insert(parts, p)
		table.insert(offsets, cf)
	end
	put(part(Vector3.new(7, 5.5, 21), Color3.fromRGB(205, 210, 222), Enum.Material.Metal), CFrame.new(0, 3.6, 0))
	put(part(Vector3.new(7.2, 1.6, 18), Color3.fromRGB(10, 14, 22), Enum.Material.Glass), CFrame.new(0, 4.4, 0))
	put(part(Vector3.new(7.2, 0.3, 20), Color3.fromRGB(0, 230, 255), Enum.Material.Neon), CFrame.new(0, 2.2, 0))
	if front then put(part(Vector3.new(5, 0.8, 0.2), Color3.fromRGB(255, 250, 230), Enum.Material.Neon), CFrame.new(0, 2.8, -10.6)) end
	if back then put(part(Vector3.new(5, 0.8, 0.2), Color3.fromRGB(255, 30, 40), Enum.Material.Neon), CFrame.new(0, 2.8, 10.6)) end
	add({ parts = parts, offsets = offsets, r = rail, s = s, speed = 60, bob = 0, phase = 0, far = false })
end
for t = 0, 1 do
	for k = 0, 4 do
		trainCar(rail.total * t / 2 - k * 22.5, k == 0, k == 4)
	end
end
for _, d in Layout.Districts do
	local p = Layout.slot(d, 7)
	drone(p + Vector3.new(0, 34, 0), 30, 0, 14)
	drone(p + Vector3.new(0, 26, 0), 18, 40, -10)
	-- People walk the high street: east along the north sidewalk, west along the south one.
	local lat = Layout.LOCAL_ROAD / 2 + Layout.SIDEWALK / 2
	local x0, x1 = d.cx - 165, d.cx + 165
	local y = Layout.WALK_TOP
	local walk = route({ Vector3.new(x0, y, d.cz - lat), Vector3.new(x1, y, d.cz - lat), Vector3.new(x1, y, d.cz + lat), Vector3.new(x0, y, d.cz + lat) })
	local n = count(6)
	for i = 1, n do
		person(walk, walk.total * (i + rng:NextNumber() * 0.6) / n, rng:NextNumber(5, 8))
	end
end
do -- the spawn plaza, kept to its front half (Cyber HQ stands at the back)
	local sp = Layout.Spawn.plaza
	local y = Layout.WALK_TOP
	local walk = route({ Vector3.new(sp.x0 + 15, y, sp.z0 + 26), Vector3.new(sp.x1 - 15, y, sp.z0 + 26), Vector3.new(sp.x1 - 15, y, sp.z0 + 100), Vector3.new(sp.x0 + 15, y, sp.z0 + 100) })
	for i = 1, 6 do
		person(walk, walk.total * i / 6, rng:NextNumber(4, 7))
	end
end

-- Rain: thin falling streaks recycled around the camera (a particle texture would need an
-- uploaded image; plain parts look right and cost one BulkMoveTo entry each). Under a roof the
-- streaks are hidden so it does not rain indoors.
local DROPS, FALL = count(260), 130
local drops: { { p: BasePart, pos: Vector3 } } = {}
for i = 1, DROPS do
	local d = part(Vector3.new(0.07, 3.2, 0.07), Color3.fromRGB(170, 200, 255), Enum.Material.Glass)
	d.Transparency = 0.45
	table.insert(drops, { p = d, pos = Vector3.new(0, -500 - i, 0) })
end
local raining = true
local roofParams = RaycastParams.new()
roofParams.FilterType = Enum.RaycastFilterType.Exclude

-- Sound: rain and distant traffic as 2D loops (Audio API: AudioPlayer -> Wire -> output). Both
-- are Roblox-licensed Pro Sound Effects loops. Under a roof the rain drops to a murmur.
local output = Instance.new("AudioDeviceOutput")
output.Parent = folder
local function loop(asset: string, volume: number): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Asset = asset
	player.Looping = true
	player.Volume = volume
	player.AutoPlay = true -- set before parenting, so it starts as soon as the asset loads
	player.Parent = folder
	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = output
	wire.Parent = player
	return player
end
local rainSound = loop("rbxassetid://9112854469", 0.35) -- Rain On Water 1 (SFX)
loop("rbxassetid://9112784654", 0.12) -- Freeway Traffic 1 (SFX)

-- Positional sound: a quiet ambient bed at every plaza and a neon hum by each plaza hologram.
-- One AudioPlayer feeds many AudioEmitters; the place's camera listener hears them in 3D.
local function emitterAt(pos: Vector3, source: AudioPlayer, curve: { [number]: number })
	local holder = part(Vector3.new(1, 1, 1), Color3.new(), nil)
	holder.Transparency = 1
	holder.CFrame = CFrame.new(pos)
	local emitter = Instance.new("AudioEmitter")
	emitter.Parent = holder
	emitter:SetDistanceAttenuation(curve)
	local wire = Instance.new("Wire")
	wire.SourceInstance = source
	wire.TargetInstance = emitter
	wire.Parent = emitter
end
local function source(asset: string, volume: number): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Asset = asset
	player.Looping = true
	player.Volume = volume
	player.AutoPlay = true
	player.Parent = folder
	return player
end
local bed = source("rbxassetid://139860228956398", 0.5) -- Intense Focus Coding Ambient (instrumental)
local hum = source("rbxassetid://9112823813", 0.35) -- Light Bulb Buzz 2 (SFX)
local spots = { Layout.Spawn.pos }
for _, d in Layout.Districts do
	local p = Layout.slot(d, 7)
	table.insert(spots, p)
end
for _, pos in spots do
	emitterAt(pos + Vector3.new(0, 8, 0), bed, { [0] = 1, [40] = 0.6, [110] = 0 })
end
for _, d in Layout.Districts do
	local p, f = Layout.slot(d, 7)
	local holo = CFrame.lookAt(p, p + f) * CFrame.new(26, 28, 4)
	emitterAt(holo.Position, hum, { [0] = 1, [10] = 0.5, [25] = 0 })
end

-- Lightning: now and then a double flash through the colour grade, thunder a moment later.
local Lighting = game:GetService("Lighting")
local thunder = Instance.new("AudioPlayer")
thunder.Asset = "rbxassetid://9120016037" -- Thunder Cracks Big Rumbling Blasts Booming 1 (SFX)
thunder.Parent = folder
local thunderWire = Instance.new("Wire")
thunderWire.SourceInstance = thunder
thunderWire.TargetInstance = output
thunderWire.Parent = thunder
task.spawn(function()
	while true do
		task.wait(rng:NextNumber(45, 110))
		local grade = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
		if grade then
			local base = grade.Brightness
			for _ = 1, 2 do
				grade.Brightness = base + 0.35
				task.wait(0.07)
				grade.Brightness = base
				task.wait(0.12)
			end
		end
		task.wait(rng:NextNumber(0.6, 2))
		thunder.Volume = raining and 0.6 or 0.25
		thunder.TimePosition = 0
		thunder:Play()
	end
end)

-- Holo signs: gradients drift and now and then a board flickers.
local holos: { { gui: SurfaceGui, grad: UIGradient?, phase: number } } = {}
local rings: { BasePart } = {}
local function scan()
	local city = workspace:FindFirstChild("City")
	if not city then return end
	for _, d in city:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Holo") then
			local g = d:FindFirstChildOfClass("SurfaceGui")
			if g then
				local label = g:FindFirstChild("Text")
				local grad = label and label:FindFirstChildOfClass("UIGradient")
				table.insert(holos, { gui = g, grad = grad, phase = rng:NextNumber() * 6 })
			end
		elseif d:IsA("BasePart") and d.Name == "HoloRing" then
			table.insert(rings, d)
		end
	end
end
task.defer(scan)
local flicker: { [SurfaceGui]: number } = {}
local nextFlicker = 0

local moveParts: { BasePart } = {}
local moveCfs: { CFrame } = {}
local frame = 0
RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	frame += 1
	local cam = camera.CFrame.Position
	table.clear(moveParts)
	table.clear(moveCfs)
	for i, e in entities do
		e.s += e.speed * dt
		-- Far away things update every fourth frame (they move by the same total amount).
		local pos, dir = at(e.r, e.s)
		local far = (pos - cam).Magnitude > 450
		if not far or (frame + i) % 4 == 0 then
			if e.pose then e.pose(e, t) end
			local cf = CFrame.lookAt(pos, pos + dir)
			if e.bob > 0 then cf += Vector3.new(0, math.sin(t * 1.3 + e.phase) * e.bob, 0) end
			for k, p in e.parts do
				table.insert(moveParts, p)
				table.insert(moveCfs, cf * e.offsets[k])
			end
		end
	end
	for _, d in drops do
		local pos = d.pos - Vector3.new(0, FALL * dt, 0)
		if pos.Y < math.max(0, cam.Y - 25) or math.abs(pos.X - cam.X) > 45 or math.abs(pos.Z - cam.Z) > 45 then
			if raining then
				pos = cam + Vector3.new(rng:NextNumber(-40, 40), rng:NextNumber(5, 50), rng:NextNumber(-40, 40))
			else
				pos = Vector3.new(cam.X, -500, cam.Z)
			end
		end
		d.pos = pos
		table.insert(moveParts, d.p)
		table.insert(moveCfs, CFrame.new(pos) * CFrame.Angles(0.06, 0, 0.04))
	end
	if #moveParts > 0 then
		workspace:BulkMoveTo(moveParts, moveCfs, Enum.BulkMoveMode.FireCFrameChanged)
	end

	if frame % 10 == 0 then
		local char = Players.LocalPlayer.Character
		roofParams.FilterDescendantsInstances = char and { folder, char } or { folder }
		raining = workspace:Raycast(cam, Vector3.new(0, 80, 0), roofParams) == nil
	end
	rainSound.Volume += ((raining and 0.35 or 0.1) - rainSound.Volume) * math.min(1, dt * 2)

	for _, h in holos do
		if h.grad then h.grad.Offset = Vector2.new(math.sin(t * 0.4 + h.phase) * 0.35, 0) end
	end
	if t > nextFlicker and #holos > 0 then
		nextFlicker = t + rng:NextNumber(0.4, 1.6)
		local h = holos[rng:NextInteger(1, #holos)]
		flicker[h.gui] = t + rng:NextNumber(0.08, 0.3)
	end
	for g, untilT in flicker do
		if t > untilT then
			g.Enabled = true
			flicker[g] = nil
		else
			g.Enabled = (t * 30) % 2 < 1
		end
	end
	for _, ring in rings do
		ring.CFrame *= CFrame.Angles(dt * 0.8, 0, 0)
	end
end)
