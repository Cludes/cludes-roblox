-- Level 40: Mansion Heist (Vault District, week 12). Three terminals in a row, each opened by what
-- the one before gave up: the gate code is base64 in the intercom log; the butler's password is an
-- unsalted hash in the study; the vault combination is XORed with that same password.
local P = require(script.Parent.Parent.Puzzle)
local K = require(script.Parent.Parent.CryptoKit)
local C = require(script.Parent.Parent.Cipher)

local STAFF = { "jeeves", "silverware", "crumpets", "teatime", "chandelier", "butler", "monocle", "pinstripe",
	"marmalade", "croquet", "earlgrey", "tuxedo", "doorbell", "pantry", "gramophone", "candelabra", "ascot", "waistcoat",
	"gardenparty", "topiary" }

local function secret(S)
	local gate = S:digits(0, "l40gate", 4)
	local butler = S:pick(0, "l40pw", STAFF)
	local combo = S:digits(0, "l40combo", 6)
	return gate, butler, combo
end

-- Three wrong answers at a stage lock that terminal for 30 seconds, as at every other door.
local function strike(ctx, msg: string)
	local s = ctx.sess.strikes
	s[ctx.station] = (s[ctx.station] or 0) + 1
	if s[ctx.station] >= 3 then
		s[ctx.station] = 0
		ctx.shell:lock(ctx.player, ctx.station, 30)
		ctx:say("LOCKED for 30 seconds after 3 wrong answers. Check your work and try again.")
	else
		ctx:say(string.format("%s (attempt %d of 3)", msg, s[ctx.station]))
	end
end

local crypto = K.tools({
	wordlists = function() return { ["staff.txt"] = STAFF } end,
	crack = function(ctx) ctx:done("butlerpw") end,
})

local L = P.level({
	id = "40", slug = "mansion", title = "Mansion Heist", week = 12,
	objective = "Chain three skills: decode, crack, then decrypt with what you cracked.",
	briefing = "The mansion has three locks: the front gate, the butler's study and the vault. Each one gives away the key to the next.",
	lesson = "Real break-ins are chains of small mistakes: a code sent in base64, a password stored as a fast hash, then the same password reused as an encryption key. Fixing any one link would have stopped the heist.",
	hints = {
		"Gate terminal: cat intercom.log. base64 -d decodes what the butler sent. gate <code>",
		"Study terminal: cat butler.hash, then hashcrack <hash> wordlists/staff.txt and login butler <password>",
		"Vault terminal: cat combination.hex, then xor <hex> <butler's password> and open <combination>",
	},
	station = "vault", user = "intruder",
	banner = "MANSION VAULT  |  the last lock\nThe combination is in combination.hex. Tools: xor",
	help = "xor <hex> <key> decrypts with a repeating key. open <combination> opens the vault.",
	commands = { xor = crypto.xor },
	files = function()
		return {
			["combination.hex"] = {
				read = function(c)
					if not c:has("study") then
						return "This file is locked to the butler's account. Log in at the study terminal first."
					end
					c:done("combo")
					local _, butler, combo = secret(c.shell.deps.Secrets)
					return "The butler keeps the combination XORed with his own password:\n" .. C.hexencode(K.xor("COMBINATION " .. combo, butler))
				end,
			},
		}
	end,
	answer = {
		cmd = "open", usage = "open <combination>", need = "combo", needMsg = "You do not have the combination yet.",
		check = function(S, _, args)
			local _, _, combo = secret(S)
			return args[1] == combo
		end,
		ok = "The vault wheel spins and the door swings wide. The mansion is yours. Type ls.",
		fail = "The vault wheel will not turn.",
	},
	prize = { path = "vault/flag.txt", text = "On a velvet cushion in the mansion vault: a flag." },
	answers = function(S, uid)
		local gate, butler, combo = secret(S)
		return { string.format("gate %s, butler %s, open %s", gate, butler, combo), "flag: " .. S:flag(uid, "40", "mansion") }
	end,
})

L.stations.gate = {
	user = "visitor",
	banner = "MANSION GATE  |  intercom\nThe intercom keeps a log: intercom.log. Tools: base64",
	help = "base64 -d <text> decodes base64. gate <code> opens the front gate.",
	commands = {
		base64 = C.tools({ "base64" }).base64,
		gate = function(ctx, args)
			if ctx:has("gate") then ctx:say("The gate is already open. Head for the study terminal.") return end
			if not ctx:need("intercom", "Check the intercom log first.") then return end
			if not args[1] then ctx:say("usage: gate <code>") return end
			local gate = secret(ctx.shell.deps.Secrets)
			if args[1] == gate then
				ctx.sess.strikes[ctx.station] = 0
				ctx:done("gate")
				ctx:say("The gate swings open. The study terminal is inside, on the right.")
			else
				strike(ctx, "The gate stays shut.")
			end
		end,
	},
	fs = function()
		return {
			["intercom.log"] = P.note("intercom", function(_, S)
				local gate = secret(S)
				return table.concat({
					"[18:55] courier: buzzed twice, no answer, parcel left by the hedge",
					"[19:40] butler: gate code changed. Sent to the staff, encoded so nobody can read it:",
					"        " .. C.b64encode("GATE CODE " .. gate),
					"[20:05] gardener: still cannot read the code, please just tell me",
				}, "\n")
			end),
		}
	end,
}

L.stations.study = {
	user = "intruder",
	banner = "BUTLER'S STUDY  |  desk computer\nThe butler's password hash is in butler.hash. Tools: hash, hashcrack",
	help = "hash <text> shows a hash. hashcrack <hash> <wordlist> tries a list. login butler <password> logs in.",
	commands = {
		hash = crypto.hash,
		hashcrack = function(ctx, args)
			if not ctx:need("gate", "You are outside the gate. Open it first.") then return end
			crypto.hashcrack(ctx, args)
		end,
		login = function(ctx, args)
			if ctx:has("study") then ctx:say("Already logged in as butler. Go to the vault terminal.") return end
			if not ctx:need("gate", "You are outside the gate. Open it first.") then return end
			if not ctx:need("butlerpw", "You do not know the butler's password. Crack the hash first.") then return end
			if #args < 2 then ctx:say("usage: login butler <password>") return end
			local _, butler = secret(ctx.shell.deps.Secrets)
			if string.lower(args[1]) == "butler" and args[2] == butler then
				ctx.sess.strikes[ctx.station] = 0
				ctx:done("study")
				ctx:say("Logged in as butler. His files now open at the vault terminal.")
			else
				strike(ctx, "Login failed.")
			end
		end,
	},
	fs = function(ctx)
		if not ctx:has("gate") then
			return { ["locked.txt"] = "The study door is locked. Open the front gate first." }
		end
		local _, butler = secret(ctx.shell.deps.Secrets)
		return {
			["butler.hash"] = "butler   " .. K.hash(butler) .. "   (FNV-1a, unsalted)",
			wordlists = { ["staff.txt"] = table.concat(STAFF, "\n") },
		}
	end,
}

return L
