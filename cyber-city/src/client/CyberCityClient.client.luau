-- CyberCityClient: HUD (rank + XP), missions panel (M), the hacking terminal window and toasts.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = RS:WaitForChild("CyberCityRemotes")

local C = {
	bg = Color3.fromRGB(8, 12, 18), panel = Color3.fromRGB(18, 24, 34), accent = Color3.fromRGB(0, 200, 255),
	green = Color3.fromRGB(90, 255, 150), text = Color3.fromRGB(230, 238, 245), dim = Color3.fromRGB(130, 145, 160),
	gold = Color3.fromRGB(255, 200, 60), red = Color3.fromRGB(235, 60, 60),
}
local gui = Instance.new("ScreenGui")
gui.Name = "CyberCityUI"; gui.ResetOnSpawn = false; gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

local function new(class, props)
	local o = Instance.new(class)
	for k, v in props do if k ~= "Parent" then o[k] = v end end
	o.Parent = props.Parent
	return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = o }) end
local function stroke(o, c, t) new("UIStroke", { Color = c, Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o }) end

---------------- HUD ----------------
local hud = new("Frame", { Size = UDim2.fromOffset(260, 92), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = C.bg, BackgroundTransparency = 0.15, Parent = gui })
corner(hud, 10); stroke(hud, C.accent, 1.5)
local rankLbl = new("TextLabel", { Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 6), BackgroundTransparency = 1, Text = "Script Kiddie",
	TextColor3 = C.accent, Font = Enum.Font.GothamBlack, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, Parent = hud })
local bar = new("Frame", { Size = UDim2.new(1, -20, 0, 10), Position = UDim2.fromOffset(10, 38), BackgroundColor3 = C.panel, Parent = hud })
corner(bar, 5)
local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.green, Parent = bar })
corner(fill, 5)
local xpLbl = new("TextLabel", { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 52), BackgroundTransparency = 1, Text = "0 XP",
	TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Parent = hud })
local flagLbl = new("TextLabel", { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 70), BackgroundTransparency = 1, Text = "Flags 0/0   [M] Missions",
	TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = hud })

---------------- missions panel ----------------
local panel = new("Frame", { Size = UDim2.fromOffset(520, 420), Position = UDim2.new(0.5, -260, 0.5, -210), BackgroundColor3 = C.bg, Visible = false, Parent = gui })
corner(panel, 12); stroke(panel, C.accent, 2)
new("TextLabel", { Size = UDim2.new(1, -60, 0, 40), Position = UDim2.fromOffset(16, 6), BackgroundTransparency = 1, Text = "MISSIONS",
	TextColor3 = C.accent, Font = Enum.Font.GothamBlack, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left, Parent = panel })
