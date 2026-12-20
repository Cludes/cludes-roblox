-- Stage: district plazas (slot 7: metro stop, map board, district totem), decor parks (slot 8),
-- the spawn plaza with Cyber HQ, the welcome arch and the Central metro stop. Lighting is in Neon.
return function(Kit, L, B, MapDraw)
	local S = Kit.stage("Plazas")
	local C = Kit.C

	local function bench(parent, cf)
		local m = Kit.model(parent, "Bench")
		Kit.box(m, "Seat", Vector3.new(5, 0.4, 1.6), cf * CFrame.new(0, 1.6, 0), C.trunk, Enum.Material.Wood)
		Kit.box(m, "Back", Vector3.new(5, 1.6, 0.3), cf * CFrame.new(0, 2.6, 0.75), C.trunk, Enum.Material.Wood)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Leg", Vector3.new(0.3, 1.4, 1.4), cf * CFrame.new(sx * 2.2, 0.7, 0), C.dark, Enum.Material.Metal)
		end
	end

	-- Metro shelter: canopy, back panel with the stop name, and a ticket kiosk (prompt added by the metro system).
	local function shelter(parent, key, name, cf, color)
		local m = Kit.model(parent, "MetroStop")
		m:SetAttribute("Stop", key)
		Kit.box(m, "Pad", Vector3.new(16, 0.2, 8), cf * CFrame.new(0, 0.1, 0), C.walk:Lerp(color, 0.15), Enum.Material.Concrete)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Post", Vector3.new(0.5, 9, 0.5), cf * CFrame.new(sx * 7.5, 4.5, 3.2), C.dark, Enum.Material.Metal)
		end
		Kit.box(m, "Canopy", Vector3.new(17, 0.5, 8), cf * CFrame.new(0, 9.2, 0.5), C.dark, Enum.Material.Metal)
		Kit.ghost(Kit.box(m, "CanopyGlow", Vector3.new(17.2, 0.3, 0.3), cf * CFrame.new(0, 9.2, -3.6), color, Enum.Material.Neon))
		local back = Kit.box(m, "BackPanel", Vector3.new(15, 7, 0.3), cf * CFrame.new(0, 4.8, 3.6), C.navy, Enum.Material.Glass, { Transparency = 0.15 })
		Kit.label2(back, Enum.NormalId.Front, "METRO", name, Color3.fromRGB(255, 255, 255), 0.55, { pps = 40, smallColor = color })
		bench(m, cf * CFrame.new(-3, 0, 2.4))
		local kiosk = Kit.box(m, "Kiosk", Vector3.new(2.4, 5, 1.2), cf * CFrame.new(5.4, 2.5, 1.6), C.dark, Enum.Material.Metal)
		local screen = Kit.box(m, "KioskScreen", Vector3.new(2, 1.6, 0.1), cf * CFrame.new(5.4, 4, 0.95), color, Enum.Material.Neon)
		Kit.ghost(screen)
		Kit.label(screen, Enum.NormalId.Front, "RIDE", { color = Color3.new(0, 0, 0), pps = 60 })
		kiosk:SetAttribute("MetroKiosk", key)
		return m
	end

	local function mapBoard(parent, pos, dir, header, color)
		local m = Kit.model(parent, "MapBoard")
		local cf = CFrame.lookAt(pos, pos + dir)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Leg", Vector3.new(0.5, 14.4, 0.5), cf * CFrame.new(sx * 5.4, 7.2, 0.45), C.dark, Enum.Material.Metal)
		end
		local panel = Kit.box(m, "Panel", Vector3.new(12, 13.6, 0.4), cf * CFrame.new(0, 2.4 + 6.8, 0), C.navy)
		local g = Instance.new("SurfaceGui")
		g.Name = "MapGui"
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 50
		g.LightInfluence = 0
		g.Brightness = 1.3
		g.MaxDistance = 220
		local head = Instance.new("TextLabel")
		head.BackgroundTransparency = 1
		head.Size = UDim2.fromScale(1, 1.4 / 13.6)
		head.Text = header
		head.TextColor3 = color
		head.Font = Enum.Font.GothamBlack
		head.TextScaled = true
		head.Parent = g
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Position = UDim2.fromScale(0, 1.5 / 13.6)
		holder.Size = UDim2.fromScale(1, 12 / 13.6)
		holder.Parent = g
		MapDraw.draw(L, holder, { here = pos })
		g.Parent = panel
		return m
	end

	for _, d in L.Districts do
		local dm = Kit.model(S, d.name)
		-- Slot 7: the district plaza.
		local pos, face = L.slot(d, 7)
		local cf = CFrame.lookAt(pos, pos + face)
		local p = Kit.model(dm, "Plaza")
		Kit.box(p, "Paving", Vector3.new(72, 0.1, 58), cf * CFrame.new(0, 0.05, -1), C.walk:Lerp(Color3.new(1, 1, 1), 0.15), Enum.Material.Pavement)
		Kit.ghost(Kit.box(p, "Inlay", Vector3.new(60, 0.12, 1.2), cf * CFrame.new(0, 0.1, -8), d.color, Enum.Material.Neon))
		shelter(p, d.key, d.name, cf * CFrame.new(-14, 0.1, -18), d.color)
		mapBoard(p, (cf * CFrame.new(12, 0.1, -22)).Position, face, string.upper(d.name) .. " - CITY MAP", d.color)
		local totem = Kit.box(p, "Totem", Vector3.new(4, 22, 4), cf * CFrame.new(26, 11, 4), C.dark, Enum.Material.Metal)
		for _, f in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
			Kit.label(totem, f, string.upper(d.name), { color = d.color, pps = 20, maxDistance = 800 })
		end
		Kit.ghost(Kit.box(p, "TotemCap", Vector3.new(4.6, 0.6, 4.6), cf * CFrame.new(26, 22.3, 4), d.color, Enum.Material.Neon))
		for _, t in { { -30, 20 }, { 30, 20 }, { -30, -6 } } do
			Kit.tree(p, (cf * CFrame.new(t[1], 0.1, t[2])).Position, 1)
		end
		for _, x in { 0, 12 } do
			bench(p, cf * CFrame.new(x, 0.1, 14) * CFrame.Angles(0, math.rad(180), 0))
		end
		-- Slot 8: a small park.
		local pos8, face8 = L.slot(d, 8)
		local cf8 = CFrame.lookAt(pos8, pos8 + face8)
		local park = Kit.model(dm, "Park")
		Kit.box(park, "Lawn", Vector3.new(70, 0.1, 56), cf8 * CFrame.new(0, 0.05, 0), Color3.fromRGB(78, 136, 70), Enum.Material.Grass)
		Kit.cyl(park, "FountainBasin", 1.6, 8, cf8 * CFrame.new(0, 0.8, 0), C.walk, Enum.Material.Concrete)
		local water = Kit.cyl(park, "FountainWater", 0.2, 7.2, cf8 * CFrame.new(0, 1.65, 0), Color3.fromRGB(70, 140, 200), Enum.Material.Glass, { Transparency = 0.3 })
		Kit.ghost(water)
		Kit.cyl(park, "FountainColumn", 4, 1, cf8 * CFrame.new(0, 2, 0), d.color, Enum.Material.Neon)
		for _, t in { { -26, -18 }, { 26, -18 }, { -26, 18 }, { 26, 18 }, { 0, 22 } } do
			Kit.tree(park, (cf8 * CFrame.new(t[1], 0.1, t[2])).Position, 1.1)
		end
		for _, x in { -12, 12 } do
			bench(park, cf8 * CFrame.new(x, 0.1, -12) * CFrame.Angles(0, math.rad(180), 0))
		end
		task.wait()
	end

	-- Spawn plaza.
	local sp = Kit.model(S, "SpawnPlaza")
	local spawnPos = L.Spawn.pos
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 0.4, 10)
	spawn.CFrame = CFrame.lookAt(spawnPos + Vector3.new(0, 0.1, 0), spawnPos + Vector3.new(0, 0.1, -10))
	spawn.Color = Color3.fromRGB(0, 190, 255)
	spawn.Material = Enum.Material.Neon
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.TopSurface = Enum.SurfaceType.Smooth
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end
	spawn.Parent = sp
	for _, s in workspace:GetChildren() do
		if s:IsA("SpawnLocation") then s:Destroy() end
	end
	Kit.box(sp, "SpawnRing", Vector3.new(16, 0.12, 16), CFrame.new(spawnPos + Vector3.new(0, -0.04, 0)), C.navy, Enum.Material.SmoothPlastic)

	-- Cyber HQ, door facing the spawn.
	local hqPos = L.Spawn.hq
	local hcf = CFrame.lookAt(hqPos, hqPos + Vector3.new(0, 0, -1))
	local hq = Kit.model(sp, "Cyber HQ")
	local st = Kit.Style.downtown
	B.shell(Kit, hq, hcf, 90, 40, 18, st)
	B.body(Kit, hq, hcf, 90, 40, 18, 40, st, Color3.fromRGB(0, 190, 255))
	local sign = Kit.box(hq, "FrontSign", Vector3.new(50, 10, 0.6), hcf * CFrame.new(0, 26, -20.6), C.navy)
	Kit.label2(sign, Enum.NormalId.Front, "CYBER HQ", "Hand in flags  |  Missions  |  Leaderboard", Color3.fromRGB(0, 190, 255), 0.62, { pps = 20, maxDistance = 2500 })
	B.doorSign(Kit, hq, hcf, 40, "CYBER HQ", "Start here\nPick a mission, hand in flags\nCheck your rank", Color3.fromRGB(0, 190, 255))

	-- Welcome arch where the plaza meets the South Ring Road.
	local acf = CFrame.lookAt(Vector3.new(0, L.LOT_TOP, 622), Vector3.new(0, L.LOT_TOP, 600))
	local arch = Kit.model(sp, "WelcomeArch")
	for _, sx in { -1, 1 } do
		Kit.box(arch, "Pillar", Vector3.new(4, 30, 4), acf * CFrame.new(sx * 34, 15, 0), C.dark, Enum.Material.Metal)
		Kit.ghost(Kit.box(arch, "PillarGlow", Vector3.new(4.2, 0.6, 4.2), acf * CFrame.new(sx * 34, 24, 0), Color3.fromRGB(0, 190, 255), Enum.Material.Neon))
	end
	local beam = Kit.box(arch, "Beam", Vector3.new(72.4, 8, 3), acf * CFrame.new(0, 33, 0), C.navy)
	Kit.ghost(Kit.box(arch, "BeamGlow", Vector3.new(72.8, 0.5, 3.2), acf * CFrame.new(0, 28.8, 0), Color3.fromRGB(0, 190, 255), Enum.Material.Neon))
	for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Kit.label2(beam, f, "CYBER CITY", "Follow Root Boulevard north to Apex Tower", Color3.fromRGB(0, 190, 255), 0.64, { pps = 24, maxDistance = 2500 })
	end

	shelter(sp, "central", "Central (HQ)", CFrame.lookAt(Vector3.new(-80, L.LOT_TOP, 690), Vector3.new(-70, L.LOT_TOP, 690)), Color3.fromRGB(0, 190, 255))
	for _, t in { { -90, 640 }, { 90, 640 }, { -90, 780 }, { 90, 780 }, { -60, 740 }, { 60, 740 } } do
		Kit.tree(sp, Vector3.new(t[1], L.LOT_TOP, t[2]), 1.2)
	end
	for _, x in { -40, 40 } do
		bench(sp, CFrame.new(x, L.LOT_TOP, 660))
	end

	return "plazas ok"
end
