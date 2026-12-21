-- Tests for ServerScriptService.CC2.Shell with fake players, a fake progress and a tiny level.
return function(t)
	local SSS = game:GetService("ServerScriptService")
	local Shell = require(SSS.CC2.Shell:Clone())
	local Rules = require(SSS.CC2.Rules:Clone())
	local Secrets = require(SSS.CC2.Secrets:Clone())
	local expect = t.expect

	local function make()
		local log = {}
		local data = {}
		local progress = {
			get = function(_, uid)
				data[uid] = data[uid] or { xp = 0, found = {}, handed = {}, hints = {}, bonus = {} }
				return data[uid]
			end,
			mark = function() end,
		}
		local level = {
			id = "1", slug = "test", title = "Test", hints = { "one", "two", "three" },
			week = 1, briefing = "Find the badge.", objective = "Read files.",
			stations = {
				desk = {
					fs = function()
						return {
							["a.txt"] = { read = function(c) c:done("a") return "go to dir" end },
							dir = { ["b.txt"] = { read = function(c)
								if not c:need("a") then return nil end
								c:reveal()
								return "badge"
							end } },
						}
					end,
				},
			},
		}
		local shell = Shell.new({
			Rules = Rules, Secrets = Secrets.new("unit"), Progress = progress, Levels = { ["1"] = level },
			CheatLog = { add = function(p, kind, detail) table.insert(log, { uid = p.UserId, kind = kind, detail = detail }) end, list = function() return {} end },
			creatorId = 100, Weeks = { "First Flags" },
		})
		return shell, log, data
	end
	local function run(shell, p, line)
		local out = shell:exec(p, "1.desk", line)
		return table.concat(out, "\n")
	end
	local alice, owner = { UserId = 1, Name = "Alice" }, { UserId = 100, Name = "Owner" }

	-- Quoted words stay together.
	t.test("tokens keep quoted words together", function()
		expect.deepEqual(Shell.tokens('login "john smith" pass'), { "login", "john smith", "pass" })
	end)

	-- ls lists files and folders (folders end in /).
	t.test("ls lists files and folders", function()
		local shell = make()
		expect.contains(run(shell, alice, "ls"), "dir/")
		expect.contains(run(shell, alice, "ls"), "a.txt")
	end)

	-- cd moves and cd .. comes back.
	t.test("cd and pwd move between folders", function()
		local shell = make()
		run(shell, alice, "cd dir")
		expect.contains(run(shell, alice, "pwd"), "/dir")
		run(shell, alice, "cd ..")
		expect.contains(run(shell, alice, "pwd"), "/")
		expect.contains(run(shell, alice, "cd nowhere"), "not a directory")
	end)

	-- Skipping a step is refused and logged, and reveals nothing.
	t.test("skipping a step is refused and logged", function()
		local shell, log, data = make()
		local out = run(shell, alice, "cat dir/b.txt")
		expect.contains(out, "DENIED")
		expect.falsy(string.find(out, "CC2{", 1, true))
		expect.equal(log[1].kind, "skipped step")
		expect.falsy(data[1] and data[1].found["1"])
	end)

	-- Doing the steps in order reveals the flag and records proof.
	t.test("steps in order reveal the flag with proof", function()
		local shell, _, data = make()
		run(shell, alice, "cat a.txt")
		local out = run(shell, alice, "cat dir/b.txt")
		expect.contains(out, "CC2{test_")
		expect.truthy(shell:session(alice).revealed["1"])
		expect.truthy(data[1].found["1"])
	end)

	-- Steps are per player: one player's progress does not open the door for another.
	t.test("steps are per player", function()
		local shell = make()
		run(shell, alice, "cat a.txt")
		local bob = { UserId = 2, Name = "Bob" }
		expect.contains(run(shell, bob, "cat dir/b.txt"), "DENIED")
	end)

	-- Owner commands are refused for everyone else, and logged.
	t.test("owner commands are refused for others", function()
		local shell, log = make()
		expect.contains(run(shell, alice, "secrets"), "permission denied")
		expect.contains(run(shell, alice, "cheatlog"), "permission denied")
		expect.equal(log[1].kind, "owner command")
	end)

	-- The owner can run them.
	t.test("owner commands work for the owner", function()
		local shell = make()
		expect.falsy(string.find(run(shell, owner, "cheatlog"), "permission denied", 1, true))
	end)

	-- Hints come one at a time and are remembered.
	t.test("hint gives the next hint each time", function()
		local shell, _, data = make()
		expect.contains(run(shell, alice, "hint"), "Hint 1 of 3")
		expect.contains(run(shell, alice, "hint"), "Hint 2 of 3")
		expect.equal(data[1].hints["1"], 2)
	end)

	-- Unknown commands are explained, not errors.
	t.test("unknown commands say command not found", function()
		local shell = make()
		expect.contains(run(shell, alice, "rm -rf /"), "command not found")
	end)

	-- Leaving and rejoining the server does not clear a lockout.
	t.test("lockout survives forgetting the session", function()
		local shell = make()
		shell:lock(alice, "1.desk", 30)
		shell:forget(alice)
		expect.contains(run(shell, alice, "ls"), "LOCKED OUT")
	end)

	-- Forgetting the session does clear earned steps (they must be earned again).
	t.test("forgetting the session clears steps", function()
		local shell = make()
		run(shell, alice, "cat a.txt")
		shell:forget(alice)
		expect.contains(run(shell, alice, "cat dir/b.txt"), "DENIED")
	end)

	-- A lockout refuses everything until it expires.
	t.test("lockout blocks commands", function()
		local shell = make()
		shell:lock(alice, "1.desk", 30)
		expect.contains(run(shell, alice, "ls"), "LOCKED OUT")
	end)

	-- The briefing shows the first time a job's terminal opens, not every time, and brief repeats it.
	t.test("briefing shows once per session and on brief", function()
		local shell = make()
		local p = { UserId = 7, Name = "Seven" }
		local first = table.concat(shell:open(p, "1.desk"), "\n")
		expect.truthy(string.find(first, "MISSION: Test", 1, true) ~= nil)
		expect.truthy(string.find(first, "course week 1: First Flags", 1, true) ~= nil)
		expect.truthy(string.find(first, "Goal: Read files.", 1, true) ~= nil)
		local again = table.concat(shell:open(p, "1.desk"), "\n")
		expect.equal(string.find(again, "MISSION", 1, true), nil)
		expect.truthy(string.find(run(shell, p, "brief"), "Find the badge.", 1, true) ~= nil)
	end)
end
