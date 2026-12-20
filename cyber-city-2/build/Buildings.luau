-- Stage: the 40 level buildings (walk-in ground floor, neon numbers, door sign, hidden beacon)
-- and the skyline fillers behind them. Boss towers reuse Buildings.shell via the returned table.
local B = {}

-- Hollow ground floor at cf (base on the lot, local -Z = front). Returns the model.
function B.shell(Kit, parent, cf: CFrame, w: number, d: number, hg: number, st)
	local m = Kit.model(parent, "Shell")
	local wall, wmat = st.wall, st.wmat
	Kit.box(m, "Floor", Vector3.new(w - 2, 0.3, d - 2), cf * CFrame.new(0, 0.15, 0), Color3.fromRGB(70, 72, 78), Enum.Material.SmoothPlastic)
	Kit.box(m, "WallBack", Vector3.new(w, hg, 1), cf * CFrame.new(0, hg / 2, d / 2 - 0.5), wall, wmat)
	Kit.box(m, "WallLeft", Vector3.new(1, hg, d - 2), cf * CFrame.new(-(w / 2 - 0.5), hg / 2, 0), wall, wmat)
	Kit.box(m, "WallRight", Vector3.new(1, hg, d - 2), cf * CFrame.new(w / 2 - 0.5, hg / 2, 0), wall, wmat)
	local side = (w - 10) / 2
	Kit.box(m, "WallFrontL", Vector3.new(side, hg, 1), cf * CFrame.new(-(5 + side / 2), hg / 2, -d / 2 + 0.5), wall, wmat)
	Kit.box(m, "WallFrontR", Vector3.new(side, hg, 1), cf * CFrame.new(5 + side / 2, hg / 2, -d / 2 + 0.5), wall, wmat)
	Kit.box(m, "Lintel", Vector3.new(10, hg - 11, 1), cf * CFrame.new(0, 11 + (hg - 11) / 2, -d / 2 + 0.5), wall, wmat)
	-- Shop windows either side of the door (decor on the wall face).
	for _, sx in { -1, 1 } do
		Kit.ghost(Kit.box(m, "ShopWindow", Vector3.new(math.min(12, side - 4), 7, 0.3), cf * CFrame.new(sx * (5 + side / 2), 6.5, -d / 2 - 0.1), st.glass, Enum.Material.Glass, { Transparency = 0.1, Reflectance = 0.2 }))
	end
	local lamp = Kit.box(m, "CeilingLight", Vector3.new(6, 0.3, 6), cf * CFrame.new(0, hg - 0.15, 0), Color3.fromRGB(240, 240, 255), Enum.Material.Neon)
	Kit.ghost(lamp)
	Kit.light(lamp, Color3.fromRGB(240, 240, 255), 45, 1.4)
	local e = Kit.box(m, "Entrance", Vector3.new(1, 1, 1), cf * CFrame.new(0, 3, -d / 2 - 3), Color3.new(1, 1, 1), nil, { Transparency = 1 })
	Kit.ghost(e)
	return m
end

-- Number and title side by side on a panel face.
function B.numberSign(part: BasePart, face: Enum.NormalId, num: string, title: string, color: Color3, pps: number?)
	local g = Instance.new("SurfaceGui")
	g.Name = "Sign" .. face.Name
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 20
	g.LightInfluence = 0
	g.Brightness = 2
	g.MaxDistance = 2500
	local n = Instance.new("TextLabel")
	n.Name = "Number"
	n.BackgroundTransparency = 1
	n.Size = UDim2.fromScale(0.36, 1)
	n.Text = num
	n.TextColor3 = color
	n.Font = Enum.Font.GothamBlack
	n.TextScaled = true
	n.Parent = g
	local t = n:Clone()
	t.Name = "Title"
	t.Position = UDim2.fromScale(0.37, 0.12)
	t.Size = UDim2.fromScale(0.6, 0.76)
	t.Text = title
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextWrapped = true
	t.Parent = g
	g.Parent = part
	return g
