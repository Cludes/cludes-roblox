--!strict
-- Cyber City 2 layout: the one source of truth for the city builder, the map boards,
-- the map screen, the metro and the waypoint. No secrets live here.
-- Axes: north is -Z, east is +X. Ground top is y = 0. All sizes in studs.

local Layout = {}

Layout.PITCH = 400 -- district centre to district centre
Layout.ARTERIAL_ROAD = 28 -- arterial road width (centre lines at +-200, +-600)
Layout.LOCAL_ROAD = 16 -- district high street and cross street
Layout.BOULEVARD_ROAD = 40 -- Root Boulevard (x = 0)
Layout.SIDEWALK = 5 -- sidewalk band on every block edge
Layout.HALF = 186 -- district half extent, road edge to road edge (200 - 28/2)
Layout.CITY_EDGE = 614 -- outer edge of the ring roads
Layout.ROAD_TOP = 0.2
Layout.LOT_TOP = 0.7
Layout.WALK_TOP = 0.8

Layout.Weeks = {
	"First Flags", "Talking to Servers", "What the Browser Hides", "Break the Login",
	"Codebreakers", "Digital Detective", "Take It Apart", "Deeper into the Web",
	"Hidden in Plain Sight", "Open the Vault", "Cipher Workshop", "Final Boss",
}

export type District = {
	key: string, name: string, theme: string, color: Color3, cx: number, cz: number,
	ew: string, ns: string, nsRoad: number, first: number, boss: string, order: number,
}

-- order = the order a player meets them (the clockwise ring from Downtown).
Layout.Districts = {
	{ key = "downtown", name = "Downtown", theme = "Logins and passwords", color = Color3.fromRGB(0, 190, 255),
		cx = 0, cz = 400, ew = "Login Lane", ns = "Root Boulevard", nsRoad = 40, first = 1, boss = "Uplink Tower", order = 1 },
	{ key = "oldtown", name = "Old Town", theme = "Classic ciphers and encodings", color = Color3.fromRGB(255, 165, 50),
		cx = -400, cz = 400, ew = "Scroll Street", ns = "Caesar Way", nsRoad = 16, first = 6, boss = "Clock Tower", order = 2 },
	{ key = "web", name = "Web Quarter", theme = "What the browser hides", color = Color3.fromRGB(255, 60, 190),
		cx = -400, cz = 0, ew = "Cookie Street", ns = "Markup Way", nsRoad = 16, first = 11, boss = "Web Spire", order = 3 },
	{ key = "harbour", name = "Harbour", theme = "Networking", color = Color3.fromRGB(30, 220, 170),
		cx = -400, cz = -400, ew = "Dock Street", ns = "Anchor Way", nsRoad = 16, first = 16, boss = "Lighthouse", order = 4 },
	{ key = "forensics", name = "Forensics Lab", theme = "Digital detective work", color = Color3.fromRGB(150, 240, 60),
		cx = 0, cz = -400, ew = "Evidence Street", ns = "Root Boulevard", nsRoad = 40, first = 21, boss = "Lens Tower", order = 5 },
	{ key = "factory", name = "Factory", theme = "Reverse engineering", color = Color3.fromRGB(255, 85, 30),
		cx = 400, cz = -400, ew = "Gear Street", ns = "Bolt Way", nsRoad = 16, first = 26, boss = "Smokestack", order = 6 },
	{ key = "crypto", name = "Crypto Heights", theme = "Hashes, keys and cryptography", color = Color3.fromRGB(150, 90, 255),
		cx = 400, cz = 0, ew = "Hash Street", ns = "Keyring Way", nsRoad = 16, first = 31, boss = "Cipher Spire", order = 7 },
	{ key = "vault", name = "Vault District", theme = "Multi-stage chains", color = Color3.fromRGB(255, 210, 40),
		cx = 400, cz = 400, ew = "Chain Street", ns = "Lock Way", nsRoad = 16, first = 36, boss = "Strongroom", order = 8 },
}
Layout.Core = { key = "core", name = "The Core", theme = "Final boss", color = Color3.fromRGB(255, 40, 60),
	cx = 0, cz = 0, ew = "Core Street", ns = "Root Boulevard", nsRoad = 40, boss = "Apex Tower", ringInner = 60, ringOuter = 80 }

