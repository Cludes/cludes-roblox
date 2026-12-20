-- Stage: terminals and in-world clues inside the buildings that have challenges built.
-- A terminal is a desk with a screen part tagged CC2Terminal; its Station attribute names the
-- shell station ("hq.desk", "1.desk", ...). Text here is static; per-server values are written
-- by the level's setup() at run time, and per-player values only ever appear in terminals.
return function(Kit, L)
	local S = Kit.stage("Stations")
	local C = Kit.C
	local CollectionService = game:GetService("CollectionService")

	-- Desk with a terminal. cf: floor point where the desk stands, LookVector toward the player.
	local function station(parent, cf: CFrame, sid: string, title: string, accent: Color3)
		local m = Kit.model(parent, "Station " .. sid)
		Kit.box(m, "Desk", Vector3.new(8, 0.4, 3.4), cf * CFrame.new(0, 3, 0), Color3.fromRGB(40, 42, 54), Enum.Material.SmoothPlastic)
		for _, sx in { -1, 1 } do
			Kit.box(m, "DeskLeg", Vector3.new(0.4, 2.8, 3), cf * CFrame.new(sx * 3.7, 1.4, 0), C.dark, Enum.Material.Metal)
		end
		Kit.box(m, "Stand", Vector3.new(0.5, 1.2, 0.5), cf * CFrame.new(0, 3.8, 0.6), C.dark, Enum.Material.Metal)
		Kit.box(m, "Bezel", Vector3.new(4.6, 3, 0.3), cf * CFrame.new(0, 5.6, 0.55), C.dark, Enum.Material.SmoothPlastic)
		local screen = Kit.box(m, "Screen", Vector3.new(4.2, 2.6, 0.1), cf * CFrame.new(0, 5.6, 0.36), Color3.fromRGB(6, 16, 20), Enum.Material.Neon)
		screen:SetAttribute("Station", sid)
		screen:SetAttribute("Title", title)
		CollectionService:AddTag(screen, "CC2Terminal")
		Kit.label2(screen, Enum.NormalId.Front, "TERMINAL", title .. "\npress E to use", accent, 0.4, { pps = 60, maxDistance = 60, smallColor = Color3.fromRGB(170, 255, 200) })
		Kit.ghost(Kit.box(m, "Keyboard", Vector3.new(3, 0.15, 1), cf * CFrame.new(0, 3.28, -0.7), C.dark, Enum.Material.SmoothPlastic))
		return m, screen
	end

	-- A wall notice with a heading and body text. cf: centre, LookVector out of the wall.
	local function notice(parent, cf: CFrame, w, h, head, body, accent)
		local p = Kit.box(parent, "Notice", Vector3.new(w, h, 0.2), cf, Color3.fromRGB(16, 20, 34), Enum.Material.SmoothPlastic)
		Kit.ghost(Kit.box(parent, "NoticeTrim", Vector3.new(w, 0.2, 0.25), cf * CFrame.new(0, h / 2 - 0.1, 0), accent, Enum.Material.Neon))
		local g = Kit.label2(p, Enum.NormalId.Front, head, body, accent, 0.24, { pps = 50, maxDistance = 80 })
		g:FindFirstChild("Small").TextXAlignment = Enum.TextXAlignment.Left
		return p
	end

	-- Cyber HQ: the hand-in desk facing the door, and a mission wall.
	local hqCf = CFrame.lookAt(L.Spawn.hq, L.Spawn.hq + Vector3.new(0, 0, -1))
	local hq = Kit.model(S, "Cyber HQ")
	station(hq, hqCf * CFrame.new(0, 0.3, 6), "hq.desk", "Cyber HQ mission desk", Color3.fromRGB(0, 230, 255))
	notice(hq, hqCf * CFrame.new(0, 9, 18.8), 24, 7, "MISSION DESK",
		"Hand in flags here: press E on the terminal, then type  submit CC2{...}\nType missions to see your next job and where it is.\nPress M for the city map. Ride the metro from any plaza.", Color3.fromRGB(0, 230, 255))

	-- Level 1: Welcome Desk.
	local p1, f1 = L.levelPos(1)
	local cf1 = CFrame.lookAt(p1, p1 + f1)
	local l1 = Kit.model(S, "L01 Welcome Desk")
	station(l1, cf1 * CFrame.new(0, 0.3, 8), "1.desk", "Welcome Desk visitor terminal", Color3.fromRGB(0, 190, 255))
	notice(l1, cf1 * CFrame.new(0, 9, 24.8), 18, 6, "NEW AGENTS START HERE",
		"1. Walk up to the terminal and press E.\n2. Type help and press Enter.\n3. Look around the files and find your visitor badge.", Color3.fromRGB(0, 190, 255))
	return "stations ok"
end
