-- Builder helpers shared by every build stage. Edit-time only (lives in ServerStorage.CC2Build).
local Kit = {}

function Kit.model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- A fresh stage container: workspace.City.<name>, replacing any earlier build of that stage.
function Kit.stage(name: string): Model
	local city = workspace:FindFirstChild("City")
	if not city then
		city = Instance.new("Model")
		city.Name = "City"
		city.Parent = workspace
	end
	local old = city:FindFirstChild(name)
	if old then old:Destroy() end
	return Kit.model(city, name)
end

-- Anchored box. size: Vector3, cf: CFrame. Returns the part (parented last).
function Kit.box(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: { [string]: any }?): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in props do (p :: any)[k] = v end
	end
	p.Parent = parent
	return p
end

-- Box from two corners on the ground plane, between heights y0 and y1.
function Kit.rect(parent: Instance, name: string, x0: number, z0: number, x1: number, z1: number, y0: number, y1: number, color: Color3, material: Enum.Material?, props: { [string]: any }?): BasePart
	local sx, sz = math.abs(x1 - x0), math.abs(z1 - z0)
	return Kit.box(parent, name, Vector3.new(sx, y1 - y0, sz), CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), color, material, props)
end

function Kit.cyl(parent: Instance, name: string, height: number, radius: number, cf: CFrame, color: Color3, material: Enum.Material?, props: { [string]: any }?): BasePart
	-- A Roblox cylinder's axis is its X axis: rotate so it stands upright along cf's Y.
	local p = Kit.box(parent, name, Vector3.new(height, radius * 2, radius * 2), cf * CFrame.Angles(0, 0, math.rad(90)), color, material, props)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Kit.ball(parent: Instance, name: string, d: number, pos: Vector3, color: Color3, material: Enum.Material?): BasePart
	local p = Kit.box(parent, name, Vector3.new(d, d, d), CFrame.new(pos), color, material)
	p.Shape = Enum.PartType.Ball
	return p
end

function Kit.wedge(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): BasePart
	local p = Instance.new("WedgePart")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

-- Decorative parts nobody should stand on or click: no collision, no queries, no touch.
function Kit.ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end

-- Text on a part face. opts: color, bg, bgT, font, pps, lines (rich text allowed), align.
function Kit.label(part: BasePart, face: Enum.NormalId, text: string, opts: { [string]: any }?): SurfaceGui
	local o = opts or {}
	local g = Instance.new("SurfaceGui")
	g.Name = "Label" .. face.Name
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = o.pps or 40
	g.LightInfluence = 0
	g.Brightness = o.brightness or 1.6
	g.MaxDistance = o.maxDistance or 1500
	g.ClipsDescendants = true
	local t = Instance.new("TextLabel")
	t.Name = "Text"
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = o.bg or Color3.new(0, 0, 0)
	t.BackgroundTransparency = o.bgT or 1
	t.TextColor3 = o.color or Color3.new(1, 1, 1)
	t.Font = o.font or Enum.Font.GothamBlack
	t.TextScaled = true
	t.RichText = true
	t.TextWrapped = true
	t.Text = text
	t.TextXAlignment = o.align or Enum.TextXAlignment.Center
	local pad = Instance.new("UIPadding")
	local px = UDim.new(o.pad or 0.06, 0)
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = px, px, px, px
	pad.Parent = t
	t.Parent = g
	g.Parent = part
	return g
end

-- Two lines on a part face: a big line (share of the height = split) over a small one.
function Kit.label2(part: BasePart, face: Enum.NormalId, big: string, small: string, bigColor: Color3, split: number?, opts: { [string]: any }?): SurfaceGui
	local o = opts or {}
	local g = Kit.label(part, face, big, { color = bigColor, pps = o.pps, maxDistance = o.maxDistance, pad = 0.02, font = o.font })
	local s = split or 0.62
	local bigLabel = g:FindFirstChild("Text") :: TextLabel
	bigLabel.Size = UDim2.fromScale(1, s)
	local t = bigLabel:Clone()
	t.Name = "Small"
	t.Text = small
	t.Font = o.smallFont or Enum.Font.GothamBold
	t.TextColor3 = o.smallColor or Color3.new(1, 1, 1)
	t.Position = UDim2.fromScale(0, s)
	t.Size = UDim2.fromScale(1, 1 - s)
	t.Parent = g
	return g
end

function Kit.hex(c: Color3): string
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function Kit.light(part: BasePart, color: Color3, range: number, brightness: number?): PointLight
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness or 1.5
	l.Shadows = false
	l.Parent = part
	return l
end

-- Colours used everywhere.
Kit.C = {
	asphalt = Color3.fromRGB(38, 40, 46),
	walk = Color3.fromRGB(150, 152, 158),
	kerb = Color3.fromRGB(105, 108, 116),
	yellow = Color3.fromRGB(235, 190, 40),
	white = Color3.fromRGB(235, 235, 235),
	grass = Color3.fromRGB(62, 110, 58),
	navy = Color3.fromRGB(18, 26, 48),
	dark = Color3.fromRGB(28, 30, 36),
	trunk = Color3.fromRGB(90, 64, 44),
	leaf = Color3.fromRGB(58, 125, 62),
	sand = Color3.fromRGB(214, 196, 150),
}

