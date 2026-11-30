-- World: doors, alarms, lasers and traps in the level houses.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local W = {}
local city = workspace:WaitForChild("CyberCity")
W.toast = function() end

local doors = {}
local function openDoor(levelName)
	local door = city[levelName]:FindFirstChild("FrontDoor")
	if not door then return end
	local d = doors[door]
	if not d then
		local decor = {}
		for _, c in door:GetDescendants() do
			if c:IsA("BasePart") then table.insert(decor, { part = c, offset = door.CFrame:ToObjectSpace(c.CFrame) }) end
		end
		d = { base = door.CFrame, decor = decor, v = Instance.new("NumberValue"), token = 0 }
		d.v.Changed:Connect(function(t)
			local cf = d.base * CFrame.new(door:GetAttribute("SlideX") * t, 0, 0)
			door.CFrame = cf
			for _, x in d.decor do x.part.CFrame = cf * x.offset end
		end)
		doors[door] = d
	end
	d.token += 1
	local my = d.token
	TweenService:Create(d.v, TweenInfo.new(1), { Value = 1 }):Play()
	task.delay(15, function()
		if d.token == my then TweenService:Create(d.v, TweenInfo.new(1), { Value = 0 }):Play() end
	end)
end

local function flash(levelName)
	local light = city[levelName]:FindFirstChild("Light")
	if not light then return end
	local pl = light:FindFirstChildOfClass("PointLight")
	local c0, l0 = light.Color, pl.Color
	task.spawn(function()
		for i = 1, 8 do
			local red = i % 2 == 1
			light.Color = red and Color3.fromRGB(255, 30, 30) or c0
			pl.Color = red and Color3.fromRGB(255, 30, 30) or l0
			task.wait(0.3)
		end
		light.Color, pl.Color = c0, l0
	end)
end

function W.action(action, p)
	local kind, arg = action:match("^(%w+):(.+)$")
	if kind == "open" then
		openDoor(arg)
	elseif kind == "carkey" then
		require(script.Parent.Progress).giveKey(p, arg)
	else
		require(script.Parent.Tower).action(kind, arg, p)
	end
end

function W.trap(name, p)
	local char = p.Character
	if not char then return end
	if name == "pw-lockout" or name == "pw-router" then
		flash("PasswordHouse")
		char:PivotTo(city.PasswordHouse.TrapReset.CFrame)
		W.toast(p, "ALARM! Too many wrong passwords. You've been thrown out and locked out for 20 seconds.", "alarm")
	elseif name == "cage" then
		local cage = city.CipherCottage.Cage
		char:PivotTo(cage.CageSpot.CFrame)
		W.toast(p, "Three wrong codes. Enjoy the cage for 15 seconds.", "alarm")
		task.delay(15, function()
			if p.Parent and p.Character then p.Character:PivotTo(cage.CageExit.CFrame) end
		end)
	elseif name == "car-alarm" then
		W.toast(p, "CAR ALARM! Three wrong codes. The sniffer is locked for 20 seconds.", "alarm")
	elseif name == "taxi-eject" then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local weld = hum and hum.SeatPart and hum.SeatPart:FindFirstChild("SeatWeld")
		if weld then weld:Destroy() end
		W.toast(p, "Three wrong PINs. The CyberCab threw you out.", "alarm")
	else
		require(script.Parent.Tower).trap(name, p)
	end
end

-- Password House laser tripwires (sweep up and down; time your run)
local beams = {}
for _, b in city.PasswordHouse.Lasers:GetChildren() do table.insert(beams, { part = b, phase = b:GetAttribute("Phase") }) end
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for _, b in beams do
		local pos = b.part.Position
		b.part.Position = Vector3.new(pos.X, 3 + 2.4 * math.sin(t * 1.8 + b.phase), pos.Z)
	end
end)
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
local lastHit = {}
task.spawn(function()
	while true do
		local chars = {}
		for _, p in Players:GetPlayers() do if p.Character then table.insert(chars, p.Character) end end
		params.FilterDescendantsInstances = chars
		for _, b in beams do
			for _, hit in workspace:GetPartsInPart(b.part, params) do
				local p = Players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
				if p and os.clock() - (lastHit[p] or 0) > 1.5 then
					lastHit[p] = os.clock()
					flash("PasswordHouse")
					p.Character:PivotTo(city.PasswordHouse.TrapReset.CFrame)
					W.toast(p, "Tripwire! The lasers caught you. Time your run.", "alarm")
				end
			end
		end
		task.wait(0.05)
	end
end)

---------------- this server's secrets on the clues around town ----------------
-- Levels rolls new passwords and codes for every server; the clues have to match them.
local S = require(script.Parent.Levels).secrets
local C = require(script.Parent.Cipher)
local function setText(part, text)
	local label = part and part:FindFirstChildWhichIsA("TextLabel", true)
	if label then label.Text = text end
end
-- the name exactly as it appears in the password (passwords are case-sensitive)
setText(city.PasswordHouse:FindFirstChild("KennelPlaque", true), S.dog .. "\nadopted " .. S.year)
setText(city.PasswordHouse:FindFirstChild("RouterSticker", true), "NETGEAR-ish R7\nDefault login\nuser: admin\npass: " .. S.router)
setText(city.CipherCottage:FindFirstChild("Chalkboard", true),
	'Visitors, the door\ncode is:\n<font face="Code" size="25">' .. C.b64enc("code is " .. S.door) .. "</font>")
setText(city.CipherCottage:FindFirstChild("FamilyPhoto", true), "Grandma\n+ my " .. S.shift .. " favourite grandkids")
for _, note in city.Modern:GetDescendants() do
	if note:IsA("TextLabel") and note.Text:find("203.0.113.", 1, true) then note.Text = S.ip .. " ??" end
end
setText(city.Tower:FindFirstChild("Serial"), "SN " .. S.serial)
setText(city:FindFirstChild("LibraryPoster", true), "FEATURED BOOK\n" .. S.book)

-- the mansion's flag is a hologram inside the vault: standing next to it counts as finding it
local HOLO_RANGE = 7 -- only reaches inside the vault (the keypad outside is 11 studs away)
local holo = workspace:FindFirstChild("SmartHouse") and workspace.SmartHouse:FindFirstChild("FlagHolo", true)
if holo then
	task.spawn(function()
		while true do
			for _, p in Players:GetPlayers() do
				local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if root and workspace.SmartHouse:GetAttribute("VaultOpen") and (root.Position - holo.Position).Magnitude < HOLO_RANGE then require(script.Parent.Progress).earn(p, "BOSS") end
			end
			task.wait(1)
		end
	end)
end

return W
