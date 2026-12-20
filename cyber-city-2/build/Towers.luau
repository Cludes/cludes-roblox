-- Stage: the eight district boss towers (slot 6, each its district's landmark) and Apex Tower.
return function(Kit, L, B)
	local S = Kit.stage("Towers")
	local C = Kit.C
	local W = L.FOOTPRINT

	local function cylUp(parent, name, y0, y1, r, cf, color, mat)
		return Kit.cyl(parent, name, y1 - y0, r, cf * CFrame.new(0, (y0 + y1) / 2, 0), color, mat)
	end
	local function bigLabels(parent, cf, y, size, half, text, color)
		-- Four panels high on the tower so the boss id reads from every direction.
		for i = 0, 3 do
			local rot = cf * CFrame.Angles(0, math.rad(90 * i), 0)
			local p = Kit.box(parent, "BossId", Vector3.new(size, size * 0.55, 0.5), rot * CFrame.new(0, y, -(half + 0.6)), C.navy, Enum.Material.SmoothPlastic)
			Kit.label(p, Enum.NormalId.Front, text, { color = color, pps = 8, maxDistance = 4000, brightness = 2.2 })
		end
	end

	-- Silhouettes above the shared 16-stud walk-in ground floor. Each returns the top height.
	local Top = {}
	function Top.downtown(m, cf, st, col)
		B.body(Kit, m, cf, 48, 48, 16, 130, st, col)
		cylUp(m, "Mast", 132, 176, 0.8, cf, C.dark, Enum.Material.Metal)
		local dish = Kit.cyl(m, "Dish", 1.2, 7, cf * CFrame.new(0, 146, -3) * CFrame.Angles(math.rad(70), 0, 0), Color3.fromRGB(220, 224, 230), Enum.Material.Metal)
		Kit.ghost(dish)
		Kit.ghost(Kit.ball(m, "MastLight", 2.4, (cf * CFrame.new(0, 177, 0)).Position, Color3.fromRGB(255, 40, 40), Enum.Material.Neon))
		bigLabels(m, cf, 112, 22, 24, "B1", col)
		return 177
	end
	function Top.oldtown(m, cf, st, col)
		Kit.box(m, "Base", Vector3.new(W, 14, W), cf * CFrame.new(0, 23, 0), st.wall, st.wmat)
		Kit.box(m, "Shaft", Vector3.new(34, 84, 34), cf * CFrame.new(0, 30 + 42, 0), st.wall, st.wmat)
		Kit.box(m, "ClockRoom", Vector3.new(38, 22, 38), cf * CFrame.new(0, 114 + 11, 0), st.trim, Enum.Material.Concrete)
		for i = 0, 3 do
			local rot = cf * CFrame.Angles(0, math.rad(90 * i), 0)
			local face = Kit.cyl(m, "ClockFace", 0.6, 9, rot * CFrame.new(0, 125, -19.4) * CFrame.Angles(math.rad(90), 0, 0), Color3.fromRGB(250, 244, 226), Enum.Material.SmoothPlastic)
			Kit.ghost(face)
			Kit.ghost(Kit.box(m, "HourHand", Vector3.new(0.8, 5, 0.3), rot * CFrame.new(1.2, 126.5, -19.9) * CFrame.Angles(0, 0, math.rad(-35)), C.dark))
			Kit.ghost(Kit.box(m, "MinuteHand", Vector3.new(0.6, 7.5, 0.3), rot * CFrame.new(0, 128.2, -20.05), C.dark))
			Kit.ghost(Kit.cyl(m, "Ring", 0.4, 9.6, rot * CFrame.new(0, 125, -19.2) * CFrame.Angles(math.rad(90), 0, 0), col, Enum.Material.Neon))
		end
		local y = 136
		for i, s in { 34, 26, 18, 10, 4 } do
			Kit.box(m, "Roof" .. i, Vector3.new(s, 6, s), cf * CFrame.new(0, y + 3, 0), Color3.fromRGB(70, 60, 64), Enum.Material.Slate)
			y += 6
		end
		bigLabels(m, cf, 100, 18, 17, "B2", col)
		return y
	end
	function Top.web(m, cf, st, col)
		local y = 16
		for i, t in { { 46, 44 }, { 36, 40 }, { 26, 34 }, { 16, 24 } } do
			local s, hgt = t[1], t[2]
			Kit.box(m, "Tier" .. i, Vector3.new(s, hgt, s), cf * CFrame.new(0, y + hgt / 2, 0), st.wall, st.wmat)
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					Kit.ghost(Kit.box(m, "WebLine", Vector3.new(0.5, hgt - 0.1, 0.5), cf * CFrame.new(sx * (s / 2 + 0.2), y + hgt / 2, sz * (s / 2 + 0.2)), col, Enum.Material.Neon))
				end
			end
			Kit.ghost(Kit.box(m, "TierGlow", Vector3.new(s + 1, 0.6, s + 1), cf * CFrame.new(0, y + hgt, 0), col, Enum.Material.Neon))
			y += hgt
		end
		cylUp(m, "Spire", y, y + 40, 1.4, cf, col, Enum.Material.Neon)
		bigLabels(m, cf, 100, 20, 18, "B3", col)
		return y + 40
	end
	function Top.harbour(m, cf, st, col)
		Kit.box(m, "Base", Vector3.new(W, 4, W), cf * CFrame.new(0, 18, 0), st.trim, Enum.Material.Concrete)
		cylUp(m, "Tower", 20, 112, 16, cf, Color3.fromRGB(240, 240, 236), Enum.Material.SmoothPlastic)
		for y = 34, 100, 22 do
			Kit.ghost(cylUp(m, "RedBand", y, y + 9, 16.3, cf, Color3.fromRGB(200, 40, 40), Enum.Material.SmoothPlastic))
		end
		cylUp(m, "Gallery", 112, 114, 20, cf, C.dark, Enum.Material.Metal)
		Kit.ghost(cylUp(m, "LampRoom", 114, 126, 10, cf, col, Enum.Material.Glass)).Transparency = 0.3
		Kit.ghost(Kit.ball(m, "Lamp", 8, (cf * CFrame.new(0, 120, 0)).Position, Color3.fromRGB(255, 250, 210), Enum.Material.Neon))
		cylUp(m, "Cap", 126, 132, 11, cf, Color3.fromRGB(200, 40, 40), Enum.Material.SmoothPlastic)
		bigLabels(m, cf, 70, 18, 16.5, "B4", col)
		return 132
	end
	function Top.forensics(m, cf, st, col)
		B.body(Kit, m, cf, 42, 42, 16, 104, st, col)
		local lens = Kit.cyl(m, "Lens", 3, 22, cf * CFrame.new(0, 132, 0) * CFrame.Angles(math.rad(90), 0, 0), Color3.fromRGB(190, 230, 240), Enum.Material.Glass)
		lens.Transparency = 0.35
		Kit.ghost(Kit.cyl(m, "LensRim", 2, 23.5, cf * CFrame.new(0, 132, 0) * CFrame.Angles(math.rad(90), 0, 0), col, Enum.Material.Neon))
		Kit.box(m, "LensStand", Vector3.new(4, 10, 4), cf * CFrame.new(0, 109, 0), st.trim, Enum.Material.Metal)
		bigLabels(m, cf, 90, 18, 21, "B5", col)
		return 155
	end
	function Top.factory(m, cf, st, col)
		B.body(Kit, m, cf, W, W, 16, 38, st, col)
		for i = -2, 2 do
			local wg = Kit.wedge(m, "Sawtooth", Vector3.new(W - 2, 8, 9), cf * CFrame.new(0, 44, i * 10), Color3.fromRGB(80, 84, 90), Enum.Material.Metal)
			Kit.ghost(wg)
		end
		cylUp(m, "Chimney", 40, 168, 7, cf * CFrame.new(14, 0, 14), st.wall, Enum.Material.Brick)
		for y = 70, 160, 30 do
			Kit.ghost(cylUp(m, "ChimneyBand", y, y + 1.5, 7.3, cf * CFrame.new(14, 0, 14), col, Enum.Material.Neon))
		end
		local top = Kit.box(m, "SmokeOut", Vector3.new(1, 1, 1), cf * CFrame.new(14, 169, 14), C.dark, nil, { Transparency = 1 })
		Kit.ghost(top)
		local smoke = Instance.new("ParticleEmitter")
		smoke.Rate = 6
		smoke.Lifetime = NumberRange.new(6, 9)
		smoke.Speed = NumberRange.new(6, 9)
		smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 20) })
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
		smoke.Color = ColorSequence.new(Color3.fromRGB(120, 120, 124))
		smoke.EmissionDirection = Enum.NormalId.Top
		smoke.Parent = top
		bigLabels(m, cf * CFrame.new(-8, 0, 0), 30, 16, 26, "B6", col)
		return 169
	end
	function Top.crypto(m, cf, st, col)
		local y = 16
		for i = 1, 12 do
			local rot = cf * CFrame.Angles(0, math.rad(7.5 * i), 0)
			Kit.box(m, "Twist" .. i, Vector3.new(40, 12, 40), rot * CFrame.new(0, y + 6, 0), i % 2 == 0 and st.wall or st.glass, i % 2 == 0 and st.wmat or Enum.Material.Glass)
			Kit.ghost(Kit.box(m, "TwistGlow", Vector3.new(40.6, 0.5, 40.6), rot * CFrame.new(0, y + 12, 0), col, Enum.Material.Neon))
			y += 12
		end
		cylUp(m, "Spire", y, y + 30, 1.6, cf, col, Enum.Material.Neon)
		bigLabels(m, cf * CFrame.Angles(0, math.rad(90), 0), 130, 18, 26, "B7", col)
		return y + 30
	end
	function Top.vault(m, cf, st, col)
		B.body(Kit, m, cf, W, W, 16, 96, st, col)
		Kit.box(m, "Crown", Vector3.new(W - 10, 10, W - 10), cf * CFrame.new(0, 103, 0), st.trim, Enum.Material.Metal)
		Kit.box(m, "Crown2", Vector3.new(W - 24, 10, W - 24), cf * CFrame.new(0, 113, 0), st.wall, st.wmat)
		local door = Kit.cyl(m, "VaultDoor", 1.2, 13, cf * CFrame.new(0, 56, -W / 2 - 0.8) * CFrame.Angles(math.rad(90), 0, 0), Color3.fromRGB(170, 170, 176), Enum.Material.DiamondPlate)
		Kit.ghost(door)
		Kit.ghost(Kit.cyl(m, "VaultRing", 1, 14.2, cf * CFrame.new(0, 56, -W / 2 - 0.6) * CFrame.Angles(math.rad(90), 0, 0), col, Enum.Material.Neon))
		for i = 0, 2 do
			Kit.ghost(Kit.box(m, "Spoke", Vector3.new(16, 1, 0.6), cf * CFrame.new(0, 56, -W / 2 - 1.5 - i * 0.05) * CFrame.Angles(0, 0, math.rad(60 * i)), C.dark, Enum.Material.Metal))
		end
		bigLabels(m, cf, 84, 18, 26, "B8", col)
		return 118
	end

	for i, d in L.Districts do
		local pos, face = L.slot(d, 6)
		local cf = CFrame.lookAt(pos, pos + face)
		local st = Kit.Style[d.key]
		local m = Kit.model(S, string.format("B%d %s", i, d.boss))
		m:SetAttribute("Boss", i)
		m:SetAttribute("District", d.key)
		B.shell(Kit, m, cf, W, W, 16, st)
		-- The lobby ceiling sits 0.05 below the tower body, so only it is seen from inside.
		Kit.box(m, "GroundRoof", Vector3.new(W - 0.2, 1, W - 0.2), cf * CFrame.new(0, 16.45, 0), st.wall, st.wmat)
		local top = Top[d.key](m, cf, st, d.color)
		-- Over the ground floor's roof edge, above the door.
		local front = Kit.box(m, "FrontSign", Vector3.new(30, 9, 0.6), cf * CFrame.new(0, 21.5, -W / 2 - 1.2), Kit.C.navy, Enum.Material.SmoothPlastic)
		B.numberSign(front, Enum.NormalId.Front, "B" .. i, "BOSS: " .. d.boss, d.color)
		B.doorSign(Kit, m, cf, W, "BOSS " .. i, string.format("%s\nNeeds Levels %d-%d  |  Week %d: %s\n%s", d.boss, d.first, d.first + 4, L.BossWeek[d.key], L.Weeks[L.BossWeek[d.key]], d.name), d.color)
		Kit.box(m, "Path", Vector3.new(10, 0.1, L.FRONT_SETBACK), cf * CFrame.new(0, 0.05, -W / 2 - L.FRONT_SETBACK / 2), Kit.C.walk:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Concrete)
		B.beacon(Kit, m, pos + Vector3.new(0, top + 2, 0), d.color, "B" .. i)
		task.wait()
	end

	-- Apex Tower on its island, door facing the boulevard to the south.
	local core = L.Core
	local cf = CFrame.lookAt(L.Apex, L.Apex + Vector3.new(0, 0, 1))
	local st = Kit.Style.core
	local m = Kit.model(S, "F Apex Tower")
	m:SetAttribute("Final", true)
	B.shell(Kit, m, cf, 56, 56, 16, st)
	local y = 16
	for i, t in { { 56, 124 }, { 46, 100 }, { 36, 90 }, { 26, 60 } } do
		local s, hgt = t[1], t[2]
		B.body(Kit, m, cf, s, s, y, y + hgt, st, core.color)
		y += hgt + 2
	end
	Kit.cyl(m, "Spire", 60, 2.5, cf * CFrame.new(0, y + 30, 0), core.color, Enum.Material.Neon)
	Kit.ghost(Kit.ball(m, "SpireTip", 6, (cf * CFrame.new(0, y + 61, 0)).Position, Color3.fromRGB(255, 255, 255), Enum.Material.Neon))
	bigLabels(m, cf, 300, 26, 18, "APEX", core.color)
	local front = Kit.box(m, "FrontSign", Vector3.new(40, 10, 0.6), cf * CFrame.new(0, 22, -28.6), Kit.C.navy, Enum.Material.SmoothPlastic)
	B.numberSign(front, Enum.NormalId.Front, "F", "APEX TOWER - FINAL BOSS", core.color)
	B.doorSign(Kit, m, cf, 56, "FINAL BOSS", "Apex Tower\nNeeds all 8 district bosses\nThe Core", core.color)
	B.beacon(Kit, m, L.Apex + Vector3.new(0, y + 64, 0), core.color, "F")
	return "towers ok, apex top " .. (y + 64)
end