Layout.ByKey = {} :: { [string]: any }
for _, d in Layout.Districts do Layout.ByKey[d.key] = d end
Layout.ByKey.core = Layout.Core

-- Level titles and the course week each one teaches. Slot = lot on the district high street.
Layout.Levels = {
	-- Downtown
	{ title = "Welcome Desk", week = 1 }, { title = "Sticky Note Office", week = 1 },
	{ title = "Default Login Depot", week = 4 }, { title = "Lockout Gym", week = 4 }, { title = "Reset Desk", week = 4 },
	-- Old Town
	{ title = "Caesar's Bakery", week = 5 }, { title = "Number Bookshop", week = 5 },
	{ title = "Base64 Post Office", week = 5 }, { title = "Nesting Doll Toyshop", week = 5 }, { title = "Telegraph Office", week = 5 },
	-- Web Quarter
	{ title = "View Source Cafe", week = 3 }, { title = "Robots Records", week = 3 },
	{ title = "Cookie Jar", week = 3 }, { title = "Client-Side Club", week = 8 }, { title = "SQL Saloon", week = 4 },
	-- Harbour
	{ title = "Port Authority", week = 2 }, { title = "Scan Shack", week = 2 },
	{ title = "Packet Pier", week = 6 }, { title = "Wi-Fi Ferry", week = 6 }, { title = "DNS Dockyard", week = 2 },
	-- Forensics Lab
	{ title = "Log Office", week = 6 }, { title = "File Type Lab", week = 9 },
	{ title = "Metadata Gallery", week = 6 }, { title = "Stego Studio", week = 9 }, { title = "Disk Lab", week = 9 },
	-- Factory
	{ title = "Strings Mill", week = 7 }, { title = "Code Reading Room", week = 7 },
	{ title = "Patch Works", week = 7 }, { title = "Transformation Plant", week = 10 }, { title = "Keygen Foundry", week = 12 },
	-- Crypto Heights
	{ title = "Hash House", week = 5 }, { title = "Substitution Salon", week = 11 },
	{ title = "Vigenere Villa", week = 11 }, { title = "XOR Exchange", week = 11 }, { title = "RSA Rooftop", week = 11 },
	-- Vault District
	{ title = "Four Base Vault", week = 10 }, { title = "Shuffle Safe", week = 10 },
	{ title = "Chant Hall", week = 10 }, { title = "Binary Search Bank", week = 10 }, { title = "Mansion Heist", week = 12 },
}
Layout.BossWeek = { downtown = 4, oldtown = 5, web = 8, harbour = 2, forensics = 9, factory = 7, crypto = 11, vault = 12 }

-- Slot geometry. Slots 1-4: north side of the high street, west to east, doors face south.
-- Slots 5-8: south side, east to west, doors face north. 1-5 levels, 6 boss tower, 7 plaza, 8 decor.
Layout.FOOTPRINT = 52
Layout.FRONT_SETBACK = 6 -- garden between sidewalk and facade

local function lotWidth(d): number
	return (Layout.HALF - d.nsRoad / 2 - Layout.SIDEWALK) / 2
end
Layout.lotWidth = lotWidth

-- Returns the slot's ground centre (Vector3 at LOT_TOP) and the unit vector the front door faces.
function Layout.slot(d, slot: number): (Vector3, Vector3)
	local w = lotWidth(d)
	local inner = d.nsRoad / 2 + Layout.SIDEWALK + w / 2
	local outer = inner + w
	local xs = { -outer, -inner, inner, outer, outer, inner, -inner, -outer }
	local north = slot <= 4
	local depthC = Layout.LOCAL_ROAD / 2 + Layout.SIDEWALK + Layout.FRONT_SETBACK + Layout.FOOTPRINT / 2
	local z = d.cz + (north and -depthC or depthC)
	local face = north and Vector3.new(0, 0, 1) or Vector3.new(0, 0, -1)
	return Vector3.new(d.cx + xs[slot], Layout.LOT_TOP, z), face
