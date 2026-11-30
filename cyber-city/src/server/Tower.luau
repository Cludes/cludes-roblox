-- Tower: the Final Boss. Five floors of puzzles and death traps, floor checkpoints,
-- the bomb timer, the lava floor, the roof blade and the victory show.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local World = require(script.Parent:WaitForChild("World"))

local Tower = {}
local T = workspace:WaitForChild("CyberCity"):WaitForChild("Tower")
local checkpoint = {} -- player -> highest floor reached
local bombs = {}      -- player -> time the bomb goes off

local function kill(p)
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.Health = 0 end
end

local function landing(n)
	return T:FindFirstChild("Landing" .. n)
end

---------------- checkpoints: dying sends you back to the last floor you reached ----------------
local function onCharacter(p, char)
	local n = checkpoint[p]
	if not n then return end
	task.wait(0.4)
	local spot = landing(n)
	if spot and char.Parent then char:PivotTo(spot.CFrame) end
end
local function hook(p)
	p.CharacterAdded:Connect(function(c) onCharacter(p, c) end)
end
for _, p in Players:GetPlayers() do hook(p) end
Players.PlayerAdded:Connect(hook)
Players.PlayerRemoving:Connect(function(p) checkpoint[p] = nil; bombs[p] = nil end)

function Tower.action(kind, arg, p)
	if kind == "lift" then
		local n = tonumber(arg)
		checkpoint[p] = math.max(checkpoint[p] or 1, n)
		World.toast(p, "Lift unlocked. Going up to floor " .. n .. "...", "info")
		task.delay(1.5, function()
			local spot = landing(n)
			if spot and p.Character then p.Character:PivotTo(spot.CFrame) end
		end)
	elseif kind == "win" then
		checkpoint[p] = nil
		local burst = T.Confetti.Burst
		burst:Emit(400)
		local beacon = T.Beacon
		beacon.Color = Color3.fromRGB(255, 200, 40)
		beacon.PointLight.Color = beacon.Color
		task.delay(12, function()
			beacon.Color = Color3.fromRGB(60, 255, 120)
			beacon.PointLight.Color = beacon.Color
		end)
		for _, other in Players:GetPlayers() do
			World.toast(other, p.Name .. " CONQUERED THE TOWER!", "rank")
		end
	end
end

---------------- traps ----------------
local vents = CS:GetTagged("GasVent")
local function gas()
	for _, v in vents do
		local pe = v:FindFirstChild("Gas") or Instance.new("ParticleEmitter")
		pe.Name = "Gas"; pe.Rate = 80; pe.Speed = NumberRange.new(4, 8); pe.SpreadAngle = Vector2.new(40, 40)
		pe.Lifetime = NumberRange.new(2, 3); pe.Size = NumberSequence.new(2, 6)
		pe.Color = ColorSequence.new(Color3.fromRGB(120, 255, 80)); pe.Transparency = NumberSequence.new(0.4, 1)
		pe.Parent = v
		pe.Enabled = true
		task.delay(4, function() pe.Enabled = false end)
	end
end

local sweeping = false
local function sweep()
	if sweeping then return end
	sweeping = true
	local laser = T.SweepLaser
	local x0, x1 = 156.6, 183.4
	laser.Transparency = 0
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local t0 = os.clock()
	while os.clock() - t0 < 2.6 do
		local a = (os.clock() - t0) / 2.6
		laser.Position = Vector3.new(x0 + (x1 - x0) * a, laser.Position.Y, laser.Position.Z)
		local chars = {}
		for _, p in Players:GetPlayers() do if p.Character then table.insert(chars, p.Character) end end
		params.FilterDescendantsInstances = chars
		for _, hit in workspace:GetPartsInPart(laser, params) do
			local p = Players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
			if p then kill(p) end
		end
		task.wait()
	end
	laser.Transparency = 1
	laser.Position = Vector3.new(x0, laser.Position.Y, laser.Position.Z)
	sweeping = false
end

