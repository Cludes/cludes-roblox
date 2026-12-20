--!strict
-- Hover cars. The server builds them and parks them on pads (three at the spawn plaza, three at
-- the Cyber Circuit, one of each set a rocket car with a boost). Each car is one assembly: a body,
-- a VehicleSeat, a LinearVelocity and an AlignOrientation, so it cannot flip or jam. The driver's
-- client steers it (Drive.client) and owns its physics while seated; the Guard still limits
-- vehicle speed. A car left away from its pad floats back after a minute.
local Cars = {}

Cars.MAX_SPEED = 110
Cars.ROCKET_SPEED = 190 -- boost; under Guard.VEHICLE_SPEED (220)
Cars.IDLE_RETURN = 60

local NEON = { Color3.fromRGB(0, 230, 255), Color3.fromRGB(255, 40, 200), Color3.fromRGB(150, 80, 255) }

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, collide: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.CanCollide = collide
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function Cars.build(cf: CFrame, kind: string, glow: Color3): Model
	local m = Instance.new("Model")
	m.Name = kind == "rocket" and "Rocket Car" or "Hover Car"
	m:SetAttribute("CC2Car", true)
	m:SetAttribute("Kind", kind)
	m:SetAttribute("MaxSpeed", Cars.MAX_SPEED)
	m:SetAttribute("BoostSpeed", kind == "rocket" and Cars.ROCKET_SPEED or 0)
	local body = part(m, "Body", Vector3.new(6, 1.6, 12), cf, kind == "rocket" and Color3.fromRGB(160, 20, 30) or Color3.fromRGB(28, 30, 40), Enum.Material.Metal, true)
	m.PrimaryPart = body
	local function weld(p: BasePart)
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = body, p
		w.Parent = p
	end
	-- A windscreen ahead of the seat (not over it, so the driver sits in the open).
	local screen = part(m, "Windscreen", Vector3.new(5, 1.4, 3), cf * CFrame.new(0, 1.5, -2.6) * CFrame.Angles(math.rad(-25), 0, 0), Color3.fromRGB(12, 16, 26), Enum.Material.Glass, false)
	screen.Transparency = 0.3
	weld(screen)
	for _, side in { -1, 1 } do
		weld(part(m, "Glow", Vector3.new(0.2, 0.25, 11), cf * CFrame.new(side * 3.05, -0.4, 0), glow, Enum.Material.Neon, false))
	end
	weld(part(m, "Underglow", Vector3.new(5.4, 0.15, 11), cf * CFrame.new(0, -0.85, 0), glow, Enum.Material.Neon, false))
	weld(part(m, "Headlights", Vector3.new(5, 0.4, 0.2), cf * CFrame.new(0, 0.2, -6.05), Color3.fromRGB(255, 250, 230), Enum.Material.Neon, false))
	weld(part(m, "Taillights", Vector3.new(5, 0.4, 0.2), cf * CFrame.new(0, 0.2, 6.05), Color3.fromRGB(255, 30, 40), Enum.Material.Neon, false))
	if kind == "rocket" then
		for _, x in { -1.6, 1.6 } do
			weld(part(m, "Thruster", Vector3.new(1.6, 1.6, 2), cf * CFrame.new(x, 0.4, 6.6), Color3.fromRGB(60, 60, 70), Enum.Material.Metal, false))
			local flame = part(m, "Flame", Vector3.new(1.1, 1.1, 0.2), cf * CFrame.new(x, 0.4, 7.7), Color3.fromRGB(255, 140, 40), Enum.Material.Neon, false)
			weld(flame)
			local fire = Instance.new("ParticleEmitter")
			fire.Name = "Boost"
			fire.Enabled = false
			fire.Rate = 60
			fire.Lifetime = NumberRange.new(0.15, 0.3)
			fire.Speed = NumberRange.new(20, 30)
			fire.EmissionDirection = Enum.NormalId.Back
			fire.Size = NumberSequence.new(1, 0)
			fire.Color = ColorSequence.new(Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 60, 20))
			fire.LightEmission = 1
			fire.Parent = flame
		end
	end
	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2, 0.6, 2)
	seat.CFrame = cf * CFrame.new(0, 1.1, 0.8)
	seat.Transparency = 1
	seat.CanCollide = false
	seat.HeadsUpDisplay = false
	seat.Parent = m
	weld(seat)

	local att = Instance.new("Attachment")
	att.Name = "Drive"
	att.Parent = body
	local lv = Instance.new("LinearVelocity")
	lv.Name = "Move"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.VectorVelocity = Vector3.zero
	lv.MaxForce = 1e6
	lv.Parent = body
	local ao = Instance.new("AlignOrientation")
	ao.Name = "Upright"
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.Responsiveness = 25
	ao.MaxTorque = 1e7
	ao.CFrame = cf.Rotation
	ao.Parent = body
	return m