end

-- Back-of-block skyline fillers: same x as the slots, deeper in the block.
function Layout.filler(d, slot: number): Vector3
	local p = Layout.slot(d, slot)
	local north = slot <= 4
	return Vector3.new(p.X, Layout.LOT_TOP, d.cz + (north and -130 or 130))
end

-- Level id helpers. Levels 1..40, bosses "B1".."B8" (by district order), final "F".
function Layout.levelDistrict(n: number)
	for _, d in Layout.Districts do
		if n >= d.first and n < d.first + 5 then return d, n - d.first + 1 end
	end
	return nil, 0
end

function Layout.levelPos(n: number): (Vector3, Vector3)
	local d, slot = Layout.levelDistrict(n)
	assert(d, "no level " .. tostring(n))
	return Layout.slot(d, slot)
end

-- Streets. axis "z" = runs east-west at fixed z; axis "x" = runs north-south at fixed x.
-- Each entry: name, axis, at, from, to, width, kind.
local streets = {}
local function add(name, axis, at, from, to, width, kind)
	table.insert(streets, { name = name, axis = axis, at = at, from = from, to = to, width = width, kind = kind })
end
local E = Layout.CITY_EDGE
add("North Ring Road", "z", -600, -E, E, 28, "arterial")
add("Firewall Street", "z", -200, -E, E, 28, "arterial")
add("Packet Street", "z", 200, -E, E, 28, "arterial")
add("South Ring Road", "z", 600, -E, E, 28, "arterial")
add("Seawall Road", "x", -600, -E, E, 28, "arterial")
add("Kernel Avenue", "x", -200, -E, E, 28, "arterial")
add("Proxy Avenue", "x", 200, -E, E, 28, "arterial")
add("East Ring Road", "x", 600, -E, E, 28, "arterial")
-- Root Boulevard runs from the spawn plaza to the North Ring Road, split by Apex Square.
add("Root Boulevard", "x", 0, 80, E, 40, "boulevard")
add("Root Boulevard", "x", 0, -E, -80, 40, "boulevard")
for _, d in Layout.Districts do
	-- Local streets run to the arterial centre lines so they join the arterial road.
	add(d.ew, "z", d.cz, d.cx - 200, d.cx + 200, 16, "local")
	if d.nsRoad == 16 then
		add(d.ns, "x", d.cx, d.cz - 200, d.cz + 200, 16, "local")
	end
end
add("Core Street", "z", 0, -200, -80, 16, "local")
add("Core Street", "z", 0, 80, 200, 16, "local")
Layout.Streets = streets

-- Name of the street on a given line at a point, or nil.
function Layout.streetAt(axis: string, at: number, along: number): string?
	for _, s in streets do
		if s.axis == axis and s.at == at and along >= s.from - 0.01 and along <= s.to + 0.01 then
			return s.name
		end
	end
	return nil
end

-- Intersections: every crossing of an east-west line and a north-south line that both exist there.
local EW = { -600, -400, -200, 0, 200, 400, 600 }
local NS = { -600, -400, -200, 0, 200, 400, 600 }
Layout.Intersections = {}
for _, z in EW do
	for _, x in NS do
		if not (x == 0 and z == 0) then
			local w1 = Layout.streetAt("z", z, x - 2) or Layout.streetAt("z", z, x)
			local e1 = Layout.streetAt("z", z, x + 2) or Layout.streetAt("z", z, x)
			local n1 = Layout.streetAt("x", x, z - 2) or Layout.streetAt("x", x, z)
			local s1 = Layout.streetAt("x", x, z + 2) or Layout.streetAt("x", x, z)
			if (w1 or e1) and (n1 or s1) then
				table.insert(Layout.Intersections, { x = x, z = z, west = w1, east = e1, north = n1, south = s1 })
			end
		end
	end
end

-- Width of the road on a line (for sign and kerb placement).
function Layout.roadWidth(axis: string, at: number): number
	for _, s in streets do
		if s.axis == axis and s.at == at then return s.width end
	end
	return 0
