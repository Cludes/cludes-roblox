-- Draws the city map into any GuiObject. Used by the map boards (SurfaceGui) and the map screen (M).
-- opts.here: Vector3? (a YOU ARE HERE marker)
-- opts.status: ((id: string) -> (Color3?, string?))? colour and short tag per marker id ("7", "B2", "F")
local MapDraw = {}

MapDraw.X0, MapDraw.X1, MapDraw.Z0, MapDraw.Z1 = -700, 700, -700, 820

local function frame(parent, name, color, transparency)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = color
	f.BackgroundTransparency = transparency or 0
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

local function text(parent, name, str, color, font)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = str
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.Font = font or Enum.Font.GothamBold
	t.TextScaled = true
	t.Parent = parent
	return t
end

function MapDraw.draw(L, parent: GuiObject, opts: { [string]: any }?)
	local o = opts or {}
	local X0, X1, Z0, Z1 = MapDraw.X0, MapDraw.X1, MapDraw.Z0, MapDraw.Z1
	local W, H = X1 - X0, Z1 - Z0
	local canvas = frame(parent, "Map", Color3.fromRGB(46, 84, 50))
	canvas.Size = UDim2.fromScale(1, 1)
	canvas.ClipsDescendants = true
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.AspectRatio = W / H
	aspect.Parent = canvas

	local function rect(name, x0, z0, x1, z1, color, tr)
		local f = frame(canvas, name, color, tr)
		f.Position = UDim2.fromScale((x0 - X0) / W, (z0 - Z0) / H)
		f.Size = UDim2.fromScale((x1 - x0) / W, (z1 - z0) / H)
		return f
	end
	local function marker(name, pos: Vector3, size, color, label, round)
		local f = frame(canvas, name, color)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale((pos.X - X0) / W, (pos.Z - Z0) / H)
		f.Size = UDim2.fromScale(size / W, size / H)
		f.ZIndex = 5
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(round and 0.5 or 0.15, 0)
		corner.Parent = f
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.new(0, 0, 0)
		stroke.Thickness = 1
		stroke.Parent = f
		local t = text(f, "Text", label, Color3.new(0, 0, 0), Enum.Font.GothamBlack)
		t.ZIndex = 6
		return f
	end

	rect("Sea", X0, Z0, -640, Z1, Color3.fromRGB(40, 90, 150))
	for _, d in L.Districts do
		local h = L.HALF
		rect(d.key, d.cx - h, d.cz - h, d.cx + h, d.cz + h, d.color:Lerp(Color3.new(0.1, 0.1, 0.12), 0.55))
	end
	local core = L.Core
	rect("core", -L.HALF, -L.HALF, L.HALF, L.HALF, core.color:Lerp(Color3.new(0.1, 0.1, 0.12), 0.6))
	local P = L.Spawn.plaza
	rect("Plaza", P.x0, P.z0, P.x1, P.z1, Color3.fromRGB(110, 116, 126))

	local road = Color3.fromRGB(30, 30, 34)
	for _, s in L.Streets do
		local w = math.max(s.width, 14)
		if s.axis == "z" then
			rect("Road", s.from, s.at - w / 2, s.to, s.at + w / 2, road).ZIndex = 2
		else
			rect("Road", s.at - w / 2, s.from, s.at + w / 2, s.to, road).ZIndex = 2
		end
	end
	-- District names go on the canvas after the roads, so roads never cross them.
	local function caption(name, str, color, cx, cz, dz, height, font)
		local h = L.HALF
		local t = text(canvas, name, str, color, font)
		t.Position = UDim2.fromScale((cx - h * 0.9 - X0) / W, (cz + dz - Z0) / H)
		t.Size = UDim2.fromScale(h * 1.8 / W, height / H)
		t.ZIndex = 4
		local s = Instance.new("UIStroke")
		s.Thickness = 1.5
		s.Parent = t
	end
	for _, d in L.Districts do
		caption(d.key .. "Name", string.upper(d.name), d.color:Lerp(Color3.new(1, 1, 1), 0.35), d.cx, d.cz, -L.HALF + 6, 46, Enum.Font.GothamBlack)
		caption(d.key .. "Range", string.format("Levels %d-%d", d.first, d.first + 4), Color3.new(0.92, 0.92, 0.92), d.cx, d.cz, L.HALF - 34, 28)
	end
	caption("coreName", "THE CORE", core.color:Lerp(Color3.new(1, 1, 1), 0.35), 0, 0, -L.HALF + 6, 46, Enum.Font.GothamBlack)
	local R = core.ringOuter
	rect("ApexSquare", -R, -R, R, R, road).ZIndex = 2
	rect("Island", -core.ringInner, -core.ringInner, core.ringInner, core.ringInner, core.color:Lerp(Color3.new(0, 0, 0), 0.4)).ZIndex = 3

	local status = o.status
	for n = 1, #L.Levels do
		local pos = L.levelPos(n)
		local d = L.levelDistrict(n)
		local color, tag = d.color, nil
		if status then
			local c, t = status(tostring(n))
			color = c or color
			tag = t
		end
		marker("L" .. n, pos, 46, color, tag or tostring(n), true)
	end
	for i, d in L.Districts do
		local pos = L.slot(d, 6)
		local color, tag = d.color:Lerp(Color3.new(1, 1, 1), 0.2), nil
		if status then
			local c, t = status("B" .. i)
			color = c or color
			tag = t
		end
		marker("B" .. i, pos, 56, color, tag or ("B" .. i), false)
	end
	local fc, ft = core.color, nil
	if status then fc, ft = status("F") end
	marker("F", L.Apex, 80, fc or core.color, ft or "APEX", false)
	marker("Start", L.Spawn.pos, 60, Color3.fromRGB(255, 255, 255), "START", false)
	for _, st in L.metroStops() do
		local m = marker("Metro", st.pos + Vector3.new(0, 0, 26), 30, Color3.fromRGB(230, 230, 230), "M", true)
		m.Size = UDim2.fromScale(30 / W, 30 / H)
	end
	if o.here then
		local m = marker("Here", o.here, 44, Color3.fromRGB(255, 30, 30), "", true)
		m.ZIndex = 8
		local t = text(m, "HereText", "YOU ARE HERE", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack)
		t.Size = UDim2.fromScale(5, 0.9)
		t.Position = UDim2.fromScale(-2, 1.1)
		t.ZIndex = 9
		local s = Instance.new("UIStroke")
		s.Thickness = 2
		s.Parent = t
	end
	return canvas
end

return MapDraw
