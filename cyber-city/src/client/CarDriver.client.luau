-- CarDriver: drives the DriveCar the local player sits in (see Cars.server.luau), and shows the
-- speedo and the lap timer (see Race.server.luau).
-- Arcade handling: W/S throttle and brake, A/D steer, and the car always stays upright.
local CS = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")

local TOP, REVERSE, ACCEL, BRAKE, COAST, TURN = 45, 15, 22, 60, 18, 1.6
local player = Players.LocalPlayer
local remotes = RS:WaitForChild("CyberCityRemotes")

local gui = Instance.new("ScreenGui")
gui.Name = "CarHUD"; gui.ResetOnSpawn = false; gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local function label(pos, w, h, size)
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0); l.Position = pos; l.Size = UDim2.fromOffset(w, h)
	l.BackgroundColor3 = Color3.fromRGB(10, 12, 16); l.BackgroundTransparency = 0.25
	l.TextColor3 = Color3.fromRGB(60, 255, 120); l.Font = Enum.Font.GothamBlack; l.TextSize = size; l.Text = ""
	l.Parent = gui
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = l
	return l
end
local speedo = label(UDim2.new(0.5, 0, 1, -90), 180, 56, 30)
local lapLabel = label(UDim2.new(0.5, 0, 0, 70), 360, 60, 26)
lapLabel.Visible = false

local function fmt(ms) return string.format("%d:%06.3f", ms // 60000, (ms % 60000) / 1000) end
local lapStart, flashText, flashUntil = nil, "", 0
local function flash(text, secs) flashText, flashUntil = text, os.clock() + (secs or 1.5) end
remotes:WaitForChild("Race").OnClientEvent:Connect(function(kind, a, b)
	if kind == "start" then
		lapStart = os.clock(); lapLabel.Visible = true; flash("GO! Lap started", 1.5)
	elseif kind == "cp" then
		flash("CHECKPOINT " .. a .. "/" .. b)
	elseif kind == "lap" then
		lapStart = os.clock(); flash("LAP " .. fmt(a) .. "   BEST " .. fmt(b), 4)
	elseif kind == "stop" then
		lapStart = nil; lapLabel.Visible = false
	end
end)
RunService.RenderStepped:Connect(function()
	if not lapStart then return end
	lapLabel.Text = os.clock() < flashUntil and flashText or ("LAP  " .. fmt((os.clock() - lapStart) * 1000))
end)

local function drive(hum, seat)
	local car = seat.Parent
	local root = car.PrimaryPart
	local top = car:GetAttribute("TopSpeed") or TOP
	local accel = car:GetAttribute("Accel") or ACCEL
	local speed = 0
	gui.Enabled = true
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if hum.SeatPart ~= seat then conn:Disconnect() gui.Enabled = false return end
		local look = root.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z).Unit
		local v = root.AssemblyLinearVelocity

		local throttle = seat.ThrottleFloat
		local target = throttle > 0 and top or throttle < 0 and -REVERSE or 0
		local rate = target == 0 and COAST or speed * target < 0 and BRAKE or accel
		speed += math.clamp(target - speed, -rate * dt, rate * dt)
		local actual = v:Dot(flat) -- don't keep pushing at full speed into a wall
		speed = math.clamp(speed, actual - 8, actual + 8)

		root.AssemblyLinearVelocity = flat * speed + Vector3.new(0, v.Y, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, -seat.SteerFloat * TURN * math.clamp(speed / 12, -1, 1), 0)
		if root.CFrame.UpVector.Y < 0.97 then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
		end
		speedo.Text = math.floor(math.abs(actual) * 2 + 0.5) .. " km/h"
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
