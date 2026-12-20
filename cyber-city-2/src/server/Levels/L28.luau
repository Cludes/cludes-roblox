-- Level 28: Patch Works (Factory, week 7). The password is stored only as a hash, so it cannot be
-- read; but the program runs on your machine, so you can change the check itself.
local P = require(script.Parent.Parent.Puzzle)
local RevEng = require(script.Parent.Parent.RevEng)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return S:hex(0, "l28hash", 8), S:pick(0, "l28code", Secrets.Words)
end

-- Is line 3 (the check) patched to always pass?
local function bypassed(line: string): boolean
	local s = string.match(line, "^%s*(.-)%s*$") :: string
	return s == "if True:" or s == "if 1:" or s == "if 1 == 1:" or string.find(s, "!=", 1, true) ~= nil
end

local function programs(_, S)
	local hash, code = secret(S)
	return {
		["gate.py"] = {
			lines = {
				"# Gate control. The password is stored only as a hash, so nobody can read it.",
				"def open_gate(pw):",
				"    if hash(pw) == \"" .. hash .. "\":",
				"        print(\"GATE OPEN: code \" + CODE)",
				"    else:",
				"        print(\"ACCESS DENIED\")",
			},
			run = function(ctx, lines, args)
				if bypassed(lines[3]) then
					ctx:done("ran")
					return "GATE OPEN: code " .. code
				end
				local pw = args[1] or ""
				if string.format("%08x", Secrets.fnv(pw)) == hash then return "GATE OPEN: code " .. code end
				return "ACCESS DENIED"
			end,
		},
	}
end

local tools = RevEng.tools(programs)
return P.level({
	id = "28", slug = "patch", title = "Patch Works", week = 7,
	objective = "Change a program's logic (patch it) instead of guessing its password.",
	briefing = "The gate's password is only kept as a hash: you cannot read it or guess it. But the program runs here, on your machine.",
	lesson = "Any check that runs on the user's own computer can be changed by the user. That is why games, apps and websites must re-check everything on a server they control.",
	hints = {
		"cat gate.py, then run gate.py anything. The check is on line 3.",
		"patch gate.py 3 <new line> replaces line 3 in your copy. What condition is always true?",
		"patch gate.py 3 if True: then run gate.py x, then: open <code>",
	},
	station = "bench", user = "fitter",
	banner = "PATCH WORKS  |  gate bench\nThe gate program is gate.py. Tools: run, patch",
	help = "run <program> [args] runs it. patch <program> <line> <code> changes a line in your copy. open <code> opens the gate.",
	commands = { run = tools.run, patch = tools.patch },
	files = function(ctx, S) return { ["gate.py"] = RevEng.listing(programs(ctx, S)["gate.py"].lines) } end,
	answer = {
		cmd = "open", usage = "open <code>", need = "ran", needMsg = "The gate program has not given you a code yet.",
		check = function(S, _, args)
			local _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The gate grinds open. Type ls.",
		fail = "Wrong gate code.",
	},
	prize = { path = "yard/flag.txt", text = "In the patched gate's yard: a flag." },
	answers = function(S, uid)
		local _, code = secret(S)
		return { "patch gate.py 3 if True:; run gate.py x; open " .. code, "flag: " .. S:flag(uid, "28", "patch") }
	end,
})
