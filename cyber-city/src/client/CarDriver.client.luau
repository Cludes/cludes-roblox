-- CarDriver: drives the DriveCar the local player sits in (see Cars.server.luau).
-- Arcade handling: W/S throttle and brake, A/D steer, and the car always stays upright.
local CS = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local TOP, REVERSE, ACCEL, BRAKE, COAST, TURN = 45, 15, 22, 60, 18, 1.6
local player = Players.LocalPlayer

local function drive(hum, seat)
	local root = seat.Parent.PrimaryPart
	local speed = 0
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if hum.SeatPart ~= seat then conn:Disconnect() return end
		local look = root.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z).Unit
		local v = root.AssemblyLinearVelocity

		local throttle = seat.ThrottleFloat
		local target = throttle > 0 and TOP or throttle < 0 and -REVERSE or 0
		local rate = target == 0 and COAST or speed * target < 0 and BRAKE or ACCEL
		speed += math.clamp(target - speed, -rate * dt, rate * dt)
		local actual = v:Dot(flat) -- don't keep pushing at full speed into a wall
		speed = math.clamp(speed, actual - 8, actual + 8)

		root.AssemblyLinearVelocity = flat * speed + Vector3.new(0, v.Y, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, -seat.SteerFloat * TURN * math.clamp(speed / 12, -1, 1), 0)
		if root.CFrame.UpVector.Y < 0.97 then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
		end
	end)
end

local function hook(char)
	local hum = char:WaitForChild("Humanoid")
	hum.Seated:Connect(function(on, seat)
		if on and seat and seat:IsA("VehicleSeat") and CS:HasTag(seat.Parent, "DriveCar") then drive(hum, seat) end
	end)
end
if player.Character then hook(player.Character) end
player.CharacterAdded:Connect(hook)
