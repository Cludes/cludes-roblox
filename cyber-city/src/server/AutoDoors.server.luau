-- AutoDoors: any part tagged AutoDoor slides along its own X axis (by its SlideX attribute)
-- while a player is standing near it, then slides shut.
local CS = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local doors = {}
for _, d in CS:GetTagged("AutoDoor") do
	local v = Instance.new("NumberValue")
	local base = d.CFrame
	v.Changed:Connect(function(t) d.CFrame = base * CFrame.new((d:GetAttribute("SlideX") or 3) * t, 0, 0) end)
	table.insert(doors, { part = d, base = base, value = v, open = false })
end

while true do
	for _, d in doors do
		local near = false
		for _, p in Players:GetPlayers() do
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - d.base.Position).Magnitude < 8 then near = true break end
		end
		if near ~= d.open then
			d.open = near
			TweenService:Create(d.value, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Value = near and 1 or 0 }):Play()
		end
	end
	task.wait(0.2)
end
