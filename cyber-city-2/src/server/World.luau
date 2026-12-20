-- Writes per-server clue text into the world at server start. Clue parts are built by
-- build/Stations.luau with names starting "Clue_" inside workspace.City.Stations.<model>.
-- Only shared (per-server) values go here; per-player values stay inside terminals.
local World = {}

function World.part(city: Instance, model: string, clue: string): BasePart?
	local stations = city:FindFirstChild("Stations")
	local m = stations and stations:FindFirstChild(model)
	return m and m:FindFirstChild(clue, true) :: BasePart?
end

function World.set(city: Instance, model: string, clue: string, text: string)
	local p = World.part(city, model, clue)
	assert(p, "missing clue " .. model .. "." .. clue)
	for _, t in p:GetDescendants() do
		if t:IsA("TextLabel") and t.Name == "Text" then t.Text = text end
	end
end

return World
