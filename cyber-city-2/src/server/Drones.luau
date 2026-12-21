--!strict
-- Getaway drones. Every boss tower keeps a drone in its lobby. Whoever has beaten that boss
-- (found or handed in its flag) can hold E at it to be lifted out of the door and flown over the
-- city to Cyber HQ, where flags are handed in. The server flies the character itself and tells the
-- Guard first, so the flight is never mistaken for cheating; nobody else can use another's drone.
local Drones = {}

Drones.SPEED = 110 -- studs a second along the flight path

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Parent = parent
	return p
end

-- A drone: body, four rotors, neon trim. Returns the model and its body.
function Drones.build(cf: CFrame, color: Color3): (Model, BasePart)
	local m = Instance.new("Model")
	m.Name = "Getaway Drone"
	local body = part(m, "Body", Vector3.new(4, 1, 4), cf, Color3.fromRGB(26, 28, 36), Enum.Material.Metal)
	m.PrimaryPart = body
	for _, o in { Vector3.new(2.6, 0.4, 2.6), Vector3.new(-2.6, 0.4, 2.6), Vector3.new(2.6, 0.4, -2.6), Vector3.new(-2.6, 0.4, -2.6) } do
		local rotor = part(m, "Rotor", Vector3.new(0.15, 3, 3), cf * CFrame.new(o) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(140, 150, 170), Enum.Material.Glass)
		rotor.Shape = Enum.PartType.Cylinder
		rotor.Transparency = 0.5
	end
	part(m, "Trim", Vector3.new(4.2, 0.2, 4.2), cf * CFrame.new(0, -0.6, 0), color, Enum.Material.Neon)
	part(m, "Claw", Vector3.new(0.4, 1.6, 0.4), cf * CFrame.new(0, -1.4, 0), Color3.fromRGB(60, 60, 70), Enum.Material.Metal)
	return m, body
end

-- deps: Layout, Progress, Guard, send
function Drones.start(deps)
	local L = deps.Layout
	local TweenService = game:GetService("TweenService")
	local folder = Instance.new("Folder")
	folder.Name = "CC2Drones"
	folder.Parent = workspace
	local flying: { [Player]: boolean } = {}
	local hq = L.Spawn.hq
	local landing = Vector3.new(hq.X, hq.Y + 3, hq.Z - 32) -- in front of Cyber HQ's door

	local function fly(player: Player, path: { Vector3 }, color: Color3)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 or flying[player] then return end
		flying[player] = true
		local length = 0
		for i = 2, #path do length += (path[i] - path[i - 1]).Magnitude end
		deps.Guard.allow(player, length / Drones.SPEED + 4)
		if hum.SeatPart then hum.Sit = false end
		root.Anchored = true
		local carrier = Drones.build(root.CFrame * CFrame.new(0, 4.5, 0), color)
		carrier.Name = "Carrier"
		carrier.Parent = folder
		local offset = CFrame.new(0, 4.5, 0)
		local ok = pcall(function()
			for i = 2, #path do
				local a, b = path[i - 1], path[i]
				local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
				local look = flat.Magnitude > 0.1 and flat.Unit or root.CFrame.LookVector
				local goal = CFrame.lookAt(b, b + look)
				local t = (b - a).Magnitude / Drones.SPEED
				local tween = TweenService:Create(root, TweenInfo.new(t, Enum.EasingStyle.Linear), { CFrame = goal })
				local conn = game:GetService("RunService").Heartbeat:Connect(function()
					carrier:PivotTo(root.CFrame * offset)
				end)
				tween:Play()
				tween.Completed:Wait()
				conn:Disconnect()
			end
		end)
		carrier:Destroy()
		if root.Parent then root.Anchored = false end
		deps.Guard.allow(player, 2)
		flying[player] = nil
		if ok then deps.send(player, "toast", "Getaway complete. You are at Cyber HQ: hand in your flags at the mission desk.") end
	end

	for i, d in L.Districts do
		local p, f = L.slot(d, 6)
		local cf = CFrame.lookAt(p, p + f)
		local pad = cf * CFrame.new(-16, 0, 16)
		local m, body = Drones.build(pad * CFrame.new(0, 6, 0), d.color)
		m.Parent = folder
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Getaway to Cyber HQ"
		prompt.ObjectText = "Getaway drone"
		prompt.HoldDuration = 0.5
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = body
		local bossId = "B" .. i
		prompt.Triggered:Connect(function(player)
			local data = deps.Progress:get(player.UserId)
			if not data or not (data.found[bossId] or data.handed[bossId]) then
				deps.send(player, "toast", "This drone only flies for someone who has beaten " .. d.boss .. ".")
				return
			end
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not root then return end
			-- Out of the door, up over the rooftops, across to HQ, down to its door.
			local door = (cf * CFrame.new(0, 4, -34)).Position
			local high = 170 -- above every boss tower; no route passes within 15 studs of Apex Tower
			task.spawn(fly, player, {
				root.Position,
				door,
				Vector3.new(door.X, high, door.Z),
				Vector3.new(landing.X, high, landing.Z),
				landing,
			}, d.color)
		end)
	end
end

return Drones
