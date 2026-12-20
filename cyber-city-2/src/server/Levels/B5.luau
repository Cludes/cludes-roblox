-- Boss 5: Lens Tower (Forensics Lab, week 9). The access log names an uploaded file; its real type
-- is an image; its EXIF comment holds a steghide passphrase; the hidden payload is the lens code.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return "drop-" .. S:hex(0, "b5name", 4) .. ".dat", S:pick(0, "b5pass", Secrets.Words), S:pick(0, "b5code", Secrets.Words) .. S:digits(0, "b5d", 2)
end

local function case(_, S)
	local name, pass, code = secret(S)
	local log = {
		"10.9.0.4 GET /index.html 200",
		"10.9.0.4 GET /lens/status 200",
		"10.9.0.66 POST /upload uploaded /evidence/" .. name .. " 201",
		"10.9.0.4 GET /lens/status 200",
		"10.9.0.66 GET /logout 302",
	}
	return {
		files = {
			["access.log"] = { text = table.concat(log, "\n") },
			[name] = { kind = "PNG image data, 800 x 800 (the .dat name is a disguise)", magic = "89 50 4e 47 0d 0a  (.PNG..)",
				exif = { { "Software", "LensCam" }, { "Comment", "steghide passphrase: " .. pass } },
				stego = { pass = pass, text = "LENS CODE: " .. code },
				on = { steghide = function(ctx) ctx:done("steg") end } },
			["calibration.txt"] = { text = "Lens calibration: 4.2 mm, focus ok." },
		},
	}
end

local tools = F.tools(case)
return P.level({
	id = "B5", slug = "lens", title = "Lens Tower", week = 9,
	objective = "Chain the Forensics Lab: logs, file types, metadata and steganography.",
	briefing = "An intruder uploaded something to the Lens Tower. Find it, work out what it really is, and pull out what it hides.",
	lesson = "Investigations follow a trail: a log line points to a file, the file's real type and metadata point to a secret, and the secret unlocks the payload. Every artefact tells part of the story.",
	hints = {
		"grep upload logs/access.log names the uploaded file.",
		"file evidence/<that file> says it is really an image. exif on it shows a Comment.",
		"steghide extract evidence/<file> <passphrase from the comment>, then: focus <code>",
	},
	station = "lab", user = "investigator",
	banner = "LENS TOWER  |  investigation lab\nLogs in logs, files in evidence. Tools: grep, file, exif, strings, steghide",
	help = "grep, count, file, xxd, exif, strings and steghide extract all work here. focus <code> focuses the great lens.",
	commands = tools,
	files = function(ctx, S)
		local c = case(ctx, S)
		local name = secret(S)
		return { logs = { ["access.log"] = c.files["access.log"].text }, evidence = { [name] = "(evidence file)", ["calibration.txt"] = c.files["calibration.txt"].text } }
	end,
	answer = {
		cmd = "focus", usage = "focus <code>", need = "steg", needMsg = "You have not extracted anything from the evidence yet.",
		check = function(S, _, args)
			local _, _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The great lens swings into focus over the city. Type ls.",
		fail = "The lens stays blurred.",
	},
	prize = { path = "lens/flag.txt", text = "Projected through the lens onto the clouds: a flag. The Forensics Lab is yours." },
	answers = function(S, uid)
		local name, pass, code = secret(S)
		return { name .. " -> PNG, exif passphrase " .. pass .. ", focus " .. code, "flag: " .. S:flag(uid, "B5", "lens") }
	end,
})
