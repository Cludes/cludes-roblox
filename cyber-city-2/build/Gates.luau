-- Stage: a gateway arch over every district entrance, each with a map board beside it.
return function(Kit, L, MapDraw)
	local S = Kit.stage("Gates")
	local C = Kit.C

	-- A map board standing at pos, its face looking along dir.
	local function board(parent, name, pos: Vector3, dir: Vector3, w, h, header, color)
		local m = Kit.model(parent, name)
		local cf = CFrame.lookAt(pos, pos + dir)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Leg", Vector3.new(0.5, 2.4 + h, 0.5), cf * CFrame.new(sx * (w / 2 - 0.6), (2.4 + h) / 2, 0.45), C.dark, Enum.Material.Metal)
		end
		local panel = Kit.box(m, "Panel", Vector3.new(w, h + 1.6, 0.4), cf * CFrame.new(0, 2.4 + (h + 1.6) / 2, 0), C.navy, Enum.Material.SmoothPlastic)
		Kit.box(m, "Trim", Vector3.new(w + 0.4, 0.3, 0.5), cf * CFrame.new(0, 2.4 + h + 1.75, 0), color, Enum.Material.Neon)
		local g = Instance.new("SurfaceGui")
		g.Name = "MapGui"
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 50
		g.LightInfluence = 0
		g.Brightness = 1.3
		g.MaxDistance = 220
		local head = Instance.new("TextLabel")
		head.Name = "Header"
		head.BackgroundTransparency = 1
		head.Size = UDim2.new(1, 0, 1.4 / (h + 1.6), 0)
		head.Text = header
		head.TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.3)
		head.Font = Enum.Font.GothamBlack
		head.TextScaled = true
		head.Parent = g
		local holder = Instance.new("Frame")
		holder.Name = "Holder"
		holder.BackgroundTransparency = 1
		holder.Position = UDim2.new(0, 0, 1.5 / (h + 1.6), 0)
		holder.Size = UDim2.new(1, 0, h / (h + 1.6), 0)
		holder.Parent = g
		MapDraw.draw(L, holder, { here = pos })
		g.Parent = panel
		return m
	end

	local function arch(parent, d, gate, theme, rangeText)
		local isNS = gate.side == "N" or gate.side == "S"
		local roadW = isNS and d.nsRoad or L.LOCAL_ROAD
		local lat = roadW / 2 + L.SIDEWALK + 2.6 -- pillar feet clear of the sidewalk
		local m = Kit.model(parent, d.name .. " Gate " .. gate.side)
		m:SetAttribute("District", d.key)
		local base = Vector3.new(gate.pos.X, L.LOT_TOP, gate.pos.Z)
		local cf = CFrame.lookAt(base, base + gate.face) -- local -Z points out of the district
		local trim = d.color
		for _, sx in { -1, 1 } do
			Kit.box(m, "Pillar", Vector3.new(3.2, 26, 3.2), cf * CFrame.new(sx * lat, 13, 0), C.dark, Enum.Material.Metal)
			Kit.box(m, "PillarGlow", Vector3.new(3.4, 0.6, 3.4), cf * CFrame.new(sx * lat, 20, 0), trim, Enum.Material.Neon)
			Kit.box(m, "PillarFoot", Vector3.new(4.2, 1.2, 4.2), cf * CFrame.new(sx * lat, 0.6, 0), C.dark, Enum.Material.Metal)
		end
		local span = lat * 2 + 3.2
		-- Beam, glow and top overhang the pillars by different amounts, so no two end faces share a plane.
		local beam = Kit.box(m, "Beam", Vector3.new(span + 0.4, 6.4, 2.4), cf * CFrame.new(0, 26 + 3.2 - 0.6, 0), C.navy, Enum.Material.SmoothPlastic)
		Kit.box(m, "BeamGlow", Vector3.new(span + 0.8, 0.4, 2.6), cf * CFrame.new(0, 25.6 - 0.6, 0), trim, Enum.Material.Neon)
		Kit.box(m, "BeamTop", Vector3.new(span + 1.2, 0.4, 2.6), cf * CFrame.new(0, 31.8, 0), trim, Enum.Material.Neon)
		for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
			Kit.label2(beam, f, string.upper(d.name), theme .. "  |  " .. rangeText, trim, 0.6, { pps = 30, maxDistance = 2000 })
		end
		-- Map board beside the arch, facing players arriving from outside.
		local bpos = (cf * CFrame.new(lat + 9, 0, -1)).Position
		board(m, "MapBoard", bpos, gate.face, 12, 12, string.upper(d.name) .. " - CITY MAP", trim)
		return m
	end

	for _, d in L.Districts do
		local dm = Kit.model(S, d.name)
		for _, gate in L.gates(d) do
			arch(dm, d, gate, d.theme, string.format("Levels %d-%d  |  Boss: %s", d.first, d.first + 4, d.boss))
		end
		task.wait()
	end
	local cm = Kit.model(S, "The Core")
	for _, gate in L.gates(L.Core) do
		arch(cm, L.Core, gate, "Final boss", "Apex Tower needs all 8 district bosses")
	end
	-- The big welcome board at the spawn plaza, to the right of the spawn, facing it.
	local sp = L.Spawn.pos
	board(S, "SpawnMapBoard", Vector3.new(sp.X + 30, L.LOT_TOP, sp.Z - 6), Vector3.new(-1, 0, 0.35).Unit, 20, 20, "CYBER CITY - MAP", Color3.fromRGB(0, 190, 255))
	return "gates ok"
end
