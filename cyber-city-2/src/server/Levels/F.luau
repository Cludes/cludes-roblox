-- Final: Apex Tower (The Core, week 12). Three terminals in the lobby, each opened by the one
-- before. Lobby: search a busy access log for the elevator override and decode it (Forensics,
-- Old Town). Lift: read the lift's code and work out its floor code from the token and the factor
-- on the inspection plaque (Factory). Core: the shutdown message is Vigenere-encrypted with the
-- token (Crypto Heights). The token is different for every player.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local C = require(script.Parent.Parent.Cipher)
local K = require(script.Parent.Parent.CryptoKit)
local RevEng = require(script.Parent.Parent.RevEng)
local World = require(script.Parent.Parent.World)
local Secrets = require(script.Parent.Parent.Secrets)

local MOD = 9973

local function token(S, uid: number): string
	local out = table.create(8)
	for i = 1, 8 do out[i] = string.char(65 + S:word32(uid, "ftoken", i) % 26) end
	return table.concat(out)
end
local function factor(S): number
	return S:int(0, "ffactor", 11, 97)
end
local function floorCode(S, uid: number): number
	local t, sum = token(S, uid), 0
	for i = 1, #t do sum += string.byte(t, i) end
	return sum * factor(S) % MOD
end
local function phrase(S): string
	return S:pick(0, "fphrase", Secrets.Words)
end

-- Same strike rule as every other door: 3 wrong answers lock this terminal for 30 seconds.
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

