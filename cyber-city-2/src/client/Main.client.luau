-- Cyber City 2 client: HUD, terminal window, map screen (M), beacons, waypoint beam, metro menu,
-- fades, toasts and district tint. It only displays what the server sends and sends back a line
-- of text or a small request; it decides nothing about progress.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local CC2 = ReplicatedStorage:WaitForChild("CC2")
local Layout = require(CC2:WaitForChild("Layout"))
local MapDraw = require(CC2:WaitForChild("MapDraw"))
local remotes = ReplicatedStorage:WaitForChild("CC2Remotes")
local Cmd, Req, Out = remotes:WaitForChild("Cmd"), remotes:WaitForChild("Req"), remotes:WaitForChild("Out")

local CYAN = Color3.fromRGB(0, 230, 255)
local MAGENTA = Color3.fromRGB(255, 40, 200)
local PANEL = Color3.fromRGB(10, 12, 24)

local gui = Instance.new("ScreenGui")
gui.Name = "CC2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- children draw over their parents (the map needs this)
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function corner(p, r) make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p) end
local function stroke(p, c, t) make("UIStroke", { Color = c, Thickness = t or 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p) end

-- State from the server ------------------------------------------------------------------------
local state = { status = {}, xp = 0, rank = "", next = nil }
local function labelOf(id: string): string
	if id == "F" then return "FINAL: Apex Tower" end
	if string.sub(id, 1, 1) == "B" then
		local d = Layout.Districts[tonumber(string.sub(id, 2))]
		return "BOSS " .. string.sub(id, 2) .. ": " .. d.boss
	end
	local lv = Layout.Levels[tonumber(id) or 0]
	return lv and ("LEVEL " .. id .. ": " .. lv.title) or tostring(id)
end

-- Toasts and fade ------------------------------------------------------------------------------
local toast = make("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -110), Size = UDim2.new(0, 560, 0, 44),
	BackgroundColor3 = PANEL, BackgroundTransparency = 0.1, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
	TextScaled = true, TextWrapped = true, Visible = false, ZIndex = 15, -- under an open terminal, map or menu
}, gui)
corner(toast)
stroke(toast, CYAN)
make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, toast)
local toastSerial = 0
local function showToast(text: string)
	toastSerial += 1
	local mine = toastSerial
	toast.Text = text
	toast.Visible = true
	task.delay(6, function()
		if toastSerial == mine then toast.Visible = false end
	end)
end
local fade = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 100, Active = false }, gui)

-- HUD ------------------------------------------------------------------------------------------
local hud = make("Frame", { Position = UDim2.new(0, 12, 0, 60), Size = UDim2.new(0, 330, 0, 78), BackgroundColor3 = PANEL, BackgroundTransparency = 0.15 }, gui)
corner(hud)
stroke(hud, MAGENTA)
local hudRank = make("TextLabel", { Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -20, 0, 22), BackgroundTransparency = 1, TextColor3 = CYAN, Font = Enum.Font.GothamBlack, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "Loading..." }, hud)
local hudNext = make("TextLabel", { Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 20), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, hud)
local mapButton = make("TextButton", { Position = UDim2.new(0, 10, 0, 52), Size = UDim2.new(0, 150, 0, 20), BackgroundColor3 = MAGENTA, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextScaled = true, Text = "MAP (M)" }, hud)
corner(mapButton, 6)
local clearButton = make("TextButton", { Position = UDim2.new(0, 168, 0, 52), Size = UDim2.new(0, 150, 0, 20), BackgroundColor3 = Color3.fromRGB(50, 54, 80), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, Text = "HIDE BEAM" }, hud)
corner(clearButton, 6)

-- Waypoint -------------------------------------------------------------------------------------
local wp = { id = nil :: string?, manual = false, beam = nil :: Beam?, a0 = nil :: Attachment?, a1 = nil :: Attachment?, bill = nil :: BillboardGui? }
local function entranceOf(id: string): BasePart?
	local city = workspace:FindFirstChild("City")
	if not city then return nil end
	for _, m in city:GetDescendants() do
		if m:IsA("Model") then
			local hit = false
			if id == "F" then hit = m:GetAttribute("Final") == true
			elseif string.sub(id, 1, 1) == "B" then hit = m:GetAttribute("Boss") == tonumber(string.sub(id, 2))
			else hit = m:GetAttribute("Level") == tonumber(id) end
			if hit then
				local shell = m:FindFirstChild("Shell")
				return shell and shell:FindFirstChild("Entrance") :: BasePart?
			end
		end
	end
	return nil