end

-- Upper storeys, window bands, parapet, neon corners. Starts at y = from, ends at y = h.
function B.body(Kit, parent, cf: CFrame, w: number, d: number, from: number, h: number, st, color: Color3)
	local m = Kit.model(parent, "Body")
	Kit.box(m, "Upper", Vector3.new(w, h - from, d), cf * CFrame.new(0, from + (h - from) / 2, 0), st.wall, st.wmat)
	local y = from + 3
	while y + 5 < h - 2 do
		for _, sz in { -1, 1 } do
			Kit.ghost(Kit.box(m, "Band", Vector3.new(w - 6, 5, 0.4), cf * CFrame.new(0, y + 2.5, sz * (d / 2 + 0.1)), st.glass, Enum.Material.Glass, { Reflectance = 0.25 }))
		end
		for _, sx in { -1, 1 } do
			Kit.ghost(Kit.box(m, "Band", Vector3.new(0.4, 5, d - 6), cf * CFrame.new(sx * (w / 2 + 0.1), y + 2.5, 0), st.glass, Enum.Material.Glass, { Reflectance = 0.25 }))
		end
		y += 10
	end
	for _, sz in { -1, 1 } do
		Kit.box(m, "Parapet", Vector3.new(w + 1, 2, 1), cf * CFrame.new(0, h + 1, sz * d / 2), st.trim, Enum.Material.SmoothPlastic)
	end
	for _, sx in { -1, 1 } do
		Kit.box(m, "Parapet", Vector3.new(1, 2, d - 1), cf * CFrame.new(sx * w / 2, h + 1, 0), st.trim, Enum.Material.SmoothPlastic)
		Kit.ghost(Kit.box(m, "CornerGlow", Vector3.new(0.5, h - 1, 0.5), cf * CFrame.new(sx * (w / 2 + 0.3), h / 2 + 0.5, -(d / 2 + 0.3)), color, Enum.Material.Neon))
	end
	Kit.ghost(Kit.box(m, "TopGlow", Vector3.new(w + 1.2, 0.5, 0.5), cf * CFrame.new(0, h + 2.25, -(d / 2 + 0.1)), color, Enum.Material.Neon))
	return m
end

-- Beacon over a building: hidden until the client shows it for that player.
function B.beacon(Kit, parent, pos: Vector3, color: Color3, id: string)
	local p = Kit.cyl(parent, "Beacon", 400, 2.5, CFrame.new(pos + Vector3.new(0, 200, 0)), color, Enum.Material.Neon, { Transparency = 1 })
	Kit.ghost(p)
	p:SetAttribute("Beacon", id)
	return p
end

-- Door sign on a post in the front garden.
function B.doorSign(Kit, parent, cf: CFrame, d: number, head: string, lines: string, color: Color3)
	local m = Kit.model(parent, "DoorSign")
	local base = cf * CFrame.new(9, 0, -d / 2 - 4.5)
	Kit.cyl(m, "Post", 6.6, 0.2, base * CFrame.new(0, 3.3, 0.4), Kit.C.dark, Enum.Material.Metal) -- behind the panel
	local panel = Kit.box(m, "Panel", Vector3.new(6, 4.2, 0.3), base * CFrame.new(0, 5.2, 0), Kit.C.navy, Enum.Material.SmoothPlastic)
	Kit.box(m, "Stripe", Vector3.new(6, 0.3, 0.35), base * CFrame.new(0, 7.45, 0), color, Enum.Material.Neon)
	Kit.label2(panel, Enum.NormalId.Front, head, lines, color, 0.34, { pps = 60, maxDistance = 120 })
	return m
end

