-- Boss 6: Smokestack (Factory, week 7 and 10). strings finds a hidden maintenance program; patching
-- its check makes it run; its output is scrambled with the Transformation Plant's algorithm.
local P = require(script.Parent.Parent.Puzzle)
local RevEng = require(script.Parent.Parent.RevEng)
local F = require(script.Parent.Parent.Forensic)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return S:pick(0, "b6code", Secrets.Words), string.format("%02d:%02d", S:int(0, "b6h", 0, 23), S:int(0, "b6m", 0, 59))
end
local function scrambled(word: string): string
	local codes = {}
	for i = 1, #word do table.insert(codes, tostring(string.byte(word, i) + (i - 1))) end
	return table.concat(codes, " ")
end

local function programs(_, S)
	local code, time = secret(S)
	return {
		["vent.py"] = {
			lines = {
				"# Vent control. Opens only for the night shift at the right minute.",
				"def vent(shift):",
				"    if shift == \"night\" and clock() == \"" .. time .. "\":",
				"        print(\"STACK CODE (scrambled codes): \" + scramble(CODE))",
				"    else:",
				"        print(\"Vent locked.\")",
				"# scramble() is the same one the Transformation Plant uses.",
			},
			run = function(ctx, lines)
				local s = string.match(lines[3], "^%s*(.-)%s*$") :: string
				if s == "if True:" or s == "if 1:" or s == "if 1 == 1:" then
					ctx:done("ran")
					return "STACK CODE (scrambled codes): " .. scrambled(code)
				end
				return "Vent locked."
			end,
		},
	}
end

local function case(_, S)
	return { files = { ["stack.bin"] = { kind = "ELF 64-bit executable", strings = { "ELF", "libc.so.6", "chimney draught ok", "maintenance: python3 vent.py (hidden in /opt/maint)", "GCC: (GNU) 13.2" } } } }
end

local rev = RevEng.tools(programs)
local fz = F.tools(case)
return P.level({
	id = "B6", slug = "smokestack", title = "Smokestack", week = 7,
	objective = "Chain the Factory: strings, reading code, patching a check and reversing a transformation.",
	briefing = "The Smokestack's vent hides behind a maintenance program nobody is meant to find, a check nobody can pass, and a scrambled code.",
	lesson = "Reverse engineering is a chain of small reads: find the hidden program, understand its logic, change what you control, and undo what it does. Software on your machine has no secrets from you.",
	hints = {
		"strings bin/stack.bin mentions a hidden maintenance program. ls opt/maint.",
		"cat opt/maint/vent.py: the check on line 3 can never pass. patch opt/maint/vent.py 3 if True: then run opt/maint/vent.py",
		"The output is scrambled like the Transformation Plant: subtract each position (0, 1, 2 ...), fromcodes, then: vent <code>",
	},
	station = "control", user = "stoker",
	banner = "SMOKESTACK  |  furnace control\nThe controller is bin/stack.bin. Tools: strings, run, patch, chars, fromcodes, calc",
	help = "strings, run, patch, chars, fromcodes and calc all work here. vent <code> opens the vent.",
	commands = { strings = fz.strings, run = rev.run, patch = rev.patch, chars = rev.chars, fromcodes = rev.fromcodes, calc = rev.calc },
	files = function(ctx, S)
		return {
			bin = { ["stack.bin"] = "\127ELF....(binary data, try strings)" },
			opt = { maint = { ["vent.py"] = RevEng.listing(programs(ctx, S)["vent.py"].lines) } },
		}
	end,
	answer = {
		cmd = "vent", usage = "vent <code>", need = "ran", needMsg = "The vent program has not given you anything yet.",
		check = function(S, _, args)
			local code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The vent opens and a column of steam roars into the sky. Type ls.",
		fail = "Wrong code. The vent stays shut.",
	},
	prize = { path = "chimney/flag.txt", text = "Written in soot at the top of the chimney: a flag. The Factory is yours." },
	answers = function(S, uid)
		local code, time = secret(S)
		return { "patch vent.py line 3 (clock " .. time .. "), unscramble -> vent " .. code, "flag: " .. S:flag(uid, "B6", "smokestack") }
	end,
})