local function explode(p)
	local e = Instance.new("Explosion")
	e.Position = T.Bomb.Position
	e.BlastPressure = 0
	e.DestroyJointRadiusPercent = 0
	e.BlastRadius = 14
	e.Parent = workspace
	kill(p)
end

function Tower.trap(name, p)
	if name == "gas" then
		gas()
		World.toast(p, "POISON GAS! That email was phishing. Check who really sent it.", "alarm")
		task.delay(2.5, function() kill(p) end)
	elseif name == "laser" then
		World.toast(p, "Three wrong passwords. LASER SWEEP!", "alarm")
		task.spawn(sweep)
	elseif name == "lava" then
		World.toast(p, "Wrong code. The floor tilts into the lava...", "alarm")
		kill(p)
	elseif name == "bomb" then
		bombs[p] = nil
		World.toast(p, "BOOM. Wrong wire.", "alarm")
		explode(p)
	elseif name == "lightning" then
		World.toast(p, "ZAP! The tower's defences struck you down.", "alarm")
		local flash = Instance.new("Explosion")
		flash.Position = T.Beacon.Position; flash.BlastPressure = 0; flash.DestroyJointRadiusPercent = 0; flash.BlastRadius = 1
		flash.Parent = workspace
		kill(p)
	end
end

---------------- the bomb ----------------
function Tower.arm(p)
	if bombs[p] then return "[the timer is already running]" end
	bombs[p] = os.clock() + 60
	return "[BOMB ARMED: 60 seconds. Type: cut <colour>]"
end

function Tower.cut(p, colour, bomb)
	if not bombs[p] then return nil, "The bomb isn't armed yet. Read bomb.txt first." end
	if colour == bomb.wire then
		bombs[p] = nil
		return true
	end
	Tower.trap("bomb", p)
	return false
end

local display = T.BombDisplay:FindFirstChildOfClass("SurfaceGui").Text
task.spawn(function()
	while true do
		local soonest
		for p, t in bombs do
			if not p.Parent then
				bombs[p] = nil
			elseif os.clock() >= t then
				Tower.trap("bomb", p)
			elseif not soonest or t < soonest then
				soonest = t
			end
		end
		if soonest then
			local left = math.ceil(soonest - os.clock())
			display.Text = string.format("00:%02d", left)
		else
			display.Text = "--:--"
		end
		task.wait(0.2)
	end
end)

---------------- lava floor, blinking stones, roof blade ----------------
local lava = T.Lava
local lavaTop = lava.Position.Y + lava.Size.Y / 2
local blink = CS:GetTagged("BlinkStone")
task.spawn(function()
	while true do
		for _, s in blink do s.Transparency = 0; s.CanCollide = true end
		task.wait(2.6)
		for _, s in blink do s.Transparency = 0.7 end
		task.wait(0.6)
		for _, s in blink do s.Transparency = 1; s.CanCollide = false end
		task.wait(1.6)
	end
end)

local blade = T.Blade
local pivot = T.Spire.Position
local bladeY = blade.Position.Y
local angle = 0
RunService.Heartbeat:Connect(function(dt)
	angle += dt * 1.1
	blade.CFrame = CFrame.new(pivot.X, bladeY, pivot.Z) * CFrame.Angles(0, angle, 0)
end)

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
task.spawn(function()
	while true do
		local chars = {}
		for _, p in Players:GetPlayers() do
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				table.insert(chars, p.Character)
				-- standing in the lava (not on a stone)
				local rel = lava.CFrame:PointToObjectSpace(root.Position)
				if math.abs(rel.X) < lava.Size.X / 2 - 1 and math.abs(rel.Z) < lava.Size.Z / 2 - 1 and root.Position.Y < lavaTop + 3.2 and root.Position.Y > lavaTop - 2 then
					World.toast(p, "You fell in the lava.", "alarm")
					kill(p)
				end
			end
		end
		params.FilterDescendantsInstances = chars
		for _, hit in workspace:GetPartsInPart(blade, params) do
			local p = Players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
			if p then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					World.toast(p, "Sliced by the blade. Jump over it!", "alarm")
					hum.Health = 0
				end
			end
		end
		task.wait(0.05)
	end
end)

return Tower