function B.run(Kit, L)
	local S = Kit.stage("Buildings")
	local count = 0
	for _, d in L.Districts do
		local dm = Kit.model(S, d.name)
		local st = Kit.Style[d.key]
		for slot = 1, 5 do
			local n = d.first + slot - 1
			local info = L.Levels[n]
			local pos, face = L.slot(d, slot)
			local cf = CFrame.lookAt(pos, pos + face)
			local w = L.FOOTPRINT
			local h = 34 + 6 * (slot - 1)
			local m = Kit.model(dm, string.format("L%02d %s", n, info.title))
			m:SetAttribute("Level", n)
			m:SetAttribute("District", d.key)
			m:SetAttribute("Title", info.title)
			B.shell(Kit, m, cf, w, w, 16, st)
			B.body(Kit, m, cf, w, w, 16, h, st, d.color)
			-- Big number over the door, a double-sided rooftop sign, and side numbers.
			local front = Kit.box(m, "FrontSign", Vector3.new(30, 12, 0.6), cf * CFrame.new(0, 16 + 8, -w / 2 - 0.5), Kit.C.navy, Enum.Material.SmoothPlastic)
			B.numberSign(front, Enum.NormalId.Front, tostring(n), info.title, d.color)
			-- At the front edge of the roof so it reads from the street as well as from afar.
			local roof = Kit.box(m, "RoofSign", Vector3.new(36, 12, 0.8), cf * CFrame.new(0, h + 2 + 9, -w / 2 + 4), Kit.C.navy, Enum.Material.SmoothPlastic)
			for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
				B.numberSign(roof, f, tostring(n), info.title, d.color)
			end
			for _, sx in { -1, 1 } do
				Kit.box(m, "RoofLeg", Vector3.new(0.8, 4, 0.8), cf * CFrame.new(sx * 14, h + 2 + 1, -w / 2 + 4.8), Kit.C.dark, Enum.Material.Metal)
				local sidePanel = Kit.box(m, "SideNumber", Vector3.new(0.4, 16, 16), cf * CFrame.new(sx * (w / 2 + 0.7), h - 11, -8), Kit.C.navy, Enum.Material.SmoothPlastic)
				Kit.label(sidePanel, sx < 0 and Enum.NormalId.Left or Enum.NormalId.Right, tostring(n), { color = d.color, pps = 12, maxDistance = 2500, brightness = 2 })
			end
			local week = L.Weeks[info.week]
			B.doorSign(Kit, m, cf, w, "LEVEL " .. n, string.format("%s\n%s  |  Week %d: %s\n%d %s", info.title, d.name, info.week, week, n, d.ew), d.color)
			-- Path from the sidewalk to the door.
			Kit.box(m, "Path", Vector3.new(10, 0.1, L.FRONT_SETBACK), cf * CFrame.new(0, 0.05, -w / 2 - L.FRONT_SETBACK / 2), Kit.C.walk:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Concrete)
			B.beacon(Kit, m, pos + Vector3.new(0, h + 2, 0), d.color, tostring(n))
			count += 1
			task.wait()
		end
		-- Skyline fillers deeper in the block.
		local rng = Random.new(d.order * 1000)
		for slot = 1, 8 do
			local p = L.filler(d, slot)
			local h = rng:NextInteger(42, 110)
			local fw = rng:NextInteger(46, 56)
			local cf = CFrame.new(p)
			local fm = Kit.model(dm, "Filler")
			Kit.box(fm, "Plinth", Vector3.new(fw, 1, fw), cf * CFrame.new(0, 0.5, 0), st.trim, Enum.Material.Concrete)
			B.body(Kit, fm, cf, fw, fw, 1, h, st, d.color)
		end
		task.wait()
	end
	-- The Core's four corner towers.
	local core = Kit.model(S, "The Core")
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local p = Vector3.new(sx * 133, L.LOT_TOP, sz * 133)
			B.body(Kit, core, CFrame.new(p), 70, 70, 0, 70, Kit.Style.core, L.Core.color)
		end
	end
	return "buildings ok: " .. count
end

return B
