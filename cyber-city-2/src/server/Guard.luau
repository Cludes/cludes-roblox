--!strict
-- Server-side movement sanity checks. Samples every character's root 4 times a second and flags
-- impossible speed or teleports to the cheat log. It never moves or punishes anyone.
-- Server-made moves (metro, respawn, test harness) open a short allowance window first.
local Guard = {}

Guard.SAMPLE = 0.25
Guard.WALK_SLACK = 1.6 -- times WalkSpeed, plus a little for slopes and lag
Guard.VEHICLE_SPEED = 220 -- seated in a vehicle seat
Guard.TELEPORT = 80 -- a single sample jump beyond this (horizontal) is a teleport
Guard.STRIKES = 3 -- consecutive fast samples before a speed flag

export type Verdict = "ok" | "fast" | "teleport"

-- Pure judgement of one sample. walkSpeed: the humanoid's WalkSpeed. seated: in a vehicle seat.
function Guard.judge(prev: Vector3, now: Vector3, dt: number, walkSpeed: number, seated: boolean): Verdict
	if dt <= 0 then return "ok" end
	local flat = Vector3.new(now.X - prev.X, 0, now.Z - prev.Z).Magnitude
	if flat > Guard.TELEPORT and not seated then return "teleport" end
	local limit = seated and Guard.VEHICLE_SPEED or (walkSpeed * Guard.WALK_SLACK + 4)
	if flat / dt > limit then return "fast" end
	-- Rising faster than any jump: flying.
	if (now.Y - prev.Y) / dt > 90 and not seated then return "fast" end
	return "ok"
end

local allowUntil: { [Player]: number } = {}
local state: { [Player]: { pos: Vector3, t: number, strikes: number } } = {}

-- Call before the server moves a player itself.
function Guard.allow(player: Player, seconds: number)
	allowUntil[player] = time() + seconds
	state[player] = nil
end

function Guard.start(CheatLog)
	local Players = game:GetService("Players")
	Players.PlayerRemoving:Connect(function(p)
		allowUntil[p] = nil
		state[p] = nil
	end)
	Players.PlayerAdded:Connect(function(p)
		p.CharacterAdded:Connect(function()
			Guard.allow(p, 3)
		end)
	end)
	for _, p in Players:GetPlayers() do
		p.CharacterAdded:Connect(function()
			Guard.allow(p, 3)
		end)
	end
	task.spawn(function()
		while true do
			task.wait(Guard.SAMPLE)
			local now = time()
			for _, p in Players:GetPlayers() do
				local char = p.Character
				local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 then
					local s = state[p]
					if (allowUntil[p] or 0) > now or not s then
						state[p] = { pos = root.Position, t = now, strikes = 0 }
					else
						local seat = hum.SeatPart
						local seated = seat ~= nil and seat:IsA("VehicleSeat")
						local v = Guard.judge(s.pos, root.Position, now - s.t, hum.WalkSpeed, seated)
						if v == "teleport" then
							CheatLog.add(p, "movement", string.format("teleport %.0f studs to (%.0f, %.0f, %.0f)", (root.Position - s.pos).Magnitude, root.Position.X, root.Position.Y, root.Position.Z))
							s.strikes = 0
						elseif v == "fast" then
							s.strikes += 1
							if s.strikes == Guard.STRIKES then
								CheatLog.add(p, "movement", string.format("impossible speed near (%.0f, %.0f, %.0f)", root.Position.X, root.Position.Y, root.Position.Z))
							end
						else
							s.strikes = 0
						end
						s.pos, s.t = root.Position, now
					end
				end
			end
		end
	end)
end

return Guard
