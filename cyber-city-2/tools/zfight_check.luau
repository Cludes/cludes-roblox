-- Z-fighting check for Cyber City 2: finds visible faces that share a plane with another face
-- pointing the same way and overlap it, which flicker on screen. Every part counts, solid or not
-- (decor too), unless fully transparent. Blocks give 6 faces; cylinders give their two flat caps
-- (as the inscribed square). A pair whose shared spot is buried (a point just in front of it is
-- inside another opaque part, such as a pillar's foot in a lawn) cannot be seen and is skipped.
-- Run in Studio with execute_luau (Edit):
--   return require(game.ServerStorage.CC2Tests.zfight_check:Clone())()
-- Pass a list of roots to check something else (default: workspace.City).
local PLANE_EPS = 0.02 -- faces closer than this along the normal count as one plane
local AREA_EPS = 0.02 -- overlap must be deeper than this in both directions

type Face = { part: BasePart, n: Vector3, c: Vector3, u: Vector3, v: Vector3, hu: number, hv: number, d: number }

local function facesOf(p: BasePart, out: { Face })
	local cf, s = p.CFrame, p.Size
	local axes = { { cf.RightVector, s.X }, { cf.UpVector, s.Y }, { cf.LookVector, s.Z } }
	local shape = p:IsA("Part") and p.Shape or Enum.PartType.Block
	for i = 1, 3 do
		if shape == Enum.PartType.Cylinder and i ~= 1 then continue end
		local a, len = axes[i][1], axes[i][2]
		local j, k = i % 3 + 1, (i + 1) % 3 + 1
		local hu, hv = axes[j][2] / 2, axes[k][2] / 2
		if shape == Enum.PartType.Cylinder then
			local r = math.min(s.Y, s.Z) / 2
			hu, hv = r * 0.7071, r * 0.7071
		end
		for _, sign in { 1, -1 } do
			local n = a * sign
			local c = p.Position + n * (len / 2)
			table.insert(out, { part = p, n = n, c = c, u = axes[j][1], v = axes[k][1], hu = hu, hv = hv, d = n:Dot(c) })
		end
	end
end

local function overlaps(f: Face, g: Face): boolean
	for _, a in { f.u, f.v, g.u, g.v } do
		local r1 = f.hu * math.abs(f.u:Dot(a)) + f.hv * math.abs(f.v:Dot(a))
		local r2 = g.hu * math.abs(g.u:Dot(a)) + g.hv * math.abs(g.v:Dot(a))
		if r1 + r2 - math.abs(f.c:Dot(a) - g.c:Dot(a)) <= AREA_EPS then return false end
	end
	return true
end

-- Centre of the overlap, roughly: the smaller face's centre moved onto the larger face.
local function spot(f: Face, g: Face): Vector3
	local small, big = f, g
	if f.hu * f.hv > g.hu * g.hv then small, big = g, f end
	local rel = small.c - big.c
	local du = math.clamp(rel:Dot(big.u), -big.hu, big.hu)
	local dv = math.clamp(rel:Dot(big.v), -big.hv, big.hv)
	return big.c + big.u * du + big.v * dv
end

local function nkey(n: Vector3): string
	return string.format("%d,%d,%d", math.round(n.X * 500), math.round(n.Y * 500), math.round(n.Z * 500))
end

return function(roots: { Instance }?)
	roots = roots or { workspace:FindFirstChild("City") }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = roots :: { Instance }
	local function buried(f: Face, g: Face): boolean
		local p = spot(f, g) + f.n * 0.06
		for _, q in workspace:GetPartBoundsInBox(CFrame.new(p), Vector3.new(0.02, 0.02, 0.02), params) do
			if q ~= f.part and q ~= g.part and q.Transparency < 0.5 then
				local lp = q.CFrame:PointToObjectSpace(p)
				local h = q.Size / 2
				if math.abs(lp.X) < h.X and math.abs(lp.Y) < h.Y and math.abs(lp.Z) < h.Z then return true end
			end
		end
		return false
	end
	local faces: { Face } = {}
	local nParts = 0
	for _, root in roots :: { Instance } do
		for _, p in root:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.99 and (not p:IsA("Part") or p.Shape == Enum.PartType.Block or p.Shape == Enum.PartType.Cylinder) and not p:IsA("WedgePart") and not p:IsA("MeshPart") then
				nParts += 1
				facesOf(p, faces)
			end
		end
	end
	-- Bin faces by normal and plane, then compare each face with its own and the next bin.
	local bins: { [string]: { Face } } = {}
	local function binKey(f: Face, off: number): string
		return nkey(f.n) .. "|" .. tostring(math.floor(f.d / PLANE_EPS) + off)
	end
	for _, f in faces do
		local k = binKey(f, 0)
		bins[k] = bins[k] or {}
		table.insert(bins[k], f)
	end
	local hits, report, seen = 0, {}, {}
	local byGroup: { [string]: number } = {}
	for _, f in faces do
		for _, off in { 0, 1 } do
			local list = bins[binKey(f, off)]
			if list then
				for _, g in list do
					if g ~= f and g.part ~= f.part and math.abs(g.d - f.d) < PLANE_EPS then
						-- Pairs are keyed by the parts themselves (many parts share a full name).
						local p1, p2 = f.part, g.part
						if not (seen[p1] and seen[p1][p2]) and overlaps(f, g) and not buried(f, g) then
							seen[p1] = seen[p1] or {}
							seen[p2] = seen[p2] or {}
							seen[p1][p2], seen[p2][p1] = true, true
							local a, b = p1:GetFullName(), p2:GetFullName()
							hits += 1
							local na, nb = f.part.Name, g.part.Name
							local grp = na < nb and (na .. " x " .. nb) or (nb .. " x " .. na)
							byGroup[grp] = (byGroup[grp] or 0) + 1
							if #report < 10 then
								table.insert(report, string.format("ZFIGHT %s (%s) x %s (%s) at (%.1f, %.1f, %.1f)", a, f.part.Name, b, g.part.Name, f.c.X, f.c.Y, f.c.Z))
							end
						end
					end
				end
			end
		end
	end
	local groups = {}
	for k, v in byGroup do table.insert(groups, { k, v }) end
	table.sort(groups, function(x, y) return x[2] > y[2] end)
	local top = {}
	for i = 1, math.min(60, #groups) do table.insert(top, groups[i][1] .. " = " .. groups[i][2]) end
	return string.format("zfight: %d parts, %d faces, %d overlapping coplanar pairs\nby group:\n%s\n%s", nParts, #faces, hits, table.concat(top, "\n"), table.concat(report, "\n"))
end
