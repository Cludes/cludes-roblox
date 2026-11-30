-- Taxi: the self-driving CyberCab. Press E on it to get in and open its screen, then 'stops' and
-- 'ride <stop>'. It drives round the roundabout and up the garden paths, and goes back to its stand
-- when nobody is riding. Its service login is left in a config file: the hack unlocks 'turbo on'.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")

local Taxi = {}
local model = CS:GetTagged("Taxi")[1]
if not model then
	local none = function() return "The taxi is out of service." end
	return { stopsText = none, ride = none, turbo = none }
end

local CENTRE = Vector3.new(0, 0, 200)
local LANE = 15.5
local NORMAL, TURBO = 24, 42
local remotes = RS:WaitForChild("CyberCityRemotes")
local root = model.PrimaryPart
local seat = model:FindFirstChild("PassengerSeat")
local screen = model:FindFirstChild("TaxiScreen")
local standLook = root.CFrame.LookVector

-- a point at radius r and angle a (degrees, measured like atan2(z - 200, x))
local function at(r, a)
	local t = math.rad(a)
	return CENTRE + Vector3.new(r * math.cos(t), 0, r * math.sin(t))
end
-- each stop: the junction on the roundabout, then the points out to the stop
local function spur(a, ...)
	return { angle = a, points = { at(LANE, a), ... } }
end
local STOPS = {
	stand = spur(-75, at(27.8, -75)),
	hq = spur(90, at(36, 90), Vector3.new(0, 0, 285)),
	password = spur(-135, at(36, -135), at(72, -135)),
	cottage = spur(-45, at(36, -45), at(72, -45)),
	weblab = spur(0, at(36, 0), at(72, 0)),
	detective = spur(157.5, at(36, 157.5), at(72, 157.5)),
	tower = spur(180, at(36, 180), at(80, 180)),
	mansion = spur(-90, Vector3.new(0, 0, 165), Vector3.new(0, 0, 45)),
	track = spur(-90, Vector3.new(0, 0, 165), Vector3.new(0, 0, 23), Vector3.new(-196, 0, 23)),
}
for _, k in { "hq", "password", "cottage", "weblab", "detective", "tower" } do STOPS[k].reverse = true end
local NAMES = {
	hq = "Cyber HQ", password = "Level 1: Password House", cottage = "Level 2: Cipher Cottage",
	mansion = "Level 3: The Mansion", weblab = "Level 4: The Web Lab", detective = "Level 5: The Detective Den",
	tower = "FINAL BOSS: The Tower", track = "Race track and pits (Level 6)",
}
local ORDER = { "hq", "password", "cottage", "mansion", "weblab", "detective", "tower", "track" }

local here = "stand"         -- the stop we're parked at (nil while driving)
local dest, path, facing      -- current trip
local back = 0                -- how many of the next points to reach in reverse
local from                    -- the last point reached
local speedCap = NORMAL
local idleToken = 0
local lastPos, lastMove = root.Position, os.clock()
root:SetNetworkOwner(nil)

local function route(from, to)
	local a, b = STOPS[from], STOPS[to]
	local pts = {}
	for i = #a.points - 1, 1, -1 do table.insert(pts, a.points[i]) end
	-- garden paths are too narrow to turn round in: reverse out to the hub ring first
	local back = a.reverse and #a.points - 2 or 0
	local d = ((b.angle - a.angle + 180) % 360) - 180
	local n = math.floor(math.abs(d) / 15)
	for i = 1, n do table.insert(pts, at(LANE, a.angle + d * i / (n + 1))) end
	for _, q in b.points do table.insert(pts, q) end
	return pts, back
end

local function passenger()
	local hum = seat.Occupant
	return hum and Players:GetPlayerFromCharacter(hum.Parent)
end

local function go(to)
	idleToken += 1
	path, back = route(here, to)
	dest, here, from = to, nil, root.Position
	lastPos, lastMove = root.Position, os.clock()
end

local function goHomeLater()
	idleToken += 1
	local my = idleToken
	task.delay(20, function()
		if my == idleToken and not seat.Occupant and not path and here ~= "stand" then go("stand") end
	end)
end

local function arrive()
	path, here = nil, dest
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	if here == "stand" then facing = standLook end
	local p = passenger()
	if p and here ~= "stand" then remotes.Toast:FireClient(p, "Arrived: " .. NAMES[here] .. ". Jump to get out.", "ok") end
	if not p then goHomeLater() end
end