end
local function clearWaypoint()
	for _, k in { "beam", "a0", "a1", "bill" } do
		if wp[k] then wp[k]:Destroy() wp[k] = nil end
	end
	wp.id = nil
	clearButton.Text = "SHOW BEAM"
end
local function setWaypoint(id: string, manual: boolean)
	clearWaypoint()
	local target = entranceOf(id)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not target or not root then return end
	wp.id, wp.manual = id, manual
	wp.a0 = make("Attachment", { Name = "CC2WaypointA", Position = Vector3.new(0, -2.5, 0) }, root)
	wp.a1 = make("Attachment", { Name = "CC2WaypointB", Position = Vector3.new(0, 30, 0) }, target)
	wp.beam = make("Beam", {
		Attachment0 = wp.a0, Attachment1 = wp.a1, Color = ColorSequence.new(CYAN, MAGENTA), Width0 = 0.6, Width1 = 3,
		FaceCamera = true, LightEmission = 1, LightInfluence = 0, Segments = 20, CurveSize0 = 0, CurveSize1 = -40,
		Transparency = NumberSequence.new(0.15),
	}, target)
	wp.bill = make("BillboardGui", { Size = UDim2.new(0, 260, 0, 46), StudsOffset = Vector3.new(0, 14, 0), AlwaysOnTop = true, LightInfluence = 0 }, target)
	local t = make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = PANEL, BackgroundTransparency = 0.2, TextColor3 = CYAN, Font = Enum.Font.GothamBlack, TextScaled = true, Text = labelOf(id) }, wp.bill)
	corner(t)
	clearButton.Text = "HIDE BEAM"
end
clearButton.Activated:Connect(function()
	if wp.id then
		clearWaypoint()
		wp.manual = true
	elseif state.next then
		setWaypoint(state.next, false)
	end
end)
task.spawn(function()
	while true do
		task.wait(0.5)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if wp.id and root and wp.a1 then
			if (wp.a1.WorldPosition - Vector3.new(0, 30, 0) - root.Position).Magnitude < 14 then
				local id = wp.id -- clearWaypoint forgets it
				clearWaypoint()
				showToast("You have arrived: " .. labelOf(id) .. ". Walk in and use the terminal.")
			end
		end
	end
end)
player.CharacterAdded:Connect(function()
	task.wait(1)
	if wp.id then setWaypoint(wp.id, wp.manual) end
end)

-- Beacons --------------------------------------------------------------------------------------
local function refreshBeacons()
	local city = workspace:FindFirstChild("City")
	if not city then return end
	for _, b in city:GetDescendants() do
		if b:IsA("BasePart") and b.Name == "Beacon" then
			local s = state.status[b:GetAttribute("Beacon")]
			b.Transparency = (s == "available" or s == "found") and 0.45 or 1
		end
	end
end

-- Terminal -------------------------------------------------------------------------------------
local term = { station = nil :: string?, history = {} :: { string }, hpos = 0, cmds = {} :: { string } }
local tw = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.new(0.62, 0, 0.5, 0), BackgroundColor3 = Color3.fromRGB(4, 8, 12), BackgroundTransparency = 0.04, Visible = false, ZIndex = 20 }, gui)
corner(tw)
stroke(tw, CYAN, 2)
make("UISizeConstraint", { MinSize = Vector2.new(420, 260) }, tw)
local tTitle = make("TextLabel", { Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(1, -190, 0, 24), BackgroundTransparency = 1, TextColor3 = CYAN, Font = Enum.Font.Code, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, tw)
local tClose = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.new(0, 36, 0, 24), BackgroundColor3 = MAGENTA, Text = "X", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 21 }, tw)
corner(tClose, 6)
local tCopy = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -52, 0, 6), Size = UDim2.new(0, 120, 0, 24), BackgroundColor3 = Color3.fromRGB(40, 70, 100), Text = "COPY ALL", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, ZIndex = 21 }, tw)
corner(tCopy, 6)
local tScroll = make("ScrollingFrame", { Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 1, -80), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 10, ScrollBarImageColor3 = CYAN, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 21 }, tw)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, tScroll)
local tInput = make("TextBox", { Position = UDim2.new(0, 10, 1, -40), Size = UDim2.new(1, -20, 0, 30), BackgroundColor3 = Color3.fromRGB(14, 20, 30), TextColor3 = Color3.fromRGB(120, 255, 170), PlaceholderText = "type a command and press Enter (Ctrl+V pastes)", Font = Enum.Font.Code, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Text = "", ZIndex = 21 }, tw)
corner(tInput, 6)
make("UIPadding", { PaddingLeft = UDim.new(0, 8) }, tInput)

