-- Batsuit: dresses the place owner as a caped crusader on every spawn. Anyone else can
-- suit up at the suit display in the mansion's cave.
local Players = game:GetService("Players")

local DARK = Color3.fromRGB(38, 38, 44)
local CAPE = Color3.fromRGB(22, 22, 26)
local GOLD = Color3.fromRGB(230, 190, 40)
local suited = {}

local function piece(name, size, color, material)
	local p = Instance.new("Part")
	p.Name = "Batsuit_" .. name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
	return p
end

local function attach(part, to, offset)
	part.CFrame = to.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = to, part
	w.Parent = part
	part.Parent = to.Parent
end

local function emblem(part)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(200, 100)
	sg.Parent = part
	local function f(pos, size, rot, round)
		local x = Instance.new("Frame")
		x.AnchorPoint = Vector2.new(0.5, 0.5)
		x.Position, x.Size, x.Rotation = pos, size, rot or 0
		x.BorderSizePixel = 0
		x.BackgroundColor3 = Color3.new(0, 0, 0)
		x.Parent = sg
		if round then Instance.new("UICorner", x).CornerRadius = UDim.new(0.5, 0) end
	end
	f(UDim2.fromScale(0.5, 0.55), UDim2.fromScale(0.1, 0.55), 0, true)
	f(UDim2.fromScale(0.47, 0.22), UDim2.fromScale(0.03, 0.25), -12)
	f(UDim2.fromScale(0.53, 0.22), UDim2.fromScale(0.03, 0.25), 12)
	f(UDim2.fromScale(0.3, 0.45), UDim2.fromScale(0.38, 0.28), 12)
	f(UDim2.fromScale(0.7, 0.45), UDim2.fromScale(0.38, 0.28), -12)
end

local function dress(char)
	local hum = char:WaitForChild("Humanoid")
	-- a dark suit: no clothing, no accessories, dark body colours
	local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
	if ok and desc then
		desc.Shirt, desc.Pants, desc.GraphicTShirt = 0, 0, 0
		for _, prop in { "HatAccessory", "HairAccessory", "FaceAccessory", "NeckAccessory", "ShouldersAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory" } do
			desc[prop] = ""
		end
		desc.TorsoColor, desc.LeftArmColor, desc.RightArmColor, desc.LeftLegColor, desc.RightLegColor = DARK, DARK, DARK, DARK, DARK
		pcall(function() hum:ApplyDescription(desc) end)
	end
	-- and set it directly as well: ApplyDescription doesn't always take (R6 bodies, Studio's default avatar)
	for _, c in char:GetChildren() do
		if c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") then c:Destroy() end
	end
	local bc = char:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors")
	bc.TorsoColor3, bc.LeftArmColor3, bc.RightArmColor3, bc.LeftLegColor3, bc.RightLegColor3 = DARK, DARK, DARK, DARK, DARK
	bc.Parent = char
	for _, old in char:GetChildren() do
		if old.Name:match("^Batsuit_") then old:Destroy() end
	end
	local head = char:WaitForChild("Head")
	local torso = char:FindFirstChild("UpperTorso") or char:WaitForChild("Torso")
	local lower = char:FindFirstChild("LowerTorso")
	-- size the cowl to the head you see: an R15 head is a MeshPart at its real size, but an R6 head is a
	-- 2x1x1 part whose mesh (classic or file mesh) draws it about 1.3 studs across
	local hs = hum.RigType == Enum.HumanoidRigType.R6 and Vector3.new(1.4, 1.3, 1.4) or head.Size
	local ts = torso.Size
	-- cowl with ears
	attach(piece("Cowl", Vector3.new(hs.X * 1.08, hs.Y * 0.62, hs.Z * 1.08), DARK), head, CFrame.new(0, hs.Y * 0.22, 0))
	for _, s in { -1, 1 } do
		attach(piece("Ear", Vector3.new(0.18, 0.55, 0.18), DARK), head, CFrame.new(s * hs.X * 0.3, hs.Y * 0.68, 0) * CFrame.Angles(0, 0, math.rad(-s * 8)))
	end
	-- cape down the back
	attach(piece("Cape", Vector3.new(ts.X * 1.25, 4.2, 0.12), CAPE, Enum.Material.Fabric), torso, CFrame.new(0, ts.Y / 2 - 2.1, ts.Z / 2 + 0.12) * CFrame.Angles(math.rad(6), 0, 0))
	-- utility belt
	if lower then
		attach(piece("Belt", Vector3.new(lower.Size.X * 1.04, 0.3, lower.Size.Z * 1.08), GOLD, Enum.Material.Metal), lower, CFrame.new(0, lower.Size.Y / 2 - 0.15, 0))
	else
		attach(piece("Belt", Vector3.new(ts.X * 1.04, 0.3, ts.Z * 1.08), GOLD, Enum.Material.Metal), torso, CFrame.new(0, -ts.Y / 2 + 0.15, 0))
	end
	-- chest emblem
	local em = piece("Emblem", Vector3.new(ts.X * 0.62, ts.Y * 0.32, 0.05), GOLD)
	attach(em, torso, CFrame.new(0, ts.Y * 0.18, -ts.Z / 2 - 0.03))
	emblem(em)
end

local function hook(p)
	if p.UserId == game.CreatorId and game.CreatorType == Enum.CreatorType.User then suited[p] = true end
	p.CharacterAdded:Connect(function(char)
		if suited[p] then
			task.wait(0.5)
			if char.Parent then dress(char) end
		end
	end)
	if suited[p] and p.Character then task.spawn(dress, p.Character) end
end
for _, p in Players:GetPlayers() do hook(p) end
Players.PlayerAdded:Connect(hook)
Players.PlayerRemoving:Connect(function(p) suited[p] = nil end)

-- the suit display in the cave: anyone can suit up
local house = workspace:WaitForChild("SmartHouse", 10)
local base = house and house:FindFirstChild("Cave") and house.Cave:FindFirstChild("SuitBase")
if base then
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = "Suit up"
	pr.ObjectText = "The suit"
	pr.HoldDuration = 1
	pr.MaxActivationDistance = 8
	pr.RequiresLineOfSight = false
	pr.Parent = base
	pr.Triggered:Connect(function(p)
		suited[p] = true
		if p.Character then dress(p.Character) end
	end)
end
