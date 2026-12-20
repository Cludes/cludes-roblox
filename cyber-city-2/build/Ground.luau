-- Stage: ground, sea, district lots with sidewalks, Apex Square and the spawn plaza.
return function(Kit, L)
	local S = Kit.stage("Ground")
	local C = Kit.C
	local bp = workspace:FindFirstChild("Baseplate")
	if bp then bp:Destroy() end

	-- Grass outside and under the city (tiles stay under the 2048 part limit).
	local g = Kit.model(S, "Grass")
	for _, t in { { -640, -1100, 330, 100 }, { 330, -1100, 1300, 100 }, { -640, 100, 330, 1300 }, { 330, 100, 1300, 1300 } } do
		Kit.rect(g, "GrassTile", t[1], t[2], t[3], t[4], -4, 0, C.grass, Enum.Material.Grass)
	end
	-- Seawall along the city's west edge, then the sea.
	Kit.rect(g, "Seawall", -646, -1100, -640, 1300, -26, 0.6, Color3.fromRGB(120, 118, 112), Enum.Material.Concrete)
	local terrain = workspace.Terrain
	terrain:FillBlock(CFrame.new(-1100, -27, 100), Vector3.new(920, 6, 2400), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(-1100, -12.5, 100), Vector3.new(920, 23, 2400), Enum.Material.Water)

	-- A lot slab plus sidewalk bands. skip: edges without a sidewalk ("N" = min z, "S" = max z, "W" = min x, "E" = max x).
	local function lot(parent, name, x0, z0, x1, z1, style, skip)
		skip = skip or {}
		Kit.rect(parent, name, x0, z0, x1, z1, 0, L.LOT_TOP, style.ground, style.gmat)
		local w = L.SIDEWALK
		local y0, y1 = L.LOT_TOP, L.WALK_TOP
		if not skip.N then Kit.rect(parent, "Walk", x0, z0, x1, z0 + w, y0, y1, C.walk, Enum.Material.Concrete) end
		if not skip.S then Kit.rect(parent, "Walk", x0, z1 - w, x1, z1, y0, y1, C.walk, Enum.Material.Concrete) end
		local za = skip.N and z0 or z0 + w
		local zb = skip.S and z1 or z1 - w
		if not skip.W then Kit.rect(parent, "Walk", x0, za, x0 + w, zb, y0, y1, C.walk, Enum.Material.Concrete) end
		if not skip.E then Kit.rect(parent, "Walk", x1 - w, za, x1, zb, y0, y1, C.walk, Enum.Material.Concrete) end
	end

	local H = L.HALF
	for _, d in L.Districts do
		local m = Kit.model(S, d.name)
		m:SetAttribute("District", d.key)
		local st = Kit.Style[d.key]
		local ns, ew = d.nsRoad / 2, L.LOCAL_ROAD / 2
		for _, q in { { -H, -ns, -H, -ew }, { ns, H, -H, -ew }, { -H, -ns, ew, H }, { ns, H, ew, H } } do
			lot(m, "Lot", d.cx + q[1], d.cz + q[3], d.cx + q[2], d.cz + q[4], st)
		end
		task.wait()
	end

	-- The Core: four L-shaped corners round Apex Square, the square ring road and the island.
	local core = Kit.model(S, "The Core")
	local st = Kit.Style.core
	local R, I = L.Core.ringOuter, L.Core.ringInner
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			-- A: beside Core Street, outside the square. B: beside the boulevard, beyond the square.
			local ax0, ax1 = math.min(sx * R, sx * H), math.max(sx * R, sx * H)
			local az0, az1 = math.min(sz * 8, sz * R), math.max(sz * 8, sz * R)
			lot(core, "LotA", ax0, az0, ax1, az1, st, sz > 0 and { S = true } or { N = true })
			local bx0, bx1 = math.min(sx * 20, sx * H), math.max(sx * 20, sx * H)
			local bz0, bz1 = math.min(sz * R, sz * H), math.max(sz * R, sz * H)
			lot(core, "LotB", bx0, bz0, bx1, bz1, st)
		end
	end
	Kit.rect(core, "ApexSquareRoad", -R, -R, R, R, 0, L.ROAD_TOP, C.asphalt, Enum.Material.Asphalt)
	lot(core, "Island", -I, -I, I, I, st)

	-- Spawn plaza south of the South Ring Road.
	local P = L.Spawn.plaza
	lot(S, "SpawnPlaza", P.x0, P.z0, P.x1, P.z1, Kit.Style.downtown)
	return "ground ok"
end
