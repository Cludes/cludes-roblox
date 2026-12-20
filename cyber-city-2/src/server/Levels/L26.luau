-- Level 26: Strings Mill (Factory, week 7). A compiled program looks like garbage, but the text it
-- carries is still readable with strings.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local Secrets = require(script.Parent.Parent.Secrets)

local function key(S)
	return S:pick(0, "l26key", Secrets.Words) .. S:digits(0, "l26d", 3)
end

local function case(_, S)
	local junk = { "ELF", "/lib64/ld-linux-x86-64.so.2", "libc.so.6", "puts", "strcmp", "__libc_start_main", "GLIBC_2.34",
		"Enter the mill key:", "MILL_KEY=" .. key(S), "Wrong key. The wheel stays still.", "The wheel turns!", "GCC: (GNU) 13.2", ".text", ".data", ".bss" }
	return { files = { ["mill.bin"] = { kind = "ELF 64-bit executable", strings = junk, on = { strings = function(ctx) ctx:done("strings") end } } } }
end

local tools = F.tools(case)
return P.level({
	id = "26", slug = "strings", title = "Strings Mill", week = 7,
	objective = "Find readable text inside a compiled program with strings.",
	briefing = "The mill's program checks a secret key. The program is compiled, so it looks like noise. Look closer.",
	lesson = "Compiled programs still contain every text they print or compare against. strings pulls them out, which is why secrets must never be hard-coded into software.",
	hints = {
		"cat bin/mill.bin shows nothing useful: it is a compiled program.",
		"strings bin/mill.bin lists the readable text inside it.",
		"One string is MILL_KEY=... Use it: start <key>",
	},
	station = "wheel", user = "miller",
	banner = "STRINGS MILL  |  wheel controller\nThe controller program is bin/mill.bin. Tools: strings",
	help = "strings <file> shows the readable text in a file. start <key> starts the wheel.",
	commands = { strings = tools.strings },
	files = function() return { bin = { ["mill.bin"] = "\127ELF....(binary data, try strings)" } } end,
	answer = {
		cmd = "start", usage = "start <key>", need = "strings", needMsg = "You do not know the key. Look inside the program first.",
		check = function(S, _, args) return string.lower(args[1]) == key(S) end,
		ok = "The great wheel creaks and turns. Type ls.",
		fail = "Wrong key. The wheel stays still.",
	},
	prize = { path = "hopper/flag.txt", text = "Ground fine in the hopper: a flag." },
	answers = function(S, uid)
		return { "start " .. key(S), "flag: " .. S:flag(uid, "26", "strings") }
	end,
})
