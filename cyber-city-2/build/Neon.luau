-- Stage: cyberpunk flair, run last. Night lighting, lit windows, neon kerbs, recoloured lamps,
-- holo billboards on the skyline fillers, steam vents and district holograms over the plazas.
-- Every brand on a billboard is invented for the game.
return function(Kit, L)
	local S = Kit.stage("Neon")
	local city = workspace.City
	local rng = Random.new(2077)
	local CYAN = Color3.fromRGB(0, 230, 255)
	local MAGENTA = Color3.fromRGB(255, 40, 200)

	-- District colour at a ground point (nil outside the districts).
	local function districtAt(x, z)
		for _, d in L.Districts do
			if math.abs(x - d.cx) <= L.HALF and math.abs(z - d.cz) <= L.HALF then return d end
		end
		if math.abs(x) <= L.HALF and math.abs(z) <= L.HALF then return L.Core end
		return nil
	end

	-- 1. Night lighting. Signs use LightInfluence 0, so they stay readable.
	local Lighting = game:GetService("Lighting")
	Lighting.ClockTime = 21.6
	Lighting.Brightness = 1.4
	Lighting.Ambient = Color3.fromRGB(70, 60, 96)
	Lighting.OutdoorAmbient = Color3.fromRGB(96, 84, 140)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GeographicLatitude = 35
	local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
	atm.Density = 0.3
	atm.Offset = 0.2
	atm.Color = Color3.fromRGB(120, 70, 170)
	atm.Decay = Color3.fromRGB(40, 20, 80)
	atm.Glare = 0.3
	atm.Haze = 1.4
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect", Lighting)
	bloom.Intensity = 0.9
	bloom.Size = 32
	bloom.Threshold = 0.95
	local cc = Lighting:FindFirstChild("CyberGrade") or Instance.new("ColorCorrectionEffect")
	cc.Name = "CyberGrade"
	cc.TintColor = Color3.fromRGB(235, 225, 255)
	cc.Contrast = 0.12
	cc.Saturation = 0.15
	cc.Brightness = 0.02
	cc.Parent = Lighting
	local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if dof then dof.Enabled = false end
	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	if rays then rays.Enabled = false end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		sky.StarCount = 4000
		sky.CelestialBodiesShown = true
	end

	-- 2. Lit windows: about four in ten window bands glow. The band's built colour is kept in an
	--    attribute, so running this stage again gives the same result.
	for i, b in city:GetDescendants() do
		if b:IsA("BasePart") and b.Name == "Band" then
			local base = b:GetAttribute("BaseColor") or b.Color
			b:SetAttribute("BaseColor", base)
			if rng:NextNumber() < 0.42 then
				local warm = rng:NextNumber() < 0.5
				b.Material = Enum.Material.Neon
				b.Color = (warm and Color3.fromRGB(150, 110, 70) or Color3.fromRGB(70, 110, 160)):Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.35))
				b.Transparency = 0.15
			else
				b.Material = Enum.Material.Glass
				b.Color = base:Lerp(Color3.fromRGB(10, 10, 20), 0.5)
				b.Transparency = 0
			end
		end
		if i % 2000 == 0 then task.wait() end
	end

	-- 3. Neon kerbs along the long edges of every road segment.
	local kerbs = Kit.model(S, "Kerbs")
	for _, r in city.Streets.Roads:GetDescendants() do
		if r:IsA("BasePart") and r.Name == "Road" then
			local alongX = r.Size.X > r.Size.Z
			local len = alongX and r.Size.X or r.Size.Z
			local wid = alongX and r.Size.Z or r.Size.X
			local d = districtAt(r.Position.X, r.Position.Z)
			local color = (wid >= 28 or not d) and CYAN or d.color
			if wid >= 40 then color = MAGENTA end
			for _, side in { -1, 1 } do
				local off = side * (wid / 2 - 0.4)
				local pos = r.Position + (alongX and Vector3.new(0, 0.12, off) or Vector3.new(off, 0.12, 0))
				local size = alongX and Vector3.new(len - 1, 0.05, 0.35) or Vector3.new(0.35, 0.05, len - 1)
				Kit.ghost(Kit.box(kerbs, "Kerb", size, CFrame.new(pos), color, Enum.Material.Neon))
			end
		end
	end
	task.wait()

	-- 4. Lamps alternate cyan and magenta.
	local n = 0
	for _, lamp in city.Streets.Lamps:GetChildren() do
		n += 1
		local head = lamp:FindFirstChild("Head")
		if head then
			local c = n % 2 == 0 and CYAN or MAGENTA
			head.Color = c
			local light = head:FindFirstChildOfClass("PointLight")
			if light then
				light.Color = c
				light.Brightness = 2
				light.Range = 32
			end
		end
	end

	-- 5. Holo billboards on the skyline fillers: one on the face toward the high street (high up,
	--    above the level buildings) and one toward the arterial (lower down). Invented brands only.
	local ads = {
		{ "ZER0DAY", "energy drink" }, { "KERNEL NOODLES", "open 24/7" }, { "GHOSTNET", "private by design" },
		{ "SUDO SUSHI", "root-level flavour" }, { "BYTE BANK", "we hash your cash" }, { "NULL CAFE", "nothing on the menu" },
		{ "SYNTHWAVE FM", "101.1 all night" }, { "ROOT GYM", "lift your privileges" }, { "PACKET PIZZA", "delivered in 64 ms" },
		{ "CHROME JAW", "cyber dental" }, { "NEON NOMAD", "rideshare drones" }, { "HEXWEAR", "threads in base 16" },
		{ "LAMBDA LOUNGE", "functional drinks" }, { "QUBIT QUICK", "fix it or not, both" }, { "PIXEL POD", "sleep capsules" },
		{ "STACK SMASH", "arcade + bar" }, { "CIPHER SPA", "decrypt your stress" }, { "TCP TACOS", "three-way handshake" },
	}
	local function holo(parent, cf: CFrame, w, h, ad, color)
		local p = Kit.box(parent, "Holo", Vector3.new(w, h, 0.3), cf, color:Lerp(Color3.new(0, 0, 0), 0.75), Enum.Material.Glass, { Transparency = 0.35 })
		Kit.ghost(p)
		Kit.ghost(Kit.box(parent, "HoloFrame", Vector3.new(w + 0.6, 0.4, 0.4), cf * CFrame.new(0, h / 2 + 0.2, 0), color, Enum.Material.Neon))
		Kit.ghost(Kit.box(parent, "HoloFrame", Vector3.new(w + 0.6, 0.4, 0.4), cf * CFrame.new(0, -h / 2 - 0.2, 0), color, Enum.Material.Neon))
		local g = Kit.label2(p, Enum.NormalId.Front, ad[1], ad[2], color:Lerp(Color3.new(1, 1, 1), 0.25), 0.66, { pps = 10, maxDistance = 3000, smallColor = Color3.fromRGB(230, 230, 255) })
		g.Brightness = 2.4
		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.5), CYAN)
		grad.Parent = g:FindFirstChild("Text")
		p:SetAttribute("Holo", true)
		return p
	end
	local boards = Kit.model(S, "Billboards")
	local ai = 0
	for _, d in L.Districts do
		local dm = city.Buildings:FindFirstChild(d.name)
		for _, filler in dm:GetChildren() do
			if filler.Name == "Filler" then
				local body = filler:FindFirstChild("Body")
				local upper = body and body:FindFirstChild("Upper")
				if upper then
					local top = upper.Position.Y + upper.Size.Y / 2
					local half = upper.Size.Z / 2
					local towardStreet = upper.Position.Z < d.cz and 1 or -1 -- +1: street is to the south
					local x, z = upper.Position.X, upper.Position.Z
					ai += 1
					local ad = ads[(ai - 1) % #ads + 1]
					local color = ai % 3 == 0 and MAGENTA or (ai % 3 == 1 and CYAN or d.color)
					if top > 72 then
						local y = top - 14
						local pos = Vector3.new(x, y, z + towardStreet * (half + 0.8))
						holo(boards, CFrame.lookAt(pos, pos + Vector3.new(0, 0, towardStreet)), 30, 14, ad, color)
					end
					-- Toward the arterial behind the filler.
					local ad2 = ads[(ai + 6) % #ads + 1]
					local pos2 = Vector3.new(x, math.min(top - 8, 30), z - towardStreet * (half + 0.8))
					holo(boards, CFrame.lookAt(pos2, pos2 + Vector3.new(0, 0, -towardStreet)), 24, 11, ad2, ai % 2 == 0 and MAGENTA or CYAN)
				end
			end
		end
		task.wait()
	end

	-- 6. Steam vents on the local streets.
	local vents = Kit.model(S, "SteamVents")
	local vi = 0
	for _, r in city.Streets.Roads:GetDescendants() do
		if r:IsA("BasePart") and r.Name == "Road" and math.min(r.Size.X, r.Size.Z) == L.LOCAL_ROAD then
			vi += 1
			if vi % 2 == 0 then
				local alongX = r.Size.X > r.Size.Z
				local off = (rng:NextNumber() - 0.5) * (math.max(r.Size.X, r.Size.Z) - 20)
				local side = rng:NextNumber() < 0.5 and -3.5 or 3.5
				local pos = r.Position + (alongX and Vector3.new(off, 0.12, side) or Vector3.new(side, 0.12, off))
				local cover = Kit.cyl(vents, "Manhole", 0.06, 1.6, CFrame.new(pos), Color3.fromRGB(50, 52, 58), Enum.Material.DiamondPlate)
				Kit.ghost(cover)
				local steam = Instance.new("ParticleEmitter")
				steam.Rate = 8
				steam.Lifetime = NumberRange.new(2.5, 4)
				steam.Speed = NumberRange.new(3, 5)
				steam.SpreadAngle = Vector2.new(12, 12)
				steam.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 7) })
				steam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
				steam.Color = ColorSequence.new(Color3.fromRGB(200, 190, 230))
				steam.LightEmission = 0.2
				steam.EmissionDirection = Enum.NormalId.Right -- the cylinder's axis points up
				steam.Parent = cover
			end
		end
	end

	-- 7. A floating hologram ring with the district name above each plaza totem.
	local holos = Kit.model(S, "PlazaHolograms")
	for _, d in L.Districts do
		local pos, face = L.slot(d, 7)
		local cf = CFrame.lookAt(pos, pos + face) * CFrame.new(26, 0, 4)
		Kit.ghost(Kit.cyl(holos, "HoloRing", 0.3, 7, cf * CFrame.new(0, 28, 0), d.color, Enum.Material.Neon, { Transparency = 0.3 }))
		Kit.ghost(Kit.cyl(holos, "HoloBeam", 5, 0.4, cf * CFrame.new(0, 25, 0), d.color, Enum.Material.Neon, { Transparency = 0.5 }))
		local panel = Kit.box(holos, "HoloName", Vector3.new(16, 4, 0.2), cf * CFrame.new(0, 32, 0), d.color, Enum.Material.Glass, { Transparency = 0.6 })
		Kit.ghost(panel)
		for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
			Kit.label(panel, f, string.upper(d.name), { color = d.color:Lerp(Color3.new(1, 1, 1), 0.4), pps = 20, maxDistance = 1200, brightness = 2.4 })
		end
	end
	return string.format("neon ok: %d billboards, %d kerbs", #boards:GetChildren(), #kerbs:GetChildren())
end
