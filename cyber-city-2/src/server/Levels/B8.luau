-- Boss 8: Strongroom (Vault District, week 12). Two stages at one terminal. The door's password is
-- stored shuffled and written in mixed number bases (Levels 36 and 37 together). Inside, transfers
-- are approved by a 3-hex-digit signature, so a forged order with a matching signature is found by
-- trying a few thousand variations.
local P = require(script.Parent.Parent.Puzzle)
local V = require(script.Parent.Parent.Vault)
local K = require(script.Parent.Parent.CryptoKit)
local RevEng = require(script.Parent.Parent.RevEng)

-- out[i] = password[PERM[i]] (1-based); the code shows it 0-based as (i * 5 + 5) % 12.
local PERM = {}
for i = 1, 12 do PERM[i] = (i * 5) % 12 + 1 end

local function pw(S, uid: number): string
	local out = table.create(12)
	for i = 1, 12 do out[i] = string.char(97 + S:word32(uid, "b8pw", i) % 26) end
	return table.concat(out)
end
local function approved(S): string
	return "PAY 10 TO CLEANER REF " .. S:digits(0, "b8ref", 4)
end

local function java(password: string): string
	local stored = V.shuffle(password, PERM)
	local fmts = { "%d", "0x%x", "0o%o" }
	local parts = {}
	for i = 1, 12 do
		local b = string.byte(stored, i)
		local k = (i - 1) % 4 + 1
		parts[i] = k == 4 and ("'" .. string.char(b) .. "'") or string.format(fmts[k], b)
	end
	return table.concat({
		"// Strongroom.java: the door check. Positions count from 0.",
		"char[] buffer = new char[12];",
		"for (int i = 0; i < 12; i++) buffer[i] = password.charAt((i * 5 + 5) % 12);",
		"byte[] expected = { " .. table.concat(parts, ", ") .. " };",
		"return Arrays.equals(new String(buffer).getBytes(), expected);",
	}, "\n")
end

local vt = V.tools(PERM)
local rev = RevEng.tools(function() return {} end)
local hashTool = K.tools().hash

return P.level({
	id = "B8", slug = "strongroom", title = "Strongroom", week = 12,
	objective = "Open a door hidden behind two encodings, then forge a transfer by brute-forcing a short signature.",
	briefing = "The Strongroom holds the city's money. Its door check is shuffled and written in four number bases. Inside, every transfer needs a signature, and the signatures are very short.",
	lesson = "A signature is only as strong as its length: 3 hex digits allow just 4096 values, so trying a few thousand variations forges one. Real signatures use hundreds of bits and a secret key, so no amount of trying can match them.",
	hints = {
		"cat Strongroom.java. First turn the 12 expected bytes into characters (convert, fromcodes); that is the password after the shuffle.",
		"scramble abcdefghijkl shows where each position goes. Put the letters back, then unlock <password>. Inside: cat sign.py and cat transfers/approved.txt.",
		"forge <approved signature> PAY 1000000 TO <your name> finds a version with the same signature. Then: transfer <that exact text>",
	},
	station = "door", user = "intruder",
	banner = "STRONGROOM  |  door and transfer desk\nThe door check is Strongroom.java. Tools: convert, fromcodes, scramble, hash, forge",
	help = "convert, fromcodes and scramble help read the door check. unlock <password> opens the door. hash and forge work on signatures. transfer <order> sends money.",
	commands = {
		convert = vt.convert, fromcodes = rev.fromcodes, scramble = vt.scramble, hash = hashTool, forge = vt.forge,
		unlock = function(ctx, args)
			if ctx:has("door") then ctx:say("The door is already open. Type ls.") return end
			if not ctx:need("java", "Read the door's code first.") then return end
			if not args[1] then ctx:say("usage: unlock <password>") return end
			local s = ctx.sess.strikes
			if args[1] == pw(ctx.shell.deps.Secrets, ctx.uid) then
				s[ctx.station] = 0
				ctx:done("door")
				ctx:say("The strongroom door grinds open. A transfer desk glows inside. Type ls.")
				return
			end
			s[ctx.station] = (s[ctx.station] or 0) + 1
			if s[ctx.station] >= 3 then
				s[ctx.station] = 0
				ctx.shell:lock(ctx.player, ctx.station, 30)
				ctx:say("LOCKED for 30 seconds after 3 wrong answers. Check your work and try again.")
			else
				ctx:say(string.format("The door does not move. (attempt %d of 3)", s[ctx.station]))
			end
		end,
	},
	files = function(ctx, S)
		local files = { ["Strongroom.java"] = P.note("java", function(c, S2) return java(pw(S2, c.uid)) end) }
		if ctx:has("door") then
			files["sign.py"] = "# sign.py: transfer signatures\ndef sign(order):\n    return fnv1a_hex(order)[:3]   # first 3 hex digits, to keep receipts short\n# A transfer goes through if its signature matches an approved one."
			files.transfers = { ["approved.txt"] = approved(S) .. "\nsignature: " .. V.sig(approved(S)) }
		end
		return files
	end,
	answer = {
		cmd = "transfer", usage = "transfer <order text>", need = "door", needMsg = "The strongroom door is shut.",
		check = function(S, _, args, ctx)
			local order = table.concat(args, " ")
			local prefix = "PAY 1000000 TO " .. string.upper(ctx.player.Name)
			return string.sub(string.upper(order), 1, #prefix) == prefix and V.sig(order) == V.sig(approved(S))
		end,
		ok = "Signature accepted. A million credits move to your account and the vault's inner door opens. Type ls.",
		fail = "Rejected: the order must pay 1000000 to you and carry an approved signature.",
	},
	prize = { path = "innervault/flag.txt", text = "In the inner vault, on a gold bar: a flag. The Vault District is yours." },
	answers = function(S, uid)
		return { "unlock " .. pw(S, uid) .. ", approved sig " .. V.sig(approved(S)), "flag: " .. S:flag(uid, "B8", "strongroom") }
	end,
})
