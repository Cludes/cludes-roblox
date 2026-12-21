--!strict
-- Binds terminal screens in the world (parts tagged CC2Terminal with a Station attribute) to the
-- shell. A player opens one with its ProximityPrompt; after that the client may send lines for
-- that one station only, while standing next to it. Every remote call is type-, length-, rate-
-- and proximity-checked here before the shell sees it.
local Terminals = {}

Terminals.REACH = 14 -- studs from the screen
local CollectionService = game:GetService("CollectionService")

function Terminals.start(deps)
	-- deps: { Shell (instance), Net, Rules, Progress (instance), CheatLog, remotes, send, pushState, onReq }
	local Net, CheatLog, shell, remotes, send = deps.Net, deps.CheatLog, deps.Shell, deps.remotes, deps.send
	local limiter = Net.limiter(4, 10)
	local reqLimiter = Net.limiter(2, 6)
	local spamNoted: { [Player]: number } = {}
	local screens: { [string]: BasePart } = {}

	local function noteSpam(player: Player, what: string)
		if (spamNoted[player] or 0) < os.clock() then
			spamNoted[player] = os.clock() + 10
			CheatLog.add(player, "spam", what)
		end
	end

	local function near(player: Player, part: BasePart): boolean
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		return root ~= nil and (root.Position - part.Position).Magnitude <= Terminals.REACH
	end

	local function open(player: Player, sid: string)
		local part = screens[sid]
		local st = shell.stations[sid]
		if not part or not st then return end
		local id = st.level.id
		local d = deps.Progress:get(player.UserId)
		if deps.Rules.isId(id) and d and deps.Rules.status(id, d) == "locked" then
			local nxt = deps.Rules.next(d)
			send(player, "toast", string.format("This terminal is locked for you. Your next mission is %s: type missions at Cyber HQ or open the MAP.", tostring(nxt)))
			return
		end
		shell:session(player).openAt = sid
		local lines = shell:open(player, sid)
		local names = {}
		for name in st.def.commands or {} do table.insert(names, name) end
		for _, n in { "help", "ls", "cd", "cat", "pwd", "clear", "whoami", "hint", "brief", "daily" } do table.insert(names, n) end
		send(player, "open", { station = sid, title = part:GetAttribute("Title") or sid, lines = lines, cmds = names })
	end
	Terminals.open = open

	-- The handler for Cmd, exported so the cheat suite can feed it bad input directly.
	local function onCmd(player: Player, sid: any, line: any)
		if not Net.allow(limiter, player) then noteSpam(player, "terminal lines too fast") return end
		if type(sid) ~= "string" or #sid > 40 or not string.match(sid, "^[%w_]+%.[%w_]+$") then
			CheatLog.add(player, "bad input", "station id " .. typeof(sid))
			return
		end
		local clean = Net.cleanLine(line)
		if not clean then
			CheatLog.add(player, "bad input", "terminal line " .. typeof(line) .. (type(line) == "string" and (" len " .. #line) or ""))
			return
		end
		local sess = shell:session(player)
		local part = screens[sid]
		if sess.openAt ~= sid or not part then
			CheatLog.add(player, "terminal not open", sid)
			return
		end
		if not near(player, part) then
			CheatLog.add(player, "far terminal", sid)
			sess.openAt = nil
			send(player, "close", { station = sid, reason = "You walked away from the terminal." })
			return
		end
		local lines, clear = shell:exec(player, sid, clean)
		send(player, "out", { station = sid, lines = lines, clear = clear })
	end
	Terminals.onCmd = onCmd

	local function onReq(player: Player, kind: any, arg: any)
		if not Net.allow(reqLimiter, player) then noteSpam(player, "requests too fast") return end
		local k = Net.cleanKey(kind)
		if k == "close" then
			shell:session(player).openAt = nil
		elseif k == "state" then
			deps.pushState(player.UserId)
		elseif k and deps.onReq and deps.onReq[k] then
			deps.onReq[k](player, arg)
		else
			CheatLog.add(player, "bad input", "request " .. tostring(k or typeof(kind)))
		end
	end
	Terminals.onReq = onReq

	local function bind(part: Instance)
		if not part:IsA("BasePart") then return end
		local sid = part:GetAttribute("Station")
		if type(sid) ~= "string" or not shell.stations[sid] then
			warn("[CC2] terminal without a known station: " .. part:GetFullName())
			return
		end
		screens[sid] = part
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Use terminal"
		prompt.ObjectText = tostring(part:GetAttribute("Title") or sid)
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
		prompt.Triggered:Connect(function(player)
			open(player, sid)
		end)
	end
	for _, p in CollectionService:GetTagged("CC2Terminal") do bind(p) end
	CollectionService:GetInstanceAddedSignal("CC2Terminal"):Connect(bind)

	remotes.Cmd.OnServerEvent:Connect(onCmd)
	remotes.Req.OnServerEvent:Connect(onReq)
	game:GetService("Players").PlayerRemoving:Connect(function(p)
		Net.forget(limiter, p)
		Net.forget(reqLimiter, p)
		spamNoted[p] = nil
	end)
	Terminals.screens = screens
end

return Terminals