-- Output lines are TextBoxes, so a player can click and drag to select text in a line and copy it
-- (Ctrl+C). They behave like any text box for copying, but any edit is undone at once, so the
-- output cannot be changed. COPY ALL shows the whole session in one box, already selected.
local MAX_LINES = 400
local transcript: { string } = {}
local lineNo = 0
local function lockText(box: TextBox, text: string)
	box.Text = text
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if box.Text ~= text then box.Text = text end
	end)
end
local function atBottom(): boolean
	return tScroll.CanvasPosition.Y >= tScroll.AbsoluteCanvasSize.Y - tScroll.AbsoluteWindowSize.Y - 40
end
local function scrollBy(dy: number)
	local maxY = math.max(0, tScroll.AbsoluteCanvasSize.Y - tScroll.AbsoluteWindowSize.Y)
	tScroll.CanvasPosition = Vector2.new(0, math.clamp(tScroll.CanvasPosition.Y + dy, 0, maxY))
end
local function addLine(text: string)
	local stick = atBottom()
	lineNo += 1
	local color = Color3.fromRGB(200, 230, 220)
	if string.sub(text, 1, 2) == "> " then color = Color3.fromRGB(120, 255, 170)
	elseif string.find(text, "FLAG FOUND", 1, true) or string.find(text, "ACCEPTED", 1, true) then color = Color3.fromRGB(255, 220, 80)
	elseif string.find(text, "DENIED", 1, true) or string.find(text, "REFUSED", 1, true) or string.find(text, "LOCKED", 1, true) then color = Color3.fromRGB(255, 90, 110) end
	local box = make("TextBox", {
		Name = "Line", Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
		TextColor3 = color, Font = Enum.Font.Code, TextSize = 18, TextWrapped = true, MultiLine = true,
		TextXAlignment = Enum.TextXAlignment.Left, RichText = false, ClearTextOnFocus = false,
		LayoutOrder = lineNo, ZIndex = 21,
	}, tScroll)
	lockText(box, text)
	table.insert(transcript, text)
	if #transcript > MAX_LINES then
		table.remove(transcript, 1)
		for _, c in tScroll:GetChildren() do
			if c:IsA("TextBox") and c.LayoutOrder <= lineNo - MAX_LINES then c:Destroy() end
		end
	end
	-- Follow new output only if the player was already at the bottom (reading back is not interrupted).
	if stick then task.defer(function() tScroll.CanvasPosition = Vector2.new(0, 1e7) end) end
end
local function clearLines()
	for _, c in tScroll:GetChildren() do if c:IsA("TextBox") then c:Destroy() end end
	table.clear(transcript)
end