end

-- deps: Layout
function Cars.start(deps)
	local L = deps.Layout
	local folder = Instance.new("Folder")
	folder.Name = "CC2Cars"
	folder.Parent = workspace

	-- Pads: three side by side on the east side of the spawn plaza and three in the circuit infield,
	-- all facing north with open ground ahead (never nose to tail).
	local pads = {}
	for i = 0, 2 do
		table.insert(pads, { cf = CFrame.new(70 + i * 15, 3.6, 690), kind = i == 2 and "rocket" or "hover" })
	end
	local c = L.Circuit
	for i = 0, 2 do
		table.insert(pads, { cf = CFrame.new(c.cx - c.radius + 40 + i * 16, 3.2, c.cz), kind = i == 0 and "rocket" or "hover" })
	end

	local cars = {}
	local function spawn(i: number)
		local pad = pads[i]
		local m = Cars.build(pad.cf, pad.kind, NEON[(i - 1) % #NEON + 1])
		m.Parent = folder
		local seat = m:FindFirstChild("Seat") :: VehicleSeat
		local body = m.PrimaryPart :: BasePart
		local entry = { model = m, pad = i, idleSince = os.clock() }
		-- Press E to get in (walking or jumping onto the seat works too).
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Drive"
		prompt.ObjectText = m.Name
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = body
		prompt.Triggered:Connect(function(player)
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 and seat.Occupant == nil and not hum.SeatPart then seat:Sit(hum) end
		end)
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			prompt.Enabled = seat.Occupant == nil
		end)
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local hum = seat.Occupant
			local player = hum and game:GetService("Players"):GetPlayerFromCharacter(hum.Parent)
			if player then
				pcall(function() body:SetNetworkOwner(player) end)
			else
				-- Park: stop, keep the heading it was left at, back to server physics.
				local look = body.CFrame.LookVector
				local mv = body:FindFirstChild("Move") :: LinearVelocity
				local up = body:FindFirstChild("Upright") :: AlignOrientation
				mv.VectorVelocity = Vector3.zero
				up.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(look.X, 0, look.Z))
				pcall(function() body:SetNetworkOwner(nil) end)
				entry.idleSince = os.clock()
			end
		end)
		cars[i] = entry
	end
	for i = 1, #pads do spawn(i) end

	-- Return cars left away from their pads, or lost below the ground.
	task.spawn(function()
		while true do
			task.wait(5)
			for i, e in cars do
				local m = e.model
				local body = m.Parent and m.PrimaryPart
				local seat = m:FindFirstChild("Seat") :: VehicleSeat?
				local occupied = seat ~= nil and seat.Occupant ~= nil
				local lost = not body or body.Position.Y < -20
				local away = body ~= nil and (body.Position - pads[i].cf.Position).Magnitude > 15
				if lost or (not occupied and away and os.clock() - e.idleSince > Cars.IDLE_RETURN) then
					m:Destroy()
					spawn(i)
				end
			end
		end
	end)
end

return Cars