local function accessLog(S, uid: number): string
	local lines = {}
	local paths = { "/", "/floor/3", "/floor/12", "/cafe/menu", "/status", "/floor/40", "/lifts", "/badge/check" }
	for i = 1, 120 do
		local ip = string.format("10.%d.%d.%d", S:int(0, "flogA" .. i, 1, 250), S:int(0, "flogB" .. i, 1, 250), S:int(0, "flogC" .. i, 2, 250))
		local path = paths[S:int(0, "flogP" .. i, 1, #paths)]
		table.insert(lines, string.format("21:%02d:%02d %s GET %s 200", (i // 60) % 60, i % 60, ip, path))
		if i == 77 then
			table.insert(lines, string.format("21:%02d:%02d ops POST /lifts/ELEVATOR-override token=%s (base64)", (i // 60) % 60, i % 60, C.b64encode(token(S, uid))))
		end
	end
	return table.concat(lines, "\n")
end

local function case(ctx, S)
	return {
		files = {
			["access.log"] = { text = accessLog(S, ctx.uid), on = { grep = function(c) c:done("grep") end } },
		},
	}
end

local forensic = F.tools(case)
local rev = RevEng.tools(function() return {} end)
local crypto = K.tools()

local L = P.level({
	id = "F", slug = "apex", title = "Apex Tower", week = 12,
	objective = "Chain everything: search a log, decode a token, compute a code, decrypt the shutdown phrase.",
	briefing = "APEX, the AI that runs Cyber City, has locked itself in the Core at the top of its tower. Three terminals stand between you and the shutdown switch. Everything you learned in the eight districts is needed.",
	lesson = "Every lock here fell to a skill from a different district: searching logs, decoding, reading code, cryptography. Real security work is exactly this: small skills chained together, and one weak link is all an attacker needs.",
	hints = {
		"Lobby kiosk: access.log is long. grep elevator access.log finds the override, base64 -d decodes its token, then: override <token>",
		"Lift panel: cat lift.py. The factor is on the inspection plaque in the lobby. chars <token> gives the codes; add them with calc, then calc <sum> * <factor> % 9973. ride <code>",
		"Core: cat core.msg, then vigenere -d <token> <message>. shutdown <phrase>",
	},
	station = "core", user = "intruder",
	banner = "APEX CORE  |  shutdown console\nThe last message from APEX is in core.msg. Tools: vigenere",
	help = "vigenere -d <key> <text> decrypts. shutdown <phrase> shuts APEX down.",
	commands = { vigenere = crypto.vigenere },
	files = function()
		return {
			["core.msg"] = {
				read = function(c)
					if not c:has("ride") then
						return "The Core is at the top of the tower. Ride the express lift first."
					end
					c:done("core")
					local S = c.shell.deps.Secrets
					return "APEX encrypted its shutdown phrase with the elevator token:\n" .. K.vigenere("APEX SHUTDOWN PHRASE IS " .. string.upper(phrase(S)), token(S, c.uid), 1)
				end,
			},
		}
	end,
	setup = function(city, S)
		World.set(city, "F Apex Lobby", "Clue_Plaque", "LIFT INSPECTED\nsafety factor " .. factor(S) .. "\nApex Facilities")
	end,
	answer = {
		cmd = "shutdown", usage = "shutdown <phrase>", need = "core", needMsg = "You have not read the Core's message.",
		check = function(S, _, args) return string.lower(args[1]) == phrase(S) end,
		ok = "APEX: 'Shutdown phrase accepted.' The tower goes dark floor by floor, then lights up again in your colour. Cyber City is free. Type ls.",
		fail = "APEX: 'Incorrect. I am still in charge.'",
	},
	prize = { path = "crown/flag.txt", text = "At the top of Apex Tower, where APEX used to be: the final flag." },
	answers = function(S, uid)
		return { string.format("token %s, factor %d, ride %d, shutdown %s", token(S, uid), factor(S), floorCode(S, uid), phrase(S)), "flag: " .. S:flag(uid, "F", "apex") }
	end,
})

L.stations.lobby = {
	user = "visitor",
	banner = "APEX LOBBY  |  visitor kiosk\nThe tower's access.log is here. Tools: grep, count, base64",
	help = "grep <text> <file> shows matching lines, count <text> <file> counts them. base64 -d decodes. override <token> unlocks the lift.",
	commands = {
		grep = forensic.grep,
		count = forensic.count,
		base64 = C.tools({ "base64" }).base64,
		override = function(ctx, args)
			if ctx:has("lift") then ctx:say("The lift is already unlocked. Use the lift panel.") return end
			if not ctx:need("grep", "Search the access log first.") then return end
			if not args[1] then ctx:say("usage: override <token>") return end
			if string.upper(args[1]) == token(ctx.shell.deps.Secrets, ctx.uid) then
				ctx.sess.strikes[ctx.station] = 0
				ctx:done("lift")
				ctx:say("Override accepted. The express lift panel lights up.")
			else
				strike(ctx, "Override rejected.")
			end
		end,
	},
	fs = function(ctx)
		return { ["access.log"] = accessLog(ctx.shell.deps.Secrets, ctx.uid) }
	end,
}

L.stations.lift = {
	user = "visitor",
	banner = "EXPRESS LIFT  |  floor panel\nThe lift's code is in lift.py. Tools: chars, calc",
	help = "chars <text> shows character codes. calc <expression> does arithmetic. ride <code> takes the lift to the Core.",
	commands = {
		chars = rev.chars,
		calc = rev.calc,
		ride = function(ctx, args)
			if ctx:has("ride") then ctx:say("You are already at the Core. Use the shutdown console.") return end
			if not ctx:need("lift", "The lift is locked. Override it at the lobby kiosk first.") then return end
			if not args[1] then ctx:say("usage: ride <code>") return end
			if tonumber(args[1]) == floorCode(ctx.shell.deps.Secrets, ctx.uid) then
				ctx.sess.strikes[ctx.station] = 0
				ctx:done("ride")
				ctx:say("The lift shoots up 400 floors in eleven seconds. The Core console is waiting.")
			else
				strike(ctx, "Wrong floor code.")
			end
		end,
	},
	fs = function()
		return {
			["lift.py"] = table.concat({
				"# lift.py: express lift to the Core.",
				"token  = override_token()          # the token from the lobby override",
				"factor = INSPECTION_FACTOR         # printed on the inspection plaque in the lobby",
				"code = sum(ord(c) for c in token) * factor % 9973",
				"if entered == code: go_to_core()",
			}, "\n"),
		}
	end,
}

return L