RunService.Heartbeat:Connect(function()
	local v = root.AssemblyLinearVelocity
	if not path and not facing then
		-- parked: hold still, or it slowly slides off the raised edge of a garden path
		root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
		root.AssemblyAngularVelocity = Vector3.zero
		return
	end
	local look = root.CFrame.LookVector
	local fwd = Vector3.new(look.X, 0, look.Z).Unit
	if root.CFrame.UpVector.Y < 0.97 then root.CFrame = CFrame.lookAt(root.Position, root.Position + fwd) end
	if facing then -- turning on the spot at the stand
		local err = math.atan2(fwd:Cross(facing).Y, fwd:Dot(facing))
		if math.abs(err) < math.rad(3) then
			facing = nil
			root.AssemblyAngularVelocity = Vector3.zero
			return
		end
		root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, math.clamp(err * 3, -1.6, 1.6), 0)
		return
	end
	local pos = root.Position
	local target = path[1]
	local to = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	local last = #path == 1
	if to.Magnitude < (last and 1.5 or 3) then
		from = table.remove(path, 1)
		if back > 0 then back -= 1 end
		if #path == 0 then arrive() end
		return
	end
	-- stuck on something for 4 seconds: hop to the next point
	if (pos - lastPos).Magnitude > 1 then lastPos, lastMove = pos, os.clock()
	elseif os.clock() - lastMove > 4 then
		root.CFrame = CFrame.lookAt(target + Vector3.new(0, pos.Y, 0), target + Vector3.new(0, pos.Y, 0) + fwd)
		lastPos, lastMove = root.Position, os.clock()
		return
	end
	-- follow the line from the last point to this one, aiming 6 studs ahead (keeps it centred on paths)
	local seg = Vector3.new(target.X - from.X, 0, target.Z - from.Z)
	local aim = target
	if seg.Magnitude > 0.5 then
		local u = seg.Unit
		aim = from + u * math.clamp((pos - from):Dot(u) + 6, 0, seg.Magnitude)
	end
	local toAim = Vector3.new(aim.X - pos.X, 0, aim.Z - pos.Z)
	local rev = back > 0
	local heading = rev and -fwd or fwd
	local dir = toAim.Magnitude > 0.1 and toAim.Unit or to.Unit
	local err = math.atan2(heading:Cross(dir).Y, heading:Dot(dir))
	-- slow on short legs (garden paths, the roundabout), slower still in reverse
	local cap = rev and math.min(speedCap, 10) or seg.Magnitude < 50 and math.min(speedCap, speedCap == TURBO and 18 or 14) or speedCap
	local speed = 0
	if math.abs(err) < math.rad(70) then speed = cap * math.cos(err) ^ 2 end
	if last then speed = math.min(speed, to.Magnitude * 1.5 + 3) end
	root.AssemblyLinearVelocity = heading * speed + Vector3.new(0, v.Y, 0)
	-- pure pursuit: the turn rate that curves onto the aim point (or spin on the spot for big turns)
	local turn = math.abs(err) > math.rad(70) and math.sign(err) * 2 or 2 * math.max(speed, 6) * math.sin(err) / math.max(toAim.Magnitude, 3)
	root.AssemblyAngularVelocity = Vector3.new(0, math.clamp(turn, -2.5, 2.5), 0)
end)

-- the "Ride" prompt (made by Terminal on the TaxiScreen) also seats you
task.spawn(function()
	local pr = screen:WaitForChild("ProximityPrompt", 30)
	if not pr then return end
	pr.Triggered:Connect(function(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and not hum.SeatPart and not seat.Occupant and not path then seat:Sit(hum) end
	end)
end)

local rider
seat:GetPropertyChangedSignal("Occupant"):Connect(function()
	root:SetNetworkOwner(nil)
	local hum = seat.Occupant
	if hum then rider = hum idleToken += 1 return end
	local char = rider and rider.Parent
	rider = nil
	speedCap = NORMAL
	if char then task.defer(function() char:PivotTo(root.CFrame * CFrame.new(-(root.Size.X / 2 + 2.5), 1, 0)) end) end
	if not path then goHomeLater() end
end)

function Taxi.stopsText()
	local out = { "Stops (type: ride <stop>):" }
	for _, k in ORDER do table.insert(out, string.format("  %-10s %s", k, NAMES[k])) end
	return table.concat(out, "\n")
end

function Taxi.ride(p, name)
	local hum = seat.Occupant
	if not hum or hum.Parent ~= p.Character then return "Take a seat first: press E on the CyberCab." end
	if path or facing then return "Already driving, sit tight!" end
	local key = name and name:lower()
	if not key or not NAMES[key] then return "Unknown stop. Type 'stops'." end
	if key == here then return "We're already here!" end
	go(key)
	return "Destination: " .. NAMES[key] .. ". Buckle up!" .. (speedCap == TURBO and "  (TURBO)" or "")
end

function Taxi.turbo(arg)
	arg = arg and arg:lower()
	if arg == "on" then speedCap = TURBO return "TURBO ON. Hold on to something." end
	if arg == "off" then speedCap = NORMAL return "Turbo off. Back to the speed limit." end
	return "usage: turbo on|off"
end

return Taxi
