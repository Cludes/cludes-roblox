-- Level 38: Chant Hall (Vault District, week 10). A tiny song interpreter runs the crowd's chant
-- as song lines, and a line can be a command. A chant with ";RETURN 0" jumps to the hidden verse.
local P = require(script.Parent.Parent.Puzzle)
local Secrets = require(script.Parent.Parent.Secrets)

local MAX_LINES = 25

local function word(S)
	return S:pick(0, "l38word", Secrets.Words)
end

local function song(S)
	return {
		[0] = "SECRET VERSE: the encore code is " .. word(S),
		"Welcome to Chant Hall, the loudest room in the city!",
		"CROWD",
		"Hands up for the Vault District!",
		"END",
	}
end

local SINGER_PY = table.concat({
	"# singer.py: sings the song one line at a time, starting at line 1.",
	"song = [",
	'  0: "(the secret verse, only the band knows it)",',
	'  1: "Welcome to Chant Hall, the loudest room in the city!",',
	'  2: "CROWD",',
	'  3: "Hands up for the Vault District!",',
	'  4: "END",',
	"]",
	"# CROWD: the crowd's chant is split at every ; and each piece is sung as a line.",
	"# Every sung line is checked for commands first:",
	"#   RETURN <n>  jumps to line n",
	"#   END         stops the song",
}, "\n")

local function sing(ctx, args)
	local chant = table.concat(args, " ")
	if chant == "" then ctx:say("usage: sing <chant>   (the crowd's part of the song)") return end
	local lines = song(ctx.shell.deps.Secrets)
	local pc, sung = 1, 0
	while true do
		sung += 1
		if sung > MAX_LINES then ctx:say("(The singer runs out of breath.)") return end
		local line = lines[pc]
		if line == nil or line == "END" then ctx:say("(The song ends. The crowd cheers.)") return end
		if line == "CROWD" then
			local jumped = false
			for piece in string.gmatch(chant, "[^;]+") do
				piece = string.match(piece, "^%s*(.-)%s*$")
				local n = string.match(piece, "^RETURN%s+(%d+)$")
				if n then
					pc = tonumber(n) :: number
					jumped = true
					break
				elseif piece == "END" then
					ctx:say("(The song ends. The crowd cheers.)")
					return
				elseif piece ~= "" then
					ctx:say("CROWD: " .. piece)
				end
			end
			if not jumped then pc += 1 end
		else
			ctx:say("SINGER: " .. line)
			if pc == 0 then ctx:done("verse") end
			pc += 1
		end
	end
end

return P.level({
	id = "38", slug = "chant", title = "Chant Hall", week = 10,
	objective = "Inject a command into input that a program treats as code.",
	briefing = "Chant Hall's singer sings the crowd's chant as part of the song. The band hides a secret verse that is never sung.",
	lesson = "When a program mixes your input with its own commands, your input can become a command. This is injection, the same idea as SQL injection: input must be treated as data, never as code.",
	hints = {
		"cat singer.py. sing hello shows what happens to a chant.",
		"Your chant is split at ; and every piece is checked for commands. RETURN 0 would jump to the secret verse.",
		"sing hey;RETURN 0 sings the secret verse. Then: encore <code>",
	},
	station = "stage", user = "crowd",
	banner = "CHANT HALL  |  stage mic\nThe singer's program is singer.py. Tools: sing",
	help = "sing <chant> joins in with the song. encore <code> asks for the encore.",
	commands = { sing = sing },
	files = function()
		return { ["singer.py"] = SINGER_PY }
	end,
	answer = {
		cmd = "encore", usage = "encore <code>", need = "verse", needMsg = "You have not heard the secret verse.",
		check = function(S, _, args) return string.lower(args[1]) == word(S) end,
		ok = "The band plays the encore. A roadie hands you a backstage pass. Type ls.",
		fail = "The band shrugs. That is not the code.",
	},
	prize = { path = "backstage/flag.txt", text = "Written on the backstage pass: a flag." },
	answers = function(S, uid)
		return { "sing x;RETURN 0, encore " .. word(S), "flag: " .. S:flag(uid, "38", "chant") }
	end,
})