-- COPY ALL: the whole transcript in one read-only box, selected, ready for Ctrl+C.
local copyView = make("Frame", { Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 1, -80), BackgroundColor3 = Color3.fromRGB(8, 14, 20), Visible = false, ZIndex = 25 }, tw)
corner(copyView, 6)
make("TextLabel", { Size = UDim2.new(1, -100, 0, 22), Position = UDim2.new(0, 8, 0, 2), BackgroundTransparency = 1, Text = "All selected: press Ctrl+C (Cmd+C on a Mac) to copy.", TextColor3 = Color3.fromRGB(255, 220, 80), Font = Enum.Font.GothamBold, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26 }, copyView)
local copyDone = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 2), Size = UDim2.new(0, 80, 0, 22), BackgroundColor3 = MAGENTA, Text = "DONE", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 26 }, copyView)
corner(copyDone, 6)
local copyScroll = make("ScrollingFrame", { Position = UDim2.new(0, 4, 0, 28), Size = UDim2.new(1, -8, 1, -32), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 10, ScrollBarImageColor3 = CYAN, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 26 }, copyView)
local copyBox = make("TextBox", { Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(220, 240, 230), Font = Enum.Font.Code, TextSize = 18, TextWrapped = true, MultiLine = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, RichText = false, ClearTextOnFocus = false, ZIndex = 27 }, copyScroll)
local copyText = ""
copyBox:GetPropertyChangedSignal("Text"):Connect(function()
	if copyBox.Text ~= copyText then copyBox.Text = copyText end
end)
local function showCopy()
	copyText = table.concat(transcript, "\n")
	copyBox.Text = copyText
	copyView.Visible = true
	copyBox:CaptureFocus()
	copyBox.SelectionStart = 1
	copyBox.CursorPosition = #copyBox.Text + 1
end
tCopy.Activated:Connect(showCopy)
copyDone.Activated:Connect(function()
	copyView.Visible = false
	tInput:CaptureFocus()
end)

-- Command history (Up, or PREV on touch) and completion of the command name (Tab, or TAB).
local function recall(d: number)
	term.hpos = math.clamp(term.hpos + d, 1, #term.history + 1)
	tInput.Text = term.history[term.hpos] or ""
	tInput.CursorPosition = #tInput.Text + 1
end
local function complete()
	local text = string.gsub(tInput.Text, "\t", "")
	local word = string.match(text, "^(%S*)$")
	if word and #word > 0 then
		local hits = {}
		for _, c in term.cmds do if string.sub(c, 1, #word) == word then table.insert(hits, c) end end
		if #hits == 1 then text = hits[1] .. " " elseif #hits > 1 then addLine(table.concat(hits, "  ")) end
	end
	tInput.Text = text
	tInput.CursorPosition = #text + 1
end

local function closeTerminal(tellServer: boolean)
	if term.station and tellServer then Req:FireServer("close") end
	term.station = nil
	tw.Visible = false
	copyView.Visible = false
	tInput:ReleaseFocus()
end
tClose.Activated:Connect(function() closeTerminal(true) end)
tInput.FocusLost:Connect(function(enter, input)
	if enter and term.station then
		local text = tInput.Text
		tInput.Text = ""
		if #text > 0 then
			table.insert(term.history, text)
			if #term.history > 50 then table.remove(term.history, 1) end
			term.hpos = #term.history + 1
			Cmd:FireServer(term.station, string.sub(text, 1, 160))
		end
		task.defer(function() tInput:CaptureFocus() end)
	elseif input and input.KeyCode == Enum.KeyCode.Escape then
		closeTerminal(true)
	end
end)
UserInputService.InputBegan:Connect(function(input)
	if not tw.Visible then return end
	-- Scrolling keys work while typing: PageUp/PageDown by a page, Ctrl+Home/End to the ends.
	if input.KeyCode == Enum.KeyCode.PageUp or input.KeyCode == Enum.KeyCode.PageDown then
		scrollBy((input.KeyCode == Enum.KeyCode.PageUp and -0.9 or 0.9) * tScroll.AbsoluteWindowSize.Y)
		return
	elseif (input.KeyCode == Enum.KeyCode.Home or input.KeyCode == Enum.KeyCode.End) and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		scrollBy(input.KeyCode == Enum.KeyCode.Home and -1e7 or 1e7)
		return
	end
	if UserInputService:GetFocusedTextBox() ~= tInput then return end
	if input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.Down then
		recall(input.KeyCode == Enum.KeyCode.Up and -1 or 1)
	elseif input.KeyCode == Enum.KeyCode.Tab then
		task.defer(complete)
	end
end)

-- Touch: PREV and TAB buttons stand in for the Up and Tab keys, the terminal moves to the top
-- of the screen so the on-screen keyboard cannot cover it, and key names leave the labels.
local tPrev = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -78, 1, -40), Size = UDim2.new(0, 62, 0, 30), BackgroundColor3 = Color3.fromRGB(40, 70, 100), Text = "PREV", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, Visible = false, ZIndex = 22 }, tw)
local tTab = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 1, -40), Size = UDim2.new(0, 62, 0, 30), BackgroundColor3 = Color3.fromRGB(40, 70, 100), Text = "TAB", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, Visible = false, ZIndex = 22 }, tw)
tPrev.Activated:Connect(function() recall(-1) end)
tTab.Activated:Connect(complete)
local function applyLayout()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	mapButton.Text = touch and "MAP" or "MAP (M)"
	tPrev.Visible, tTab.Visible = touch, touch
	if touch then
		tw.AnchorPoint, tw.Position, tw.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 6), UDim2.new(0.96, 0, 0.56, 0)
		tInput.Size = UDim2.new(1, -160, 0, 30)
		tInput.PlaceholderText = "tap here to type a command"
	else
		tw.AnchorPoint, tw.Position, tw.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -16), UDim2.new(0.62, 0, 0.5, 0)
		tInput.Size = UDim2.new(1, -20, 0, 30)
		tInput.PlaceholderText = "type a command and press Enter (Ctrl+V pastes)"
	end
