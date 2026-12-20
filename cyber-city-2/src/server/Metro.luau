--!strict
-- The metro: a ticket kiosk at every district plaza and at the spawn plaza. Using one shows the
-- stop list; picking a stop fades the screen and the server moves the player there (the movement
-- guard is told first, so the ride is not flagged).
local Metro = {}

Metro.COOLDOWN = 4

function Metro.start(deps)
	-- deps: { send, Guard, CheatLog, Layout }
	local stops: { [string]: { name: string, pad: BasePart } } = {}
	local kiosks: { BasePart } = {}
	local lastRide: { [Player]: number } = {}
	local order = {}
	for _, st in deps.Layout.metroStops() do table.insert(order, { key = st.key, name = st.name }) end

	for _, m in workspace.City:GetDescendants() do
		if m:IsA("Model") and m.Name == "MetroStop" then
			local key = m:GetAttribute("Stop")
			local pad = m:FindFirstChild("Pad") :: BasePart?
			local kiosk = m:FindFirstChild("Kiosk") :: BasePart?
			if type(key) == "string" and pad and kiosk then
				local name = key
				for _, o in order do if o.key == key then name = o.name end end
				stops[key] = { name = name, pad = pad }
				table.insert(kiosks, kiosk)
				local prompt = Instance.new("ProximityPrompt")
				prompt.ActionText = "Ride the metro"
				prompt.ObjectText = "Metro: " .. name
				prompt.HoldDuration = 0
				prompt.MaxActivationDistance = 10
				prompt.RequiresLineOfSight = false
				prompt.Parent = kiosk
				prompt.Triggered:Connect(function(player)
					deps.send(player, "metro", { here = key, stops = order })
				end)
			end
		end
	end

	local function nearKiosk(player: Player): boolean
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then return false end
		for _, k in kiosks do
			if (k.Position - root.Position).Magnitude <= 14 then return true end
		end
		return false
	end

	-- Request handler for ("metro", stopKey).
	function Metro.ride(player: Player, arg: any)
		if type(arg) ~= "string" or not stops[arg] then
			deps.CheatLog.add(player, "bad input", "metro stop " .. typeof(arg))
			return
		end
		if not nearKiosk(player) then
			deps.CheatLog.add(player, "far kiosk", "metro ride requested away from a kiosk")
			return
		end
		if (lastRide[player] or -1e9) + Metro.COOLDOWN > os.clock() then return end
		lastRide[player] = os.clock()
		local char = player.Character
		if not char then return end
		deps.send(player, "fade", true)
		task.wait(0.7)
		deps.Guard.allow(player, 3)
		local pad = stops[arg].pad
		char:PivotTo(pad.CFrame * CFrame.new(0, 3.5, -7)) -- in front of the shelter, facing the street
		task.wait(0.3)
		deps.send(player, "fade", false)
		deps.send(player, "toast", "Metro: arrived at " .. stops[arg].name .. ".")
	end
	game:GetService("Players").PlayerRemoving:Connect(function(p) lastRide[p] = nil end)
	return Metro.ride
end

return Metro
