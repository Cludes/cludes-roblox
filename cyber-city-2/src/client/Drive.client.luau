--!strict
-- Drives the hover car this player sits in. W and S (or the thumbstick) set speed, A and D steer;
-- the car hovers 3.4 studs over whatever is below it and banks into turns. In the rocket car,
-- Shift or the BOOST button fires the thrusters for 2.5 seconds (6 seconds to recharge). The
-- server's Guard still checks vehicle speed, so this script cannot make a car faster than allowed.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local HOVER, REVERSE, BOOST_TIME, BOOST_RECHARGE = 3.4, 40, 2.5, 6

-- A small speed readout and a boost button, shown only while driving.
local gui = Instance.new("ScreenGui")
gui.Name = "CC2Drive"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local readout = Instance.new("TextLabel")
readout.Size = UDim2.fromOffset(260, 56)
readout.Position = UDim2.new(0.5, -130, 1, -150)
readout.BackgroundColor3 = Color3.fromRGB(14, 10, 30)
readout.BackgroundTransparency = 0.2
readout.TextColor3 = Color3.fromRGB(0, 230, 255)
readout.Font = Enum.Font.GothamBlack
readout.TextScaled = true
readout.Parent = gui
Instance.new("UICorner").Parent = readout
local boostBtn = Instance.new("TextButton")
boostBtn.Size = UDim2.fromOffset(130, 56)
boostBtn.Position = UDim2.new(0.5, 140, 1, -150)
boostBtn.BackgroundColor3 = Color3.fromRGB(255, 90, 30)
boostBtn.TextColor3 = Color3.new(1, 1, 1)
boostBtn.Font = Enum.Font.GothamBlack
boostBtn.TextScaled = true
boostBtn.Text = "BOOST"
boostBtn.Visible = false
boostBtn.Parent = gui
Instance.new("UICorner").Parent = boostBtn

local car: Model? = nil
local yaw, speed = 0, 0
local boostUntil, boostReady = 0, 0
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function tryBoost()
	local now = os.clock()
	if car and (car:GetAttribute("BoostSpeed") or 0) > 0 and now >= boostReady then
		boostUntil = now + BOOST_TIME
		boostReady = boostUntil + BOOST_RECHARGE
	end
end
boostBtn.Activated:Connect(tryBoost)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and (input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift) then tryBoost() end
end)

local function setFlames(m: Model, on: boolean)
	for _, d in m:GetDescendants() do
		if d:IsA("ParticleEmitter") and d.Name == "Boost" then d.Enabled = on end
	end
end

RunService.Heartbeat:Connect(function(dt)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	local m = seat and seat:IsA("VehicleSeat") and seat.Parent
	if not (m and m:IsA("Model") and m:GetAttribute("CC2Car")) then
		if car then setFlames(car, false) end
		car = nil
		gui.Enabled = false
		return
	end
	local body = m.PrimaryPart
	local mv = body and body:FindFirstChild("Move") :: LinearVelocity?
	local up = body and body:FindFirstChild("Upright") :: AlignOrientation?
	if not (body and mv and up) then return end
	local vs = seat :: VehicleSeat
	if car ~= m then
		car = m
		local look = body.CFrame.LookVector
		yaw = math.atan2(-look.X, -look.Z)
		speed = 0
		gui.Enabled = true
		boostBtn.Visible = (m:GetAttribute("BoostSpeed") or 0) > 0
	end
	local now = os.clock()
	local boosting = now < boostUntil
	local top = boosting and (m:GetAttribute("BoostSpeed") :: number) or (m:GetAttribute("MaxSpeed") :: number)
	local throttle, steer = vs.ThrottleFloat, vs.SteerFloat
	local target = throttle >= 0 and throttle * top or throttle * REVERSE
	if boosting then target = top end
	speed += (target - speed) * math.min(1, dt * (throttle == 0 and not boosting and 1.2 or 1.8))
	local grip = math.clamp(math.abs(speed) / 25, 0.25, 1)
	yaw -= steer * 1.9 * dt * grip * (speed < -1 and -1 or 1)

	rayParams.FilterDescendantsInstances = { m, char :: Model }
	local hit = workspace:Raycast(body.Position, Vector3.new(0, -40, 0), rayParams)
	local hoverY = hit and hit.Position.Y + HOVER or body.Position.Y
	local vy = math.clamp((hoverY - body.Position.Y) * 8, -60, 60)
	local heading = CFrame.Angles(0, yaw, 0)
	mv.MaxForce = body.AssemblyMass * 400
	mv.VectorVelocity = heading.LookVector * speed + Vector3.new(0, vy, 0)
	up.CFrame = heading * CFrame.Angles(0, 0, -steer * 0.14 * math.min(1, math.abs(speed) / 60))

	setFlames(m, boosting)
	local charge = now >= boostReady and "READY" or string.format("%.0fs", boostReady - now)
	readout.Text = string.format("%d km/h", math.floor(math.abs(speed) * 1.8 + 0.5))
	boostBtn.Text = boosting and "BOOST!" or (now >= boostReady and "BOOST" or charge)
end)
