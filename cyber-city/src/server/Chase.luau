-- Chase: the getaway. Seeing a flag you haven't handed in yet sets off an alarm and a security
-- drone comes after you. Reach Cyber HQ in time without being caught for bonus XP (once per level).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Levels = require(script.Parent:WaitForChild("Levels"))
local Progress = require(script.Parent:WaitForChild("Progress"))

local SPEED, LIMIT, BONUS, HEADSTART = 30, 90, 50, 8
local HQ = Vector3.new(0, 0, 318)
local remotes = RS:WaitForChild("CyberCityRemotes")
local active, seen = {}, {}
local Chase = {}

local function toast(p, text, kind) remotes.Toast:FireClient(p, text, kind) end

local function makeDrone(pos)
	local m = Instance.new("Model"); m.Name = "SecurityDrone"
	local function part(name, size, shape, mat, col, offset)
		local q = Instance.new("Part"); q.Name = name; q.Size = size; q.Shape = shape; q.Material = mat; q.Color = col
		q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false
		q.CFrame = CFrame.new(pos) * offset; q.Parent = m
		return q
	end
	local body = part("Body", Vector3.new(2.6, 2.6, 2.6), Enum.PartType.Ball, Enum.Material.Metal, Color3.fromRGB(25, 25, 30), CFrame.new())
	local eye = part("Eye", Vector3.new(1.1, 1.1, 1.1), Enum.PartType.Ball, Enum.Material.Neon, Color3.fromRGB(255, 30, 30), CFrame.new(0, 0, -1.1))
	part("Rotor", Vector3.new(6, 0.2, 0.5), Enum.PartType.Block, Enum.Material.Metal, Color3.fromRGB(40, 40, 46), CFrame.new(0, 1.5, 0))
	part("Rotor", Vector3.new(0.5, 0.2, 6), Enum.PartType.Block, Enum.Material.Metal, Color3.fromRGB(40, 40, 46), CFrame.new(0, 1.5, 0))
	local light = Instance.new("PointLight"); light.Color = eye.Color; light.Range = 14; light.Brightness = 3; light.Parent = eye
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(160, 30); bb.StudsOffset = Vector3.new(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = body
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = "SECURITY DRONE"
	l.Font = Enum.Font.GothamBlack; l.TextScaled = true; l.TextColor3 = eye.Color; l.Parent = bb
	m.PrimaryPart = body
	m.Parent = workspace
	return m
end

local function run(p, m, from)
	active[p] = true
	toast(p, "ALARM! The " .. m.name .. " flag set off security. Reach Cyber HQ within " .. LIMIT .. "s without the drone catching you for +" .. BONUS .. " XP. (Cars are faster than drones...)", "alarm")
	task.wait(HEADSTART)
	local drone = makeDrone(from.Position + Vector3.new(0, 60, 0)) -- swoops in from above
	local t0 = os.clock()
	local result
	while true do
		local dt = task.wait()
		local char = p.Parent and p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 then result = "lost" break end
		if ((root.Position - HQ) * Vector3.new(1, 0, 1)).Magnitude < 40 then result = "home" break end
		if os.clock() - t0 > LIMIT then result = "time" break end
		local target = root.Position + Vector3.new(0, 3, 0)
		local pos = drone:GetPivot().Position
		local to = target - pos
		if to.Magnitude < 4.5 then result = "caught" break end
		drone:PivotTo(CFrame.lookAt(pos + to.Unit * math.min(to.Magnitude, SPEED * dt), target))
	end
	if result == "home" then
		if Progress.bonus(p, "getaway_" .. m.id, BONUS) then
			toast(p, "CLEAN GETAWAY! +" .. BONUS .. " XP. Now submit your flag here at HQ.", "ok")
		end
	elseif result == "caught" then
		local e = Instance.new("Explosion"); e.Position = drone:GetPivot().Position; e.BlastPressure = 0; e.DestroyJointRadiusPercent = 0; e.BlastRadius = 1; e.Parent = workspace
		toast(p, "CAUGHT! The drone tagged you. No getaway bonus, but your flag still works.", "alarm")
	elseif result == "time" then
		toast(p, "Too slow: the drone gave up, and so did the getaway bonus. Your flag still works.", "info")
	end
	drone:Destroy()
	active[p] = nil
end

function Chase.flagSeen(p, text, from)
	if active[p] then return end
	for _, m in Levels.missions do
		if m.id ~= "TOWER" and text:find(m.flag, 1, true) and not Progress.has(p, m.id) and not Progress.hasBonus(p, "getaway_" .. m.id) then
			seen[p] = seen[p] or {}
			if seen[p][m.id] then return end
			seen[p][m.id] = true
			task.spawn(run, p, m, from)
			return
		end
	end
end

Players.PlayerRemoving:Connect(function(p) seen[p] = nil; active[p] = nil end)
return Chase
