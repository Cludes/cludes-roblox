-- Stage: roads (no overlapping road parts), centre lines, boulevard median, street signs, lamps.
return function(Kit, L)
	local S = Kit.stage("Streets")
	local C = Kit.C
	local RT = L.ROAD_TOP

	-- Crossing intervals along a street: other-axis lines that meet it inside its span.
	local function crossings(s)
		local out = {}
		for _, k in L.Intersections do
			local along = s.axis == "z" and k.x or k.z
			local at = s.axis == "z" and k.z or k.x
			if at == s.at and along >= s.from - 0.01 and along <= s.to + 0.01 then
				local otherAxis = s.axis == "z" and "x" or "z"
				local w = 0
				for _, o in L.Streets do
					if o.axis == otherAxis and o.at == along and s.at >= o.from - 0.01 and s.at <= o.to + 0.01 then
						w = math.max(w, o.width)
					end
				end
				table.insert(out, { p = along, w = w })
			end
		end
		table.sort(out, function(a, b) return a.p < b.p end)
		return out
	end

	-- Segments of a street between crossings: list of {a, b}.
	local function segments(s)
		local segs, cur = {}, s.from
		for _, c in crossings(s) do
			local a, b = c.p - c.w / 2, c.p + c.w / 2
			if a > cur + 0.01 then table.insert(segs, { cur, math.min(a, s.to) }) end
			cur = math.max(cur, b)
		end
		if s.to > cur + 0.01 then table.insert(segs, { cur, s.to }) end
		return segs
	end

	-- Box along a street: from a to b along it, lateral offset off, width w, heights y0..y1.
	local function along(parent, name, s, a, b, off, w, y0, y1, color, mat)
		if s.axis == "z" then
			return Kit.rect(parent, name, a, s.at + off - w / 2, b, s.at + off + w / 2, y0, y1, color, mat)
		else
			return Kit.rect(parent, name, s.at + off - w / 2, a, s.at + off + w / 2, b, y0, y1, color, mat)
		end
	end
	local function pointAt(s, t, off, y)
		if s.axis == "z" then return Vector3.new(t, y, s.at + off) end
		return Vector3.new(s.at + off, y, t)
	end

	-- Door paths cross sidewalks: keep lamps away from them.
	local doorX = {}
	for _, d in L.Districts do
		for slot = 1, 8 do
			local p = L.slot(d, slot)
			table.insert(doorX, { x = p.X, z = d.cz })
		end
	end
	local function nearDoor(pos)
		for _, dx in doorX do
			if math.abs(pos.X - dx.x) < 9 and math.abs(pos.Z - dx.z) < 20 then return true end
		end
		return false
	end
	local function insideCity(pos)
		local e = L.CITY_EDGE
		if pos.X < -e or pos.X > e or pos.Z < -e or pos.Z > e then return false end
		return true
	end

	local roads = Kit.model(S, "Roads")
	local lines = Kit.model(S, "Markings")
	local lamps = Kit.model(S, "Lamps")
	local median = Kit.model(S, "Median")
	local lampCount = 0
	for _, s in L.Streets do
		local folder = Kit.model(roads, s.name)
		for _, seg in segments(s) do
			local a, b = seg[1], seg[2]
			along(folder, "Road", s, a, b, 0, s.width, 0, RT, C.asphalt, Enum.Material.Asphalt)
			if s.kind == "arterial" then
				along(lines, "Line", s, a + 2, b - 2, -0.35, 0.25, RT, RT + 0.02, C.yellow, Enum.Material.SmoothPlastic)
				along(lines, "Line", s, a + 2, b - 2, 0.35, 0.25, RT, RT + 0.02, C.yellow, Enum.Material.SmoothPlastic)
			elseif s.kind == "local" then
				local t = a + 4
				while t + 5 < b - 3 do
					along(lines, "Dash", s, t, t + 5, 0, 0.25, RT, RT + 0.02, C.white, Enum.Material.SmoothPlastic)
					t += 12
				end
			elseif s.kind == "boulevard" and b - a > 20 then
				along(median, "Median", s, a + 6, b - 6, 0, 3, RT, L.WALK_TOP, Color3.fromRGB(70, 96, 60), Enum.Material.Grass)
				local t = a + 20
				while t < b - 14 do
					Kit.tree(median, pointAt(s, t, 0, L.WALK_TOP), 0.8)
					t += 36
				end
			end
			-- Lamps on both kerbs, inside the city only, clear of door paths.
			local t = a + 12
			local n = 0
			while t < b - 8 do
				for _, side in { -1, 1 } do
					local pos = pointAt(s, t, side * (s.width / 2 + 1.2), L.WALK_TOP)
					if insideCity(pos) and not nearDoor(pos) then
						local inward = s.axis == "z" and Vector3.new(0, 0, -side) or Vector3.new(-side, 0, 0)
						n += 1
						Kit.lamp(lamps, pos, inward, Color3.fromRGB(255, 236, 200), n % 3 == 0)
						lampCount += 1
					end
				end
				t += 60
			end
		end
		task.wait()
	end

	-- Intersection squares (built once each) and sign posts on the north-east corner.
	local signs = Kit.model(S, "StreetSigns")
	local function lineWidth(axis, at, alongPos)
		local w = 0
		for _, o in L.Streets do
			if o.axis == axis and o.at == at and alongPos >= o.from - 0.01 and alongPos <= o.to + 0.01 then w = math.max(w, o.width) end
		end
		return w
	end
	local function bladeText(a, b)
		if a and b and a ~= b then return "&lt; " .. a .. "  |  " .. b .. " &gt;" end
		return a or b or ""
	end
	for i, k in L.Intersections do
		local wNS = lineWidth("x", k.x, k.z) -- width of the north-south road here
		local wEW = lineWidth("z", k.z, k.x)
		Kit.rect(roads, "Junction", k.x - wNS / 2, k.z - wEW / 2, k.x + wNS / 2, k.z + wEW / 2, 0, RT, C.asphalt, Enum.Material.Asphalt)
		local post = Kit.model(signs, string.format("Sign %d,%d", k.x, k.z))
		local base = Vector3.new(k.x + wNS / 2 + 2.6, L.WALK_TOP, k.z - wEW / 2 - 2.6)
		if not insideCity(base) then base = Vector3.new(base.X, 0, base.Z) end
		Kit.cyl(post, "Pole", 13.6, 0.25, CFrame.new(base + Vector3.new(0, 6.8, 0)), Kit.C.dark, Enum.Material.Metal)
		local ewText = bladeText(k.west, k.east)
		local nsText = bladeText(k.north, k.south)
		local ewLen = math.max(12, #ewText * 0.55)
		local nsLen = math.max(12, #nsText * 0.55)
		-- Blades run along the sidewalks away from the junction, never over the roads.
		local ewBlade = Kit.ghost(Kit.box(post, "BladeEW", Vector3.new(ewLen, 2, 0.25), CFrame.new(base + Vector3.new(ewLen / 2 - 1, 11.6, 0)), C.navy, Enum.Material.SmoothPlastic))
		local nsBlade = Kit.ghost(Kit.box(post, "BladeNS", Vector3.new(0.25, 2, nsLen), CFrame.new(base + Vector3.new(0, 13.9, -nsLen / 2 + 1)), C.navy, Enum.Material.SmoothPlastic))
		for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
			Kit.label(ewBlade, f, ewText, { font = Enum.Font.GothamBold, pps = 40, pad = 0.08 })
		end
		for _, f in { Enum.NormalId.Left, Enum.NormalId.Right } do
			Kit.label(nsBlade, f, nsText, { font = Enum.Font.GothamBold, pps = 40, pad = 0.08 })
		end
		if i % 8 == 0 then task.wait() end
	end
	return string.format("streets ok: %d intersections, %d lamps", #L.Intersections, lampCount)
end
