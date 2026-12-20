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

	-- A clue plaque: text on its front face. No collision, but raycasts still see it (sight checks).
	local function clue(parent, name: string, cf: CFrame, w: number, h: number, bg: Color3, fg: Color3, text: string?)
		local p = Kit.box(parent, name, Vector3.new(w, h, 0.12), cf, bg, Enum.Material.SmoothPlastic, { CanCollide = false, CanTouch = false, CastShadow = false })
		Kit.label(p, Enum.NormalId.Front, text or "...", { color = fg, font = Enum.Font.GothamBold, pps = 80, maxDistance = 60, pad = 0.05 })
		return p
	end
	local LEFT, RIGHT = CFrame.Angles(0, -math.pi / 2, 0), CFrame.Angles(0, math.pi / 2, 0) -- face +X / -X
	local function buildingCf(n: number): CFrame
		local p, f = L.levelPos(n)
		return CFrame.lookAt(p, p + f)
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
	-- Level 2: Sticky Note Office. Nameplate and pet photo on the desk, IT policy on the left wall.
	local cf2 = buildingCf(2)
	local l2 = Kit.model(S, "L02 Sticky Note Office")
	local d2 = cf2 * CFrame.new(0, 0.3, 8)
	station(l2, d2, "2.pc", "Office PC (locked)", Color3.fromRGB(0, 190, 255))
	clue(l2, "Clue_Nameplate", d2 * CFrame.new(-3, 3.65, -1.3), 2.6, 0.9, Color3.fromRGB(40, 32, 20), Color3.fromRGB(255, 220, 140))
	clue(l2, "Clue_Photo", d2 * CFrame.new(2.9, 4, -0.6), 1.7, 1.5, Color3.fromRGB(230, 225, 210), Color3.fromRGB(30, 30, 40))
	notice(l2, cf2 * CFrame.new(-24.8, 8, 0) * LEFT, 12, 5, "IT POLICY", "Usernames are your first initial plus your surname, all lower case.\nExample: Jo Smith logs in as jsmith.", Color3.fromRGB(0, 190, 255))

	-- Level 3: Default Login Depot. Router with its model label on the desk, manual on the left wall.
	local cf3 = buildingCf(3)
	local l3 = Kit.model(S, "L03 Default Login Depot")
	local d3 = cf3 * CFrame.new(0, 0.3, 8)
	station(l3, d3, "3.router", "NETLINK router console", Color3.fromRGB(0, 190, 255))
	Kit.box(l3, "Router", Vector3.new(2.4, 0.8, 1.6), d3 * CFrame.new(2.7, 3.6, 0), C.dark, Enum.Material.SmoothPlastic, { CanCollide = false })
	clue(l3, "Clue_RouterLabel", d3 * CFrame.new(2.7, 3.6, -0.83), 2.2, 0.7, Color3.fromRGB(210, 210, 210), Color3.fromRGB(20, 20, 20))
	clue(l3, "Clue_Manual", cf3 * CFrame.new(-24.8, 7.5, 2) * LEFT, 10, 8, Color3.fromRGB(245, 240, 225), Color3.fromRGB(20, 20, 30))

	-- Level 4: Lockout Gym. Locker keypad, whiteboard with the PIN rule, a row of lockers.
	local cf4 = buildingCf(4)
	local l4 = Kit.model(S, "L04 Lockout Gym")
	station(l4, cf4 * CFrame.new(0, 0.3, 8), "4.locker", "Locker 07 keypad", Color3.fromRGB(0, 190, 255))
	clue(l4, "Clue_Whiteboard", cf4 * CFrame.new(24.8, 8, 0) * RIGHT, 12, 6, Color3.fromRGB(245, 245, 245), Color3.fromRGB(20, 40, 120))
	for i = 0, 9 do
		local x = -20 + i * 2.6 + (i >= 5 and 14 or 0)
		Kit.box(l4, "Locker", Vector3.new(2.5, 7, 2), cf4 * CFrame.new(x, 0.3 + 3.5, 23.4), i == 7 and Color3.fromRGB(255, 120, 40) or Color3.fromRGB(70, 90, 120), Enum.Material.Metal)
	end

	-- Level 5: Reset Desk. The FriendFeed screen on the left wall.
	local cf5 = buildingCf(5)
	local l5 = Kit.model(S, "L05 Reset Desk")
	station(l5, cf5 * CFrame.new(0, 0.3, 8), "5.desk", "Account recovery terminal", Color3.fromRGB(0, 190, 255))
	clue(l5, "Clue_Feed", cf5 * CFrame.new(-24.8, 8.5, 0) * LEFT, 16, 8, Color3.fromRGB(14, 18, 40), Color3.fromRGB(120, 200, 255))

	-- Boss 1: Uplink Tower. Lobby kiosk near the door, admin desk at the back with a sticky note
	-- and the two-factor phone, the founding poster on the left wall.
	local pb, fb = L.slot(L.Districts[1], 6)
	local cfb = CFrame.lookAt(pb, pb + fb)
	local b1 = Kit.model(S, "B1 Uplink Tower")
	station(b1, cfb * CFrame.new(-12, 0.3, -8), "B1.lobby", "Uplink lobby kiosk", Color3.fromRGB(0, 190, 255))
	local da = cfb * CFrame.new(10, 0.3, 12)
	station(b1, da, "B1.admin", "Uplink admin terminal", Color3.fromRGB(255, 80, 80))
	clue(b1, "Clue_Sticky", da * CFrame.new(-3, 3.75, -1.2), 1.3, 1.1, Color3.fromRGB(255, 235, 90), Color3.fromRGB(30, 30, 30))
	clue(b1, "Clue_Phone", da * CFrame.new(3, 3.95, -0.7), 1.5, 1.5, Color3.fromRGB(8, 10, 14), Color3.fromRGB(120, 255, 160))
	clue(b1, "Clue_Poster", cfb * CFrame.new(-24.8, 8, 4) * LEFT, 10, 6, Color3.fromRGB(10, 30, 50), Color3.fromRGB(0, 200, 255))
	return "stations ok"
end