-- District look: ground, walls, glass and trim per district key.
Kit.Style = {
	downtown = { ground = Color3.fromRGB(120, 126, 136), gmat = Enum.Material.Concrete, wall = Color3.fromRGB(196, 204, 216), wmat = Enum.Material.Concrete, glass = Color3.fromRGB(70, 130, 180), trim = Color3.fromRGB(60, 66, 80) },
	oldtown = { ground = Color3.fromRGB(128, 112, 96), gmat = Enum.Material.Cobblestone, wall = Color3.fromRGB(156, 86, 62), wmat = Enum.Material.Brick, glass = Color3.fromRGB(70, 58, 44), trim = Color3.fromRGB(226, 210, 180) },
	web = { ground = Color3.fromRGB(70, 64, 84), gmat = Enum.Material.Pavement, wall = Color3.fromRGB(46, 40, 62), wmat = Enum.Material.SmoothPlastic, glass = Color3.fromRGB(110, 50, 120), trim = Color3.fromRGB(255, 60, 190) },
	harbour = { ground = Color3.fromRGB(96, 110, 112), gmat = Enum.Material.Concrete, wall = Color3.fromRGB(70, 118, 128), wmat = Enum.Material.CorrodedMetal, glass = Color3.fromRGB(40, 84, 96), trim = Color3.fromRGB(230, 230, 220) },
	forensics = { ground = Color3.fromRGB(150, 156, 150), gmat = Enum.Material.Pavement, wall = Color3.fromRGB(232, 236, 236), wmat = Enum.Material.SmoothPlastic, glass = Color3.fromRGB(110, 160, 150), trim = Color3.fromRGB(150, 240, 60) },
	factory = { ground = Color3.fromRGB(92, 88, 84), gmat = Enum.Material.DiamondPlate, wall = Color3.fromRGB(120, 74, 58), wmat = Enum.Material.Brick, glass = Color3.fromRGB(60, 62, 66), trim = Color3.fromRGB(60, 60, 64) },
	crypto = { ground = Color3.fromRGB(76, 72, 92), gmat = Enum.Material.Slate, wall = Color3.fromRGB(58, 52, 76), wmat = Enum.Material.Slate, glass = Color3.fromRGB(120, 90, 210), trim = Color3.fromRGB(180, 150, 255) },
	vault = { ground = Color3.fromRGB(150, 138, 112), gmat = Enum.Material.Granite, wall = Color3.fromRGB(196, 178, 140), wmat = Enum.Material.Granite, glass = Color3.fromRGB(96, 84, 50), trim = Color3.fromRGB(255, 210, 40) },
	core = { ground = Color3.fromRGB(70, 70, 78), gmat = Enum.Material.Pavement, wall = Color3.fromRGB(30, 30, 36), wmat = Enum.Material.SmoothPlastic, glass = Color3.fromRGB(140, 30, 40), trim = Color3.fromRGB(255, 40, 60) },
}

-- Simple tree: trunk and two canopy balls.
function Kit.tree(parent: Instance, pos: Vector3, scale: number?)
	local s = scale or 1
	local m = Kit.model(parent, "Tree")
	Kit.cyl(m, "Trunk", 8 * s, 0.6 * s, CFrame.new(pos + Vector3.new(0, 4 * s, 0)), Kit.C.trunk, Enum.Material.Wood)
	Kit.ghost(Kit.ball(m, "Canopy", 9 * s, pos + Vector3.new(0, 10 * s, 0), Kit.C.leaf, Enum.Material.Grass))
	Kit.ghost(Kit.ball(m, "Canopy2", 6 * s, pos + Vector3.new(1.5 * s, 13 * s, 1 * s), Kit.C.leaf:Lerp(Color3.new(0.4, 0.6, 0.2), 0.3), Enum.Material.Grass))
	return m
end

-- Street lamp at a ground point, head leaning toward dir (unit Vector3 on the ground plane).
function Kit.lamp(parent: Instance, pos: Vector3, dir: Vector3, color: Color3, lit: boolean)
	local m = Kit.model(parent, "Lamp")
	Kit.cyl(m, "Pole", 14, 0.3, CFrame.new(pos + Vector3.new(0, 7, 0)), Kit.C.dark, Enum.Material.Metal)
	local arm = Kit.box(m, "Arm", Vector3.new(0.4, 0.4, 3), CFrame.lookAt(pos + Vector3.new(0, 14, 0) + dir * 1.5, pos + Vector3.new(0, 14, 0) + dir * 3), Kit.C.dark, Enum.Material.Metal)
	Kit.ghost(arm)
	local head = Kit.box(m, "Head", Vector3.new(1.4, 0.4, 2.2), CFrame.lookAt(pos + Vector3.new(0, 13.8, 0) + dir * 3, pos + Vector3.new(0, 13.8, 0) + dir * 4), color, Enum.Material.Neon)
	Kit.ghost(head)
	if lit then Kit.light(head, color:Lerp(Color3.new(1, 1, 1), 0.6), 28, 1.2) end
	return m
end

-- Runs f over items in chunks, yielding between chunks so Studio stays responsive.
function Kit.chunked(items: { any }, size: number, f: (any, number) -> ())
	for i, v in items do
		f(v, i)
		if i % size == 0 then task.wait() end
	end
end

return Kit
