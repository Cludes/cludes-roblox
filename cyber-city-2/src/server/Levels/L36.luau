-- Level 36: Four Base Vault (Vault District, week 10). The door's check stores the password as
-- bytes, four of them in each of decimal, hex, octal and plain characters.
local P = require(script.Parent.Parent.Puzzle)
local V = require(script.Parent.Parent.Vault)
local RevEng = require(script.Parent.Parent.RevEng)

-- 16 lower-case letters, different for every player.
local function pw(S, uid: number): string
	local out = table.create(16)
	for i = 1, 16 do out[i] = string.char(97 + S:word32(uid, "l36pw", i) % 26) end
	return table.concat(out)
end

local function java(password: string): string
	local function row(from: number, fmt: string): string
		local parts = {}
		for i = from, from + 3 do table.insert(parts, string.format(fmt, string.byte(password, i))) end
		return table.concat(parts, ", ")
	end
	local chars = {}
	for i = 13, 16 do table.insert(chars, "'" .. string.sub(password, i, i) .. "'") end
	return table.concat({
		"// VaultDoor.java: the door's password check.",
		"// Four programmers each stored 4 of the 16 bytes, each in their favourite number base.",
		"public boolean checkPassword(String password) {",
		"    byte[] expected = {",
		"        " .. row(1, "%d") .. ",          // decimal",
		"        " .. row(5, "0x%x") .. ",    // hexadecimal (base 16)",
		"        " .. row(9, "0o%o") .. ",  // octal (base 8)",
		"        " .. table.concat(chars, ", ") .. ",     // characters",
		"    };",
		"    return Arrays.equals(password.getBytes(), expected);",
		"}",
	}, "\n")
end

local rev = RevEng.tools(function() return {} end)
local vt = V.tools()
return P.level({
	id = "36", slug = "fourbases", title = "Four Base Vault", week = 10,
	objective = "Read a password stored as bytes in four different number bases.",
	briefing = "The Four Base Vault checks its password in code anyone can read. The bytes are just written four different ways.",
	lesson = "Decimal, hex, octal and characters are only different spellings of the same bytes. Hiding a password by changing how it is written hides nothing: the check itself gives it away.",
	hints = {
		"cat VaultDoor.java. The 16 expected bytes are the password, one byte per character.",
		"convert <value> turns 0x6c, 0o155 or 98 into a character. fromcodes <n> <n> ... does a row of decimals at once.",
		"Join all 16 characters in order, then: open <password>",
	},
	station = "door", user = "locksmith",
	banner = "FOUR BASE VAULT  |  vault door\nThe check is in VaultDoor.java. Tools: convert, fromcodes",
	help = "convert <value> shows a number in every base and as a character. fromcodes turns decimal codes into text. open <password> tries the door.",
	commands = { convert = vt.convert, fromcodes = rev.fromcodes },
	files = function(ctx)
		return { ["VaultDoor.java"] = P.note("door", function(c, S) return java(pw(S, c.uid)) end) }
	end,
	answer = {
		cmd = "open", usage = "open <password>", need = "door", needMsg = "Read the door's code first.",
		check = function(S, uid, args) return args[1] == pw(S, uid) end,
		ok = "Sixteen bolts slide back. The vault door swings open. Type ls.",
		fail = "The door does not move.",
	},
	prize = { path = "vault/flag.txt", text = "On the vault's only shelf: a flag." },
	answers = function(S, uid)
		return { "open " .. pw(S, uid), "flag: " .. S:flag(uid, "36", "fourbases") }
	end,
})
