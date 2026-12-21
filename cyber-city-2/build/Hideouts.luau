-- Stage: hideouts. A utility shed in every district park with its doorway on the side away from
-- the street, so only explorers find it, and a cave in a rocky ridge north of the North Ring Road.
-- Each holds a data cache (tagged CC2Cache, attribute Cache = key) that the server's Caches module
-- turns into a bonus find. Run after Plazas (the sheds stand on the park lawns) and before Neon.
return function(Kit, L)
	local S = Kit.stage("Hideouts")
	local CollectionService = game:GetService("CollectionService")
	local WALL, H = Color3.fromRGB(58, 60, 72), 9

	local function cache(parent, key: string, cf: CFrame, color: Color3)
		Kit.box(parent, "CachePedestal", Vector3.new(1.4, 2.4, 1.4), cf * CFrame.new(0, 1.2, 0), Color3.fromRGB(30, 30, 40), Enum.Material.Metal)
		local c = Kit.ghost(Kit.box(parent, "Cache", Vector3.new(1.4, 1.4, 1.4), cf * CFrame.new(0, 3.3, 0), color, Enum.Material.Neon))
		c:SetAttribute("Cache", key)
		CollectionService:AddTag(c, "CC2Cache")
		Kit.light(c, color, 14, 1.5)
		return c
	end

	-- Sheds: 8 wide, 7 deep, 9 high. Walls meet without overlapping (no shared faces).
	for _, d in L.Districts do
		local p, f = L.slot(d, 8)
		local base = CFrame.lookAt(p, p + f) * CFrame.new(-14, 0.1, 18) -- park back corner, lawn top
		local dm = Kit.model(S, d.name)
		local shed = Kit.model(dm, "Shed")
		local front = Kit.box(shed, "Wall", Vector3.new(8, H, 0.6), base * CFrame.new(0, H / 2, -3.2), WALL, Enum.Material.Concrete)
		Kit.label(front, Enum.NormalId.Front, "UTILITY\nNO ENTRY", { color = Color3.fromRGB(255, 220, 80), pps = 30, maxDistance = 120 })
		for _, sx in { -1, 1 } do
			Kit.box(shed, "Wall", Vector3.new(0.6, H, 5.8), base * CFrame.new(sx * 3.7, H / 2, 0), WALL, Enum.Material.Concrete)
			Kit.box(shed, "Wall", Vector3.new(2.5, H, 0.6), base * CFrame.new(sx * 2.75, H / 2, 3.2), WALL, Enum.Material.Concrete)
		end
		Kit.box(shed, "Lintel", Vector3.new(3, 2, 0.6), base * CFrame.new(0, H - 1, 3.2), WALL, Enum.Material.Concrete)
		Kit.box(shed, "Roof", Vector3.new(8.4, 0.5, 7.4), base * CFrame.new(0, H + 0.25, 0), Color3.fromRGB(36, 38, 46), Enum.Material.Metal)
		Kit.ghost(Kit.box(shed, "DoorGlow", Vector3.new(3.2, 0.15, 0.2), base * CFrame.new(0, H - 2.1, 3.6), d.color, Enum.Material.Neon))
		cache(shed, d.key, base * CFrame.new(0, 0, -0.8), d.color)
	end

	-- The cave: a ridge of rock with a tunnel into a crystal chamber.
	local terrain = workspace.Terrain
	local cz = -800
	for i = -4, 4 do
		terrain:FillBall(Vector3.new(i * 45, 0, cz + (i % 2) * 14), 46, Enum.Material.Rock)
	end
	terrain:FillBlock(CFrame.new(0, 6, cz + 36), Vector3.new(10, 12, 80), Enum.Material.Air) -- tunnel, south mouth
	terrain:FillBall(Vector3.new(0, 8, cz - 6), 15, Enum.Material.Air) -- chamber
	terrain:FillBlock(CFrame.new(0, -3.5, cz - 6), Vector3.new(34, 7, 34), Enum.Material.Rock) -- chamber floor
	local cave = Kit.model(S, "Cave")
	local mouth = Kit.model(cave, "Mouth")
	local mz = cz + 60
	for _, sx in { -1, 1 } do
		Kit.box(mouth, "Post", Vector3.new(1, 12, 1), CFrame.new(sx * 6, 6, mz), Color3.fromRGB(40, 40, 48), Enum.Material.Metal)
	end
	local sign = Kit.box(mouth, "Sign", Vector3.new(13, 2.4, 0.4), CFrame.new(0, 13.2, mz), Color3.fromRGB(14, 12, 24), Enum.Material.SmoothPlastic)
	Kit.label(sign, Enum.NormalId.Back, "OLD SERVER TUNNEL", { color = Color3.fromRGB(0, 230, 255), pps = 30, maxDistance = 400 })
	local crystals = Kit.model(cave, "Crystals")
	local rng = Random.new(42)
	for k = 1, 14 do
		local a = k / 14 * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 11, 1.5 + rng:NextNumber() * 9, cz - 6 + math.sin(a) * 11)
		local col = k % 2 == 0 and Color3.fromRGB(0, 230, 255) or Color3.fromRGB(150, 80, 255)
		Kit.ghost(Kit.box(crystals, "Crystal", Vector3.new(0.8, 2.5 + rng:NextNumber() * 2, 0.8), CFrame.new(pos) * CFrame.Angles(rng:NextNumber() - 0.5, a, rng:NextNumber() - 0.5), col, Enum.Material.Neon))
	end
	local core = Kit.model(cave, "Core")
	cache(core, "cave", CFrame.new(0, 0, cz - 6), Color3.fromRGB(0, 230, 255))
	return string.format("hideouts ok: %d sheds and the cave", #L.Districts)
end