end
applyLayout()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(applyLayout)

-- Map screen -----------------------------------------------------------------------------------
local mapOverlay = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Visible = false, ZIndex = 30, Active = true }, gui)
local mapHolder = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.42, 0.5), Size = UDim2.fromScale(0.62, 0.92), BackgroundTransparency = 1, ZIndex = 31 }, mapOverlay)
local legend = make("TextLabel", {
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.76, 0.5), Size = UDim2.fromScale(0.22, 0.6), BackgroundColor3 = PANEL, BackgroundTransparency = 0.1,
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 18, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left, RichText = true, ZIndex = 31,
	Text = "<b>CITY MAP</b>\n\nClick a mission to set your waypoint beam.\n\n<font color=\"#4CD964\">Green</font>: handed in\n<font color=\"#FFFFFF\">White</font>: flag found, hand it in at HQ\nBright colour: available now (beacon on)\n<font color=\"#555566\">Grey</font>: locked\n\nM metro stops ride between districts.\nPress M or click outside the map to close.",
}, mapOverlay)
corner(legend)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 12) }, legend)
local function statusColor(id: string, base: Color3): (Color3?, string?)
	local s = state.status[id]
	if s == "handed" then return Color3.fromRGB(76, 217, 100), nil end
	if s == "found" then return Color3.fromRGB(255, 255, 255), nil end
	if s == "available" then return base:Lerp(Color3.new(1, 1, 1), 0.15), nil end
	return Color3.fromRGB(85, 85, 102), nil
end
local function openMap()
	for _, c in mapHolder:GetChildren() do c:Destroy() end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local canvas = MapDraw.draw(Layout, mapHolder, {
		here = root and root.Position or nil,
		status = function(id)
			local base = Layout.Core.color
			if id ~= "F" then
				if string.sub(id, 1, 1) == "B" then base = Layout.Districts[tonumber(string.sub(id, 2))].color
				else base = (Layout.levelDistrict(tonumber(id))).color end
			end
			return statusColor(id, base)
		end,
	})
	canvas.ZIndex = 31
	for _, f in canvas:GetChildren() do
		local id = f.Name == "F" and "F" or string.match(f.Name, "^L(%d+)$") or string.match(f.Name, "^(B%d)$")
		if id and f:IsA("Frame") then
			local b = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 10 }, f)
			b.Activated:Connect(function()
				setWaypoint(id, true)
				mapOverlay.Visible = false
				showToast("Waypoint set: " .. labelOf(id) .. ". Follow the beam.")
			end)
		end
	end
	mapOverlay.Visible = true
end
local function toggleMap()
	if mapOverlay.Visible then mapOverlay.Visible = false else openMap() end
end
mapOverlay.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		mapOverlay.Visible = false
	end
end)
mapButton.Activated:Connect(toggleMap)

