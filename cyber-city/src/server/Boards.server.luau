-- Boards: the mission board, leaderboard and rank ladder inside Cyber HQ.
local Levels = require(script.Parent:WaitForChild("Levels"))
local Progress = require(script.Parent:WaitForChild("Progress"))
local hq = workspace:WaitForChild("CyberCity"):WaitForChild("HQ")

local lines = {}
for _, m in Levels.missions do
	table.insert(lines, string.format("%-28s %-16s %4d XP", m.name, m.topic, m.xp))
	table.insert(lines, "   " .. m.where)
end
table.insert(lines, "")
table.insert(lines, "Use the terminal on the desk: 'help', 'missions', 'submit FLAG{...}'")
hq.MissionBoard:FindFirstChildOfClass("SurfaceGui").BG.List.Text = table.concat(lines, "\n")

local ranks = {}
for _, r in Progress.RANKS do table.insert(ranks, string.format("%4d XP   %s", r[1], r[2])) end
hq.RankLadder:FindFirstChildOfClass("SurfaceGui"):FindFirstChildOfClass("Frame").Rows.Text = table.concat(ranks, "\n")

local rows = hq.Leaderboard:FindFirstChildOfClass("SurfaceGui").BG.Rows
local function refresh()
	local out = {}
	for i, e in Progress.top(8) do
		table.insert(out, string.format("%d. %-16s %-13s %d", i, e.name, Progress.rankOf(e.xp), e.xp))
	end
	rows.Text = #out > 0 and table.concat(out, "\n") or "No hackers yet..."
end
Progress.Changed.Event:Connect(refresh)
refresh()
