--!strict
-- The cyber suit: a reward for beating the first boss (Uplink Tower). A rack inside Cyber HQ
-- toggles it. The suit is neon armour welded onto the avatar: a visor, a chest plate with glow
-- strips and shoulder pads. It works on R15 and R6 avatars and comes back after a respawn.
-- Purely cosmetic: massless, no collision, no effect on movement.
local Suit = {}

Suit.UNLOCK = "B1"
local CYAN, PINK = Color3.fromRGB(0, 230, 255), Color3.fromRGB(255, 40, 200)

local function piece(char: Model, on: BasePart, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material)
	local p = Instance.new("Part")
	p.Name = "SuitPiece"
	p.Size = size
	p.CFrame = on.CFrame * offset
	p.Color = color
	p.Material = material
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = on, p
	w.Parent = p
	p.Parent = char:FindFirstChild("CC2Suit")
end

function Suit.wear(char: Model)
	if char:FindFirstChild("CC2Suit") then return end
	local f = Instance.new("Folder")
	f.Name = "CC2Suit"
	f.Parent = char
	local head = char:FindFirstChild("Head") :: BasePart?
	local torso = (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")) :: BasePart?
	if head then
		local s = head.Size
		piece(char, head, Vector3.new(s.X * 1.05, s.Y * 0.22, 0.12), CFrame.new(0, s.Y * 0.08, -s.Z / 2 - 0.06), CYAN, Enum.Material.Neon)
	end
	if torso then
		local s = torso.Size
		piece(char, torso, Vector3.new(s.X * 0.9, s.Y * 0.8, 0.2), CFrame.new(0, 0, -s.Z / 2 - 0.1), Color3.fromRGB(24, 26, 36), Enum.Material.Metal)
		piece(char, torso, Vector3.new(s.X * 0.08, s.Y * 0.7, 0.08), CFrame.new(-s.X * 0.3, 0, -s.Z / 2 - 0.24), PINK, Enum.Material.Neon)
		piece(char, torso, Vector3.new(s.X * 0.08, s.Y * 0.7, 0.08), CFrame.new(s.X * 0.3, 0, -s.Z / 2 - 0.24), PINK, Enum.Material.Neon)
		piece(char, torso, Vector3.new(s.X * 0.9, 0.1, 0.08), CFrame.new(0, s.Y * 0.25, -s.Z / 2 - 0.24), CYAN, Enum.Material.Neon)
	end
	for _, name in { "LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm" } do
		local arm = char:FindFirstChild(name) :: BasePart?
		if arm then
			local s = arm.Size
			local r6 = name == "Left Arm" or name == "Right Arm"
			local top = (r6 and 0.4 or 0.3) * s.Y
			piece(char, arm, Vector3.new(s.X * 1.25, 0.35, s.Z * 1.25), CFrame.new(0, top, 0), Color3.fromRGB(24, 26, 36), Enum.Material.Metal)
			piece(char, arm, Vector3.new(s.X * 1.3, 0.1, s.Z * 1.3), CFrame.new(0, top - 0.2, 0), CYAN, Enum.Material.Neon)
		end
	end
end

function Suit.remove(char: Model)
	local f = char:FindFirstChild("CC2Suit")
	if f then f:Destroy() end
end

-- deps: Layout, Progress, send
function Suit.start(deps)
	local Players = game:GetService("Players")
	local wearing: { [Player]: boolean } = {}
	local hq = deps.Layout.Spawn.hq

	-- The rack: a frame with a glowing suit silhouette, inside HQ on the west side.
	local rack = Instance.new("Model")
	rack.Name = "Suit Rack"
	local function bit(name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, CFrame.new(pos), color, material
		p.Anchored = true
		p.Parent = rack
		return p
	end
	local at = hq + Vector3.new(-32, 0, 0)
	local frame = bit("Frame", Vector3.new(4, 0.4, 2), at + Vector3.new(0, 0.2, 0), Color3.fromRGB(40, 40, 50), Enum.Material.Metal)
	bit("Pole", Vector3.new(0.4, 7, 0.4), at + Vector3.new(0, 3.9, 0), Color3.fromRGB(40, 40, 50), Enum.Material.Metal)
	local suit = bit("SuitGlow", Vector3.new(2.2, 3, 0.4), at + Vector3.new(0, 4.6, -0.3), CYAN, Enum.Material.Neon)
	suit.Transparency = 0.3
	suit.CanCollide = false
	rack.PrimaryPart = frame
	rack.Parent = workspace
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Wear or remove"
	prompt.ObjectText = "Cyber suit"
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = suit

	prompt.Triggered:Connect(function(player)
		local d = deps.Progress:get(player.UserId)
		if not d or not (d.handed[Suit.UNLOCK] or d.found[Suit.UNLOCK]) then
			deps.send(player, "toast", "The cyber suit unlocks when you beat your first boss, Uplink Tower.")
			return
		end
		local char = player.Character
		if not char then return end
		if wearing[player] then
			wearing[player] = nil
			Suit.remove(char)
			deps.send(player, "toast", "Cyber suit off.")
		else
			wearing[player] = true
			Suit.wear(char)
			deps.send(player, "toast", "Cyber suit on. It stays on until you take it off here.")
		end
	end)
	local function hook(p: Player)
		p.CharacterAdded:Connect(function(char)
			if wearing[p] then
				char:WaitForChild("HumanoidRootPart", 10)
				task.wait(0.5)
				Suit.wear(char)
			end
		end)
	end
	Players.PlayerAdded:Connect(hook)
	for _, p in Players:GetPlayers() do hook(p) end
	Players.PlayerRemoving:Connect(function(p) wearing[p] = nil end)
end

return Suit
