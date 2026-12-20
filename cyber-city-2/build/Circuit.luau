-- Stage: Cyber Circuit, the race track east of the Vault District (Layout.Circuit). Asphalt laid in
-- short segments along the centre line, neon edges, a start/finish gate, the best-laps board
-- (its text is written by the server's Race module), car pads in the infield, a grandstand and
-- floodlights.
return function(Kit, L)
	local S = Kit.stage("Circuit")
	local c = L.Circuit
	local CYAN, PINK = Color3.fromRGB(0, 230, 255), Color3.fromRGB(255, 40, 200)
	local len = L.circuitLength()
	local SEG = 12
	local n = math.ceil(len / SEG)

	local track = Kit.model(S, "Track")
	local edges = Kit.model(S, "Edges")
	for i = 0, n - 1 do
		local s0, s1 = i * len / n, (i + 1) * len / n
		local p0 = L.circuitAt(s0)
		local p1 = L.circuitAt(s1)
		local mid = (p0 + p1) / 2
		local cf = CFrame.lookAt(mid, mid + (p1 - p0))
		local seg = (p1 - p0).Magnitude
		-- Segments overlap by 0.8 studs to close the gaps on bends; every other one sits 0.05 higher
		-- and 0.05 narrower each side, so overlapping faces never share a plane (no flicker).
		local odd = i % 2 == 1
		Kit.box(track, "Asphalt", Vector3.new(c.width - (odd and 0.1 or 0), 0.3, seg + 0.8), cf * CFrame.new(0, odd and 0.2 or 0.15, 0), Kit.C.asphalt, Enum.Material.Asphalt)
		local col = odd and PINK or CYAN
		for _, side in { -1, 1 } do
			Kit.ghost(Kit.box(edges, "Edge", Vector3.new(odd and 0.7 or 0.8, 0.15, seg + 0.8), cf * CFrame.new(side * (c.width / 2 + 0.4), odd and 0.12 or 0.08, 0), col, Enum.Material.Neon))
		end
	end

	-- Start/finish: a chequered strip across the track and a gate over it.
	local start, dir = L.circuitAt(0)
	local scf = CFrame.lookAt(start, start + dir)
	local gate = Kit.model(S, "StartGate")
	for k = 0, 9 do
		for row = 0, 1 do
			Kit.ghost(Kit.box(gate, "Chequer", Vector3.new(c.width / 10, 0.05, 1.5), scf * CFrame.new(-c.width / 2 + (k + 0.5) * c.width / 10, 0.38, (row - 0.5) * 1.5), (k + row) % 2 == 0 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), Enum.Material.SmoothPlastic))
		end
	end
	for _, side in { -1, 1 } do
		Kit.box(gate, "Pillar", Vector3.new(2, 22, 2), scf * CFrame.new(side * (c.width / 2 + 4), 11, 0), Color3.fromRGB(30, 30, 40), Enum.Material.Metal)
	end
	local beam = Kit.box(gate, "GateBeam", Vector3.new(c.width + 10.4, 5, 1.5), scf * CFrame.new(0, 24.5, 0), Color3.fromRGB(14, 12, 28), Enum.Material.SmoothPlastic)
	for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Kit.label2(beam, f, "CYBER CIRCUIT", "START / FINISH  |  laps are timed", CYAN, 0.62, { pps = 24, maxDistance = 900 })
	end
	Kit.ghost(Kit.box(gate, "GateGlow", Vector3.new(c.width + 8, 0.3, 1.6), scf * CFrame.new(0, 21.9, 0), PINK, Enum.Material.Neon))

	-- Best-laps board on the outside of the start straight, facing the track.
	local outside = scf * CFrame.new(-(c.width / 2 + 16), 0, 20)
	local boardCf = CFrame.lookAt(outside.Position + Vector3.new(0, 9, 0), outside.Position + Vector3.new(0, 9, 0) + scf.RightVector)
	local board = Kit.box(S, "LapBoard", Vector3.new(18, 12, 0.6), boardCf, Color3.fromRGB(10, 8, 22), Enum.Material.SmoothPlastic)
	Kit.label(board, Enum.NormalId.Front, "BEST LAPS THIS SERVER\n\nno laps yet", { color = CYAN, pps = 30, font = Enum.Font.GothamBold })
	for _, x in { -7, 7 } do
		Kit.box(S, "BoardPost", Vector3.new(0.8, 3, 0.8), boardCf * CFrame.new(x, -7.5, 0), Color3.fromRGB(40, 40, 50), Enum.Material.Metal)
	end

	-- Car pads in the infield beside the start straight (the server parks cars on them).
	local pads = Kit.model(S, "CarPads")
	for i = 0, 2 do
		local p = Vector3.new(c.cx - c.radius + 40 + i * 16, 0, c.cz)
		Kit.ghost(Kit.box(pads, "Pad", Vector3.new(10, 0.1, 16), CFrame.new(p + Vector3.new(0, 0.06, 0)), Color3.fromRGB(20, 20, 30), Enum.Material.SmoothPlastic))
		Kit.ghost(Kit.box(pads, "PadRim", Vector3.new(10.4, 0.12, 0.3), CFrame.new(p + Vector3.new(0, 0.08, -8)), CYAN, Enum.Material.Neon))
		Kit.ghost(Kit.box(pads, "PadRim", Vector3.new(10.4, 0.12, 0.3), CFrame.new(p + Vector3.new(0, 0.08, 8)), CYAN, Enum.Material.Neon))
	end

	-- A grandstand west of the start straight, and four floodlights round the outside.
	local stand = Kit.model(S, "Grandstand")
	local sx = c.cx - c.radius - c.width / 2 - 40
	for step = 0, 3 do
		Kit.box(stand, "Step", Vector3.new(6, 1.5 + step * 1.5, 120), CFrame.new(sx - step * 6, (1.5 + step * 1.5) / 2, c.cz - 40), Color3.fromRGB(60, 62, 74), Enum.Material.Concrete)
		Kit.ghost(Kit.box(stand, "StepGlow", Vector3.new(0.2, 0.15, 119.6), CFrame.new(sx - step * 6 + 3.05, 1.5 + step * 1.5 - 0.1, c.cz - 40), PINK, Enum.Material.Neon))
	end
	local lights = Kit.model(S, "Floodlights")
	for _, q in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local p = Vector3.new(c.cx + q[1] * (c.radius + 60), 0, c.cz + q[2] * (c.half + c.radius - 40))
		local fl = Kit.model(lights, "Floodlight")
		Kit.box(fl, "FloodPole", Vector3.new(1.4, 40, 1.4), CFrame.new(p + Vector3.new(0, 20, 0)), Color3.fromRGB(40, 40, 50), Enum.Material.Metal)
		local head = Kit.box(fl, "FloodHead", Vector3.new(6, 2, 3), CFrame.lookAt(p + Vector3.new(0, 40, 0), Vector3.new(c.cx, 0, c.cz)), Color3.fromRGB(240, 240, 255), Enum.Material.Neon)
		Kit.light(head, Color3.fromRGB(220, 230, 255), 60, 1.5)
	end
	return string.format("circuit ok: %d segments, %.0f studs", n, len)
end
