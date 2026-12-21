-- Stage: the elevated metro line. A deck on pillars running a rounded square just outside the ring
-- roads (Layout.Rail), with neon rails and side strips; the Life client script runs trains on it.
-- Neighbouring deck pieces overlap to close the gaps on the bends, so every other piece sits
-- 0.06 higher and no two faces lie flush. Pillars stand only under the straights.
return function(Kit, L)
	local S = Kit.stage("Rail")
	local R = L.Rail
	local pts = L.railPoints()
	local DECK = Color3.fromRGB(44, 46, 56)
	local CYAN, PINK = Color3.fromRGB(0, 230, 255), Color3.fromRGB(255, 40, 200)
	local deck = Kit.model(Kit.model(S, "Line"), "Deck") -- one unit, so its own overlaps are not flagged
	for i, a in pts do
		local b = pts[i % #pts + 1]
		local len = (b - a).Magnitude + 1
		local lift = (i % 2) * 0.06
		local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, lift, 0)
		Kit.box(deck, "Deck", Vector3.new(R.width, 2, len), cf * CFrame.new(0, -1, 0), DECK, Enum.Material.Concrete)
		for _, x in { -2.5, 2.5 } do
			Kit.ghost(Kit.box(deck, "Rail", Vector3.new(0.4, 0.3, len), cf * CFrame.new(x, 0.15, 0), CYAN, Enum.Material.Neon))
		end
		for _, x in { -1, 1 } do
			Kit.ghost(Kit.box(deck, "Strip", Vector3.new(0.2, 0.4, len), cf * CFrame.new(x * (R.width / 2 + 0.1), -1, 0), PINK, Enum.Material.Neon))
		end
	end
	-- Pillars every 80 studs along each straight (the bends hang between the end pillars), from the
	-- ground to the deck's underside, set 2.5 studs in from the deck's centre line so the west ones
	-- stand clear of the harbour seawall.
	local c = R.half - R.radius
	local q = R.half - 2.5
	local pillars = Kit.model(S, "Pillars")
	local h = R.deck - 2
	for s = -c + 40, c - 40, 80 do
		for _, p in { Vector3.new(s, 0, -q), Vector3.new(s, 0, q), Vector3.new(-q, 0, s), Vector3.new(q, 0, s) } do
			Kit.cyl(pillars, "Pillar", h, 1.8, CFrame.new(p.X, h / 2, p.Z), DECK, Enum.Material.Concrete)
			Kit.ghost(Kit.cyl(pillars, "Band", 0.6, 1.9, CFrame.new(p.X, R.deck - 4, p.Z), CYAN, Enum.Material.Neon))
		end
	end
	-- A sign under the deck where it crosses the spawn plaza, facing the spawn (south, +z).
	local sign = Kit.box(S, "MetroSign", Vector3.new(30, 4, 0.6), CFrame.new(0, R.deck - 4.1, R.half + 1), Color3.fromRGB(14, 12, 28))
	Kit.label2(sign, Enum.NormalId.Back, "CYBER METRO", "Line 1  |  circle line around the city", CYAN, 0.6, { pps = 24, maxDistance = 600 })
end