end

-- Spawn plaza, HQ and the gates (district entrances = where a local street meets an arterial).
Layout.Spawn = { pos = Vector3.new(0, 0.8, 690), plaza = { x0 = -110, x1 = 110, z0 = 614, z1 = 800 }, hq = Vector3.new(0, 0.7, 755) }
Layout.Apex = Vector3.new(0, 0.7, 0)

function Layout.gates(d)
	local h = Layout.HALF
	return {
		{ side = "W", pos = Vector3.new(d.cx - h + 9, 0, d.cz), face = Vector3.new(-1, 0, 0) },
		{ side = "E", pos = Vector3.new(d.cx + h - 9, 0, d.cz), face = Vector3.new(1, 0, 0) },
		{ side = "N", pos = Vector3.new(d.cx, 0, d.cz - h + 9), face = Vector3.new(0, 0, -1) },
		{ side = "S", pos = Vector3.new(d.cx, 0, d.cz + h - 9), face = Vector3.new(0, 0, 1) },
	}
end

-- Metro stops: one per district plaza (slot 7), plus Central at the spawn plaza and Apex.
function Layout.metroStops()
	local stops = { { key = "central", name = "Central (HQ)", pos = Vector3.new(-80, 0.8, 690) } }
	for _, d in Layout.Districts do
		local p = Layout.slot(d, 7)
		table.insert(stops, { key = d.key, name = d.name, pos = p + Vector3.new(0, 0.1, 0) })
	end
	return stops
end

-- The elevated metro line: a rounded square just outside the ring roads, deck top at y = deck.
-- Points run clockwise seen from above (NE, SE, SW, NW corners), each corner split into 12 steps.
Layout.Rail = { half = 640, radius = 60, deck = 30, width = 10 }

function Layout.railPoints(): { Vector3 }
	local R = Layout.Rail
	local c = R.half - R.radius
	local pts = {}
	for k, centre in { Vector2.new(c, -c), Vector2.new(c, c), Vector2.new(-c, c), Vector2.new(-c, -c) } do
		for i = 0, 12 do
			local a = math.rad(90 * (k - 1) + 7.5 * i)
			table.insert(pts, Vector3.new(centre.X + math.sin(a) * R.radius, R.deck, centre.Y - math.cos(a) * R.radius))
		end
	end
	return pts
end

-- Cyber Circuit: a race track on the open ground east of the Vault District. Its centre line is
-- two straights joined by half circles; laps run north up the west straight from the start line.
Layout.Circuit = { cx = 970, cz = 400, half = 180, radius = 210, width = 30 }

function Layout.circuitLength(): number
	local c = Layout.Circuit
	return 4 * c.half + 2 * math.pi * c.radius
end

-- The centre-line point (at ground level) and travel direction s studs past the start line.
function Layout.circuitAt(s: number): (Vector3, Vector3)
	local c = Layout.Circuit
	local r = c.radius
	s = s % Layout.circuitLength()
	local wx, ex = c.cx - r, c.cx + r
	if s < c.half then
		return Vector3.new(wx, 0, c.cz - s), Vector3.new(0, 0, -1)
	end
	s -= c.half
	local arc = math.pi * r
	if s < arc then -- north bend, west to east
		local a = math.pi - s / r
		return Vector3.new(c.cx + math.cos(a) * r, 0, c.cz - c.half - math.sin(a) * r), Vector3.new(math.sin(a), 0, math.cos(a))
	end
	s -= arc
	if s < 2 * c.half then
		return Vector3.new(ex, 0, c.cz - c.half + s), Vector3.new(0, 0, 1)
	end
	s -= 2 * c.half
	if s < arc then -- south bend, east to west
		local a = -s / r
		return Vector3.new(c.cx + math.cos(a) * r, 0, c.cz + c.half - math.sin(a) * r), Vector3.new(math.sin(a), 0, math.cos(a))
	end
	s -= arc
	return Vector3.new(wx, 0, c.cz + c.half - s), Vector3.new(0, 0, -1)
end

return Layout