local mlist = new("ScrollingFrame", { Size = UDim2.new(1, -24, 1, -60), Position = UDim2.fromOffset(12, 50), BackgroundTransparency = 1, BorderSizePixel = 0,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6, Parent = panel })
new("UIListLayout", { Padding = UDim.new(0, 8), Parent = mlist })
local function renderMissions(missions)
	for _, ch in mlist:GetChildren() do if ch:IsA("Frame") then ch:Destroy() end end
	for _, m in missions do
		local card = new("Frame", { Size = UDim2.new(1, -8, 0, 92), BackgroundColor3 = C.panel, Parent = mlist })
		corner(card, 8); stroke(card, m.done and C.green or Color3.fromRGB(50, 60, 75), 1.5)
		new("TextLabel", { Size = UDim2.new(1, -110, 0, 24), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Text = m.name,
			TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
		new("TextLabel", { Size = UDim2.fromOffset(100, 24), Position = UDim2.new(1, -108, 0, 6), BackgroundTransparency = 1, Text = m.done and "DONE" or (m.xp .. " XP"),
			TextColor3 = m.done and C.green or C.gold, Font = Enum.Font.GothamBlack, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
		new("TextLabel", { Size = UDim2.new(1, -24, 0, 40), Position = UDim2.fromOffset(12, 30), BackgroundTransparency = 1, Text = m.brief, TextWrapped = true,
			TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = card })
		new("TextLabel", { Size = UDim2.new(1, -24, 0, 16), Position = UDim2.fromOffset(12, 70), BackgroundTransparency = 1, Text = m.topic .. "  |  " .. m.where,
			TextColor3 = C.accent, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	end
end

remotes.Progress.OnClientEvent:Connect(function(d)
	rankLbl.Text = d.rank
	if d.nextXp then
		local prev = d.prevXp or 0
		TweenService:Create(fill, TweenInfo.new(0.6), { Size = UDim2.fromScale((d.xp - prev) / (d.nextXp - prev), 1) }):Play()
		xpLbl.Text = d.xp .. " XP   (next: " .. d.nextRank .. " at " .. d.nextXp .. ")"
	else
		TweenService:Create(fill, TweenInfo.new(0.6), { Size = UDim2.fromScale(1, 1) }):Play()
		xpLbl.Text = d.xp .. " XP   (max rank!)"
	end
	flagLbl.Text = "Flags " .. d.flags .. "/" .. d.total .. "   [M] Missions"
	renderMissions(d.missions)
end)

---------------- toasts ----------------
local toasts = new("Frame", { Size = UDim2.new(0, 460, 0, 300), Position = UDim2.new(0.5, -230, 0, 120), BackgroundTransparency = 1, Parent = gui })
new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = toasts })
local KIND = { ok = C.green, alarm = C.red, rank = C.gold, info = C.accent }
remotes.Toast.OnClientEvent:Connect(function(text, kind)
	local big = kind == "rank"
	local t = new("TextLabel", { Size = UDim2.new(1, 0, 0, big and 56 or 42), BackgroundColor3 = C.bg, BackgroundTransparency = 0.05, Text = text, TextWrapped = true,
		TextColor3 = KIND[kind] or C.text, Font = Enum.Font.GothamBlack, TextSize = big and 26 or 16, Parent = toasts })
	corner(t); stroke(t, KIND[kind] or C.accent, 2)
	task.delay(big and 6 or 4.5, function()
		TweenService:Create(t, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.wait(0.45); t:Destroy()
	end)
end)

---------------- terminal ----------------
local term = new("Frame", { Size = UDim2.fromOffset(680, 440), Position = UDim2.new(0.5, -340, 0.5, -220), BackgroundColor3 = Color3.fromRGB(4, 8, 6), Visible = false, Parent = gui })
corner(term, 10); stroke(term, C.green, 2)
local titleBar = new("TextLabel", { Size = UDim2.new(1, -60, 0, 32), Position = UDim2.fromOffset(14, 4), BackgroundTransparency = 1, Text = "",
	TextColor3 = C.green, Font = Enum.Font.Code, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, Parent = term })
local closeB = new("TextButton", { Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -38, 0, 6), BackgroundColor3 = C.red, Text = "X", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14, Parent = term })
corner(closeB, 6)
local scroll = new("ScrollingFrame", { Size = UDim2.new(1, -24, 1, -86), Position = UDim2.fromOffset(12, 40), BackgroundTransparency = 1, BorderSizePixel = 0,
	CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 10, ScrollBarImageColor3 = C.green, Parent = term })
-- a read-only TextBox rather than a TextLabel, so players can select the output and copy it (Ctrl+C)
local out = new("TextBox", { Size = UDim2.new(1, -20, 0, 0), BackgroundTransparency = 1, Text = "", TextWrapped = true,
	TextEditable = false, ClearTextOnFocus = false, MultiLine = true,
	TextColor3 = C.green, Font = Enum.Font.Code, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = scroll })
local inputRow = new("Frame", { Size = UDim2.new(1, -24, 0, 34), Position = UDim2.new(0, 12, 1, -42), BackgroundColor3 = Color3.fromRGB(10, 20, 14), Parent = term })
corner(inputRow, 6)
new("TextLabel", { Size = UDim2.fromOffset(24, 34), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1, Text = ">", TextColor3 = C.green, Font = Enum.Font.Code, TextSize = 18, Parent = inputRow })
local box = new("TextBox", { Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(30, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "type 'help' and press Enter",
	PlaceholderColor3 = Color3.fromRGB(60, 120, 80), TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = inputRow })

-- size the output to its text by hand: an AutomaticSize label inside a ScrollingFrame stops growing
-- at the frame's height, which cut the output off and left nothing to scroll
local TextService = game:GetService("TextService")
local function layout()
	local w = math.max(50, scroll.AbsoluteSize.X - 20)
	local h = TextService:GetTextSize(out.Text, out.TextSize, out.Font, Vector2.new(w, 1e6)).Y + 8
	out.Size = UDim2.new(1, -20, 0, h)
	scroll.CanvasSize = UDim2.fromOffset(0, h)
end

local buffer, history, hpos = {}, {}, 0
local function print_(s)
	table.insert(buffer, s)
	while #buffer > 200 do table.remove(buffer, 1) end
	out.Text = table.concat(buffer, "\n")
	layout()
	task.defer(function() scroll.CanvasPosition = Vector2.new(0, scroll.AbsoluteCanvasSize.Y) end)
end
-- scrolling: the mouse wheel scrolls the terminal (not the camera) while it's open, wherever the
-- mouse is, and PageUp/PageDown scroll while you type
local CAS = game:GetService("ContextActionService")
local function scrollBy(dy)
	local max = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
	scroll.CanvasPosition = Vector2.new(0, math.clamp(scroll.CanvasPosition.Y + dy, 0, max))
end
local function wheel(_, state, input)
	if state == Enum.UserInputState.Change then scrollBy(-input.Position.Z * 60) end
	return Enum.ContextActionResult.Sink
end
local function closeTerm() term.Visible = false; box:ReleaseFocus(); CAS:UnbindAction("TerminalScroll") end
closeB.Activated:Connect(closeTerm)

remotes.OpenTerminal.OnClientEvent:Connect(function(title, banner)
	panel.Visible = false
	buffer = {}
	titleBar.Text = title
	print_(title .. "  --  connected")
	print_(banner)
	print_("")
	term.Visible = true
	CAS:BindActionAtPriority("TerminalScroll", wheel, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.MouseWheel)
	box:CaptureFocus()
end)

local busy = false
box.FocusLost:Connect(function(enter)
	if not enter or not term.Visible then return end
	local line = box.Text
	box.Text = ""
	if line:match("^%s*$") then box:CaptureFocus() return end
	table.insert(history, line); hpos = #history + 1
	print_("> " .. line)
	local cmd = line:match("^%s*(%S+)"):lower()
	if cmd == "clear" then buffer = {}; out.Text = ""; layout(); box:CaptureFocus() return end
	if cmd == "exit" then closeTerm() return end
	if busy then return end
	busy = true
	local ok, res = pcall(function() return remotes.Terminal:InvokeServer(line) end)
	busy = false
	print_(ok and tostring(res) or "Connection error.")
	print_("")
	if term.Visible then box:CaptureFocus() end
end)

UIS.InputBegan:Connect(function(input, processed)
	if term.Visible and (input.KeyCode == Enum.KeyCode.PageUp or input.KeyCode == Enum.KeyCode.PageDown) then
		scrollBy((input.KeyCode == Enum.KeyCode.PageUp and -0.8 or 0.8) * scroll.AbsoluteWindowSize.Y)
		return
	end
	if term.Visible and box:IsFocused() then
		if input.KeyCode == Enum.KeyCode.Up and #history > 0 then
			hpos = math.max(1, hpos - 1); box.Text = history[hpos]; box.CursorPosition = #box.Text + 1
		elseif input.KeyCode == Enum.KeyCode.Down and #history > 0 then
			hpos = math.min(#history + 1, hpos + 1); box.Text = history[hpos] or ""; box.CursorPosition = #box.Text + 1
		end
		return
	end
	if processed then return end
	if input.KeyCode == Enum.KeyCode.M then panel.Visible = not panel.Visible end
end)

-- close the terminal if you walk away
RunService.Heartbeat:Connect(function()
	if not term.Visible then return end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then closeTerm() end
end)
