-- Cars: models tagged DriveCar can be driven. Each has an invisible Chassis (its PrimaryPart),
-- a VehicleSeat and a "Drive" ProximityPrompt. The driver's client steers it (CarDriver);
-- the server hands the driver physics ownership and parks the car back in its bay once it is left.
local CS = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Progress = require(script.Parent:WaitForChild("Progress"))
local remotes = game:GetService("ReplicatedStorage"):WaitForChild("CyberCityRemotes")

local RETURN_AFTER = 60

for _, m in CS:GetTagged("DriveCar") do
	local root = m.PrimaryPart
	local seat = m:FindFirstChildWhichIsA("VehicleSeat", true)
	local prompt = root:FindFirstChildWhichIsA("ProximityPrompt", true)
	local home = m:GetPivot()
	local left, driver = 0, nil
	root:SetNetworkOwner(nil)

	-- exhaust flames (emitters with DriveRate/IdleRate attributes, fires and lights in Exhaust parts):
	-- roaring while someone drives, a low flicker when parked
	local flames = {}
	for _, d in m:GetDescendants() do
		if (d:IsA("ParticleEmitter") and d:GetAttribute("DriveRate")) or ((d:IsA("Fire") or d:IsA("PointLight")) and d.Parent.Name == "Exhaust") then
			table.insert(flames, d)
		end
	end
	local function burn(on)
		for _, f in flames do
			if f:IsA("ParticleEmitter") then
				f.Rate = on and f:GetAttribute("DriveRate") or (f:GetAttribute("IdleRate") or 0)
			else
				f.Enabled = on
			end
		end
	end
	burn(false)

	prompt.Triggered:Connect(function(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if m:GetAttribute("Locked") and not p:GetAttribute("CarKey_" .. m.Name) and not Progress.has(p, m:GetAttribute("KeyFlag")) then
			remotes.Toast:FireClient(p, "LOCKED. Its key fob talks to it by radio... the sniffer next to it might help. (Level 6)", "alarm")
			return
		end
		if hum and hum.Health > 0 and not hum.SeatPart and not seat.Occupant then seat:Sit(hum) end
	end)

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local hum = seat.Occupant
		prompt.Enabled = hum == nil
		burn(hum ~= nil)
		root:SetNetworkOwner(hum and Players:GetPlayerFromCharacter(hum.Parent) or nil)
		if hum then driver = hum return end
		-- step out beside the driver's door rather than inside the car
		local char = driver and driver.Parent
		driver = nil
		if char then task.defer(function() char:PivotTo(root.CFrame * CFrame.new(-(root.Size.X / 2 + 2.5), 1, 0)) end) end
		left += 1
		local mine = left
		task.delay(RETURN_AFTER, function()
			if mine == left and not seat.Occupant and (m:GetPivot().Position - home.Position).Magnitude > 4 then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				m:PivotTo(home)
			end
		end)
	end)
end