-- The M key through the Input Action System (context made by the server in ReplicatedStorage).
task.spawn(function()
	local inputs = ReplicatedStorage:WaitForChild("CC2Inputs", 30)
	local action = inputs and inputs:WaitForChild("CityContext"):WaitForChild("MapAction")
	if action then
		action.Pressed:Connect(function()
			if UserInputService:GetFocusedTextBox() then return end
			toggleMap()
		end)
	end
end)

-- Metro menu -----------------------------------------------------------------------------------
local metro = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 380, 0, 470), BackgroundColor3 = PANEL, Visible = false, ZIndex = 40 }, gui)
corner(metro)
stroke(metro, CYAN, 2)
make("TextLabel", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Text = "METRO: where to?", TextColor3 = CYAN, Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 41 }, metro)
local metroList = make("Frame", { Position = UDim2.new(0, 14, 0, 50), Size = UDim2.new(1, -28, 1, -110), BackgroundTransparency = 1, ZIndex = 41 }, metro)
make("UIListLayout", { Padding = UDim.new(0, 6) }, metroList)
local metroClose = make("TextButton", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(0, 160, 0, 36), BackgroundColor3 = MAGENTA, Text = "Cancel", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 41 }, metro)
corner(metroClose, 6)
metroClose.Activated:Connect(function() metro.Visible = false end)
local function showMetro(data)
	for _, c in metroList:GetChildren() do if c:IsA("TextButton") then c:Destroy() end end
	for _, st in data.stops do
		if st.key ~= data.here then
			local d = Layout.ByKey[st.key]
			local b = make("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = d and d.color:Lerp(PANEL, 0.45) or Color3.fromRGB(40, 60, 90), Text = st.name, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, ZIndex = 42 }, metroList)
			corner(b, 6)
			b.Activated:Connect(function()
				metro.Visible = false
				Req:FireServer("metro", st.key)
			end)
		end
	end
	metro.Visible = true
end

-- District tint --------------------------------------------------------------------------------
local tint = Lighting:FindFirstChild("CC2DistrictTint") or make("ColorCorrectionEffect", { Name = "CC2DistrictTint" }, Lighting)
local currentDistrict = nil
task.spawn(function()
	while true do
		task.wait(0.5)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			local p = root.Position
			local found = nil
			for _, d in Layout.Districts do
				if math.abs(p.X - d.cx) <= Layout.HALF and math.abs(p.Z - d.cz) <= Layout.HALF then found = d end
			end
			if not found and math.abs(p.X) <= Layout.HALF and math.abs(p.Z) <= Layout.HALF then found = Layout.Core end
			if found ~= currentDistrict then
				currentDistrict = found
				local target = found and found.color:Lerp(Color3.new(1, 1, 1), 0.82) or Color3.new(1, 1, 1)
				TweenService:Create(tint, TweenInfo.new(1.5), { TintColor = target }):Play()
				if found then showToast("Entering " .. string.upper(found.name) .. "  |  " .. found.theme) end
			end
		end
	end
end)

-- Messages from the server ---------------------------------------------------------------------
Out.OnClientEvent:Connect(function(kind: string, data: any)
	if kind == "state" then
		state = data
		hudRank.Text = string.format("%s  |  %d XP", data.rank, data.xp)
		hudNext.Text = data.next and ("Next: " .. labelOf(data.next)) or "All missions complete!"
		refreshBeacons()
		if data.next and not wp.manual and wp.id ~= data.next then setWaypoint(data.next, false) end
	elseif kind == "open" then
		term.station = data.station
		term.cmds = data.cmds or {}
		table.sort(term.cmds)
		tTitle.Text = data.title
		clearLines()
		for _, l in data.lines do addLine(l) end
		tw.Visible = true
		copyView.Visible = false
		mapOverlay.Visible = false
		tInput:CaptureFocus()
	elseif kind == "out" then
		if data.station ~= term.station then return end
		if data.clear then clearLines() end
		for _, l in data.lines do addLine(l) end
	elseif kind == "close" then
		if data.reason then showToast(data.reason) end
		closeTerminal(false)
	elseif kind == "toast" then
		showToast(data)
	elseif kind == "metro" then
		showMetro(data)
	elseif kind == "fade" then
		TweenService:Create(fade, TweenInfo.new(0.5), { BackgroundTransparency = data and 0 or 1 }):Play()
	end
end)

Req:FireServer("state")
