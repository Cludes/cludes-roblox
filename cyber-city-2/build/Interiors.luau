-- Stage: interiors. Every level building and boss tower gets two props in its front corners that
-- fit its district (shelves in Old Town, server racks in Crypto Heights, crates in the Harbour...),
-- plus decor that cannot be bumped into: a neon cove strip under the ceiling, a warm light in the
-- district colour, a rug and a status screen over the door. Run after Stations (props keep clear
-- of every desk and clue) and before Neon.
return function(Kit, L)
	local S = Kit.stage("Interiors")
	local C = Kit.C
	local WOOD = Color3.fromRGB(92, 62, 40)
	local STEEL = Color3.fromRGB(60, 64, 74)
	local DARK = C.dark

	-- Each prop: (model, base, accent). base stands on the floor, its -Z facing into the room.
	local Props = {}
	function Props.plant(m, b, accent)
		Kit.cyl(m, "Pot", 2.2, 1.2, b * CFrame.new(0, 1.1, 0), DARK, Enum.Material.SmoothPlastic)
		Kit.ghost(Kit.cyl(m, "PotRim", 0.15, 1.3, b * CFrame.new(0, 2.25, 0), accent, Enum.Material.Neon))
		Kit.ghost(Kit.ball(m, "Leaves", 3.4, (b * CFrame.new(0, 3.7, 0)).Position, Color3.fromRGB(40, 120, 70), Enum.Material.Grass))
	end
	function Props.vending(m, b, accent)
		local body = Kit.box(m, "Vending", Vector3.new(3.6, 4.4, 2.6), b * CFrame.new(0, 2.2, 0), Color3.fromRGB(20, 22, 30), Enum.Material.Metal)
		local front = Kit.ghost(Kit.box(m, "VendingGlass", Vector3.new(3, 3.4, 0.1), b * CFrame.new(-0.1, 2.5, -1.35), accent, Enum.Material.Neon, { Transparency = 0.35 }))
		Kit.label(front, Enum.NormalId.Front, "NEON\nCOLA", { color = Color3.new(1, 1, 1), pps = 30 })
		Kit.light(body, accent, 10, 0.8)
	end
	function Props.shelf(m, b, accent)
		Kit.box(m, "Bookshelf", Vector3.new(5, 4.4, 1.6), b * CFrame.new(0, 2.2, 0), WOOD, Enum.Material.Wood)
		Kit.ghost(Kit.box(m, "ShelfGlow", Vector3.new(5, 0.12, 0.05), b * CFrame.new(0, 4.32, -0.83), accent, Enum.Material.Neon))
		local spines = { Color3.fromRGB(160, 40, 40), Color3.fromRGB(40, 90, 160), Color3.fromRGB(200, 160, 60), Color3.fromRGB(60, 130, 80), accent }
		for row = 0, 2 do
			for i = 0, 6 do
				local h = 0.9 + ((row * 7 + i) % 3) * 0.15
				Kit.ghost(Kit.box(m, "Book", Vector3.new(0.5, h, 0.2), b * CFrame.new(-1.8 + i * 0.6, 0.55 + row * 1.2 + h / 2, -0.85), spines[(row + i) % #spines + 1], Enum.Material.SmoothPlastic))
			end
		end
	end
	function Props.arcade(m, b, accent)
		Kit.box(m, "Arcade", Vector3.new(3, 4.6, 2.6), b * CFrame.new(0, 2.3, 0), Color3.fromRGB(30, 16, 50), Enum.Material.SmoothPlastic)
		local screen = Kit.ghost(Kit.box(m, "ArcadeScreen", Vector3.new(2.4, 1.8, 0.1), b * CFrame.new(0, 3.2, -1.35) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(10, 10, 20), Enum.Material.Neon))
		Kit.label(screen, Enum.NormalId.Front, "INSERT\nCOIN", { color = accent, pps = 40 })
		Kit.ghost(Kit.box(m, "Marquee", Vector3.new(3, 0.6, 0.1), b * CFrame.new(0, 4.35, -1.35), accent, Enum.Material.Neon))
	end
	function Props.rack(m, b, accent)
		for _, x in { -1.6, 1.6 } do
			Kit.box(m, "ServerRack", Vector3.new(2.8, 4.4, 2.6), b * CFrame.new(x, 2.2, 0), Color3.fromRGB(14, 15, 20), Enum.Material.Metal)
			Kit.ghost(Kit.box(m, "RackEdge", Vector3.new(0.12, 4.2, 0.05), b * CFrame.new(x + 1.3, 2.2, -1.33), accent, Enum.Material.Neon))
			for row = 0, 7 do
				local lit = (row + (x > 0 and 1 or 0)) % 3 ~= 0
				Kit.ghost(Kit.box(m, "LED", Vector3.new(0.25, 0.12, 0.05), b * CFrame.new(x - 0.9, 0.7 + row * 0.45, -1.33), lit and accent or Color3.fromRGB(60, 255, 120), Enum.Material.Neon))
				Kit.ghost(Kit.box(m, "Vent", Vector3.new(1.6, 0.08, 0.05), b * CFrame.new(x + 0.3, 0.7 + row * 0.45, -1.33), Color3.fromRGB(40, 42, 50), Enum.Material.Metal))
			end
		end
	end
	function Props.crates(m, b, accent)
		Kit.box(m, "Crate", Vector3.new(3, 3, 3), b * CFrame.new(-1.2, 1.5, 0.2), WOOD, Enum.Material.WoodPlanks)
		Kit.box(m, "Crate", Vector3.new(2.4, 2.4, 2.4), b * CFrame.new(1.9, 1.2, 0.4) * CFrame.Angles(0, math.rad(15), 0), WOOD, Enum.Material.WoodPlanks)
		local tag = Kit.ghost(Kit.box(m, "CrateTag", Vector3.new(2, 0.8, 0.05), b * CFrame.new(-1.2, 1.8, -1.33), accent, Enum.Material.Neon))
		Kit.label(tag, Enum.NormalId.Front, "FRAGILE", { color = Color3.new(0, 0, 0), pps = 40 })
	end
	function Props.barrels(m, b, accent)
		for _, x in { -1.3, 1.3 } do
			Kit.cyl(m, "Barrel", 3.2, 1.1, b * CFrame.new(x, 1.6, 0), Color3.fromRGB(150, 60, 30), Enum.Material.Metal)
			Kit.ghost(Kit.cyl(m, "Hazard", 0.3, 1.15, b * CFrame.new(x, 2.2, 0), accent, Enum.Material.Neon))
		end
	end
	function Props.bench(m, b, accent)
		Kit.box(m, "LabBench", Vector3.new(5, 2.6, 2.4), b * CFrame.new(0, 1.3, 0), Color3.fromRGB(220, 225, 230), Enum.Material.SmoothPlastic)
		Kit.ghost(Kit.box(m, "Microscope", Vector3.new(0.6, 1.4, 0.6), b * CFrame.new(-1.2, 3.3, 0), STEEL, Enum.Material.Metal))
		Kit.ghost(Kit.box(m, "SampleLight", Vector3.new(1.4, 0.1, 1), b * CFrame.new(1, 2.65, 0), accent, Enum.Material.Neon))
	end
	function Props.evidence(m, b, accent)
		Kit.box(m, "EvidenceBoard", Vector3.new(5, 3.6, 0.4), b * CFrame.new(0, 2.8, 0.6), Color3.fromRGB(150, 110, 70), Enum.Material.Fabric)
		Kit.box(m, "BoardLeg", Vector3.new(0.3, 1, 0.3), b * CFrame.new(-2, 0.5, 0.6), STEEL, Enum.Material.Metal)
		Kit.box(m, "BoardLeg", Vector3.new(0.3, 1, 0.3), b * CFrame.new(2, 0.5, 0.6), STEEL, Enum.Material.Metal)
		for i = 0, 4 do
			Kit.ghost(Kit.box(m, "Photo", Vector3.new(0.8, 0.9, 0.05), b * CFrame.new(-1.8 + i * 0.9, 2.6 + (i % 2) * 0.9, 0.37), Color3.fromRGB(235, 235, 225), Enum.Material.SmoothPlastic))
		end
		Kit.ghost(Kit.box(m, "RedString", Vector3.new(3.8, 0.06, 0.05), b * CFrame.new(0, 3.05, 0.34) * CFrame.Angles(0, 0, math.rad(12)), Color3.fromRGB(220, 30, 30), Enum.Material.Neon))
		Kit.ghost(Kit.box(m, "RedString", Vector3.new(3.8, 0.06, 0.05), b * CFrame.new(0, 3.05, 0.29) * CFrame.Angles(0, 0, math.rad(-12)), accent, Enum.Material.Neon))
	end
	function Props.safe(m, b, accent)
		Kit.box(m, "DepositBoxes", Vector3.new(5, 4.4, 1.6), b * CFrame.new(0, 2.2, 0), STEEL, Enum.Material.DiamondPlate)
		for row = 0, 3 do
			for col = 0, 4 do
				Kit.ghost(Kit.box(m, "BoxDoor", Vector3.new(0.85, 0.85, 0.05), b * CFrame.new(-1.9 + col * 0.95, 0.75 + row * 1, -0.83), Color3.fromRGB(200, 170, 70), Enum.Material.Metal))
			end
		end
		Kit.ghost(Kit.box(m, "SafeTrim", Vector3.new(5.1, 0.15, 0.1), b * CFrame.new(0, 4.35, -0.83), accent, Enum.Material.Neon))
	end

	local Theme = {
		downtown = { "plant", "vending" }, oldtown = { "shelf", "plant" }, web = { "arcade", "vending" },
		harbour = { "crates", "barrels" }, forensics = { "bench", "evidence" }, factory = { "barrels", "crates" },
		crypto = { "rack", "rack" }, vault = { "safe", "plant" },
	}

	local function dress(name: string, cf: CFrame, w: number, title: string, d)
		local m = Kit.model(S, name)
		local accent = d.color
		local half = w / 2 - 1 -- inner wall faces
		local theme = Theme[d.key]
		for i, x in { -(half - 5.5), half - 5.5 } do
			local base = cf * CFrame.new(x, 0.3, -(half - 4)) * CFrame.Angles(0, math.pi, 0)
			Props[theme[i]](m, base, accent)
		end
		-- Neon cove strip just under the ceiling, on all four walls.
		local y = 15.3
		Kit.ghost(Kit.box(m, "Cove", Vector3.new(0.2, 0.25, 2 * half), cf * CFrame.new(-(half - 0.15), y, 0), accent, Enum.Material.Neon))
		Kit.ghost(Kit.box(m, "Cove", Vector3.new(0.2, 0.25, 2 * half), cf * CFrame.new(half - 0.15, y, 0), accent, Enum.Material.Neon))
		-- The front and back strips stop short of the side strips, so the corners do not overlap.
		Kit.ghost(Kit.box(m, "Cove", Vector3.new(2 * half - 0.6, 0.25, 0.2), cf * CFrame.new(0, y, half - 0.15), accent, Enum.Material.Neon))
		Kit.ghost(Kit.box(m, "Cove", Vector3.new(2 * half - 0.6, 0.25, 0.2), cf * CFrame.new(0, y, -(half - 0.15)), accent, Enum.Material.Neon))
		-- Neon skirting at floor level (split at the doorway), so a dark room still reads at night
		-- on every graphics setting, including ones that switch local lights off.
		local sy = 0.65
		Kit.ghost(Kit.box(m, "Skirting", Vector3.new(0.15, 0.2, 2 * half), cf * CFrame.new(-(half - 0.1), sy, 0), accent, Enum.Material.Neon))
		Kit.ghost(Kit.box(m, "Skirting", Vector3.new(0.15, 0.2, 2 * half), cf * CFrame.new(half - 0.1, sy, 0), accent, Enum.Material.Neon))
		Kit.ghost(Kit.box(m, "Skirting", Vector3.new(2 * half - 0.4, 0.2, 0.15), cf * CFrame.new(0, sy, half - 0.1), accent, Enum.Material.Neon))
		for _, sx in { -1, 1 } do
			Kit.ghost(Kit.box(m, "Skirting", Vector3.new(half - 5.4, 0.2, 0.15), cf * CFrame.new(sx * (5 + (half - 5.4) / 2), sy, -(half - 0.1)), accent, Enum.Material.Neon))
		end
		-- A warm light in the district colour, a rug and a status screen over the door.
		local glow = Kit.ghost(Kit.box(m, "Glow", Vector3.new(1, 0.2, 1), cf * CFrame.new(0, 14.5, 6), accent, Enum.Material.SmoothPlastic, { Transparency = 1 }))
		Kit.light(glow, accent:Lerp(Color3.fromRGB(255, 220, 180), 0.5), 34, 1.1)
		Kit.ghost(Kit.box(m, "Rug", Vector3.new(12, 0.05, 7), cf * CFrame.new(0, 0.33, 0), accent:Lerp(Color3.new(0, 0, 0), 0.65), Enum.Material.Fabric))
		local screen = Kit.ghost(Kit.box(m, "StatusScreen", Vector3.new(9, 2.4, 0.1), cf * CFrame.new(0, 13.3, -(half - 0.1)), Color3.fromRGB(6, 10, 16), Enum.Material.SmoothPlastic))
		Kit.label(screen, Enum.NormalId.Back, string.upper(title) .. "  //  " .. string.upper(d.name) .. "  //  SYSTEMS ONLINE", { color = accent, pps = 30, font = Enum.Font.Code })
	end

	local W = L.FOOTPRINT
	for _, d in L.Districts do
		for slot = 1, 5 do
			local n = d.first + slot - 1
			local p, f = L.slot(d, slot)
			dress(string.format("I%02d %s", n, L.Levels[n].title), CFrame.lookAt(p, p + f), W, L.Levels[n].title, d)
		end
		local p, f = L.slot(d, 6)
		dress("IB " .. d.boss, CFrame.lookAt(p, p + f), W, d.boss, d)
		task.wait()
	end
	return string.format("interiors ok: %d rooms", #S:GetChildren())
end
