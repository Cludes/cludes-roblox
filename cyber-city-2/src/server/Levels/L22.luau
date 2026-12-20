-- Level 22: File Type Lab (Forensics Lab, week 9). A "photo" whose bytes say it is a zip archive.
-- The extension lies; the magic bytes do not.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local Secrets = require(script.Parent.Parent.Secrets)

local function code(S)
	return S:pick(0, "l22code", Secrets.Words) .. S:digits(0, "l22d", 2)
end

local function case(_, S)
	return {
		files = {
			["report.pdf"] = { kind = "PDF document, version 1.7", magic = "25 50 44 46 2d  (%PDF-)" },
			["cat.png"] = { kind = "PNG image data, 640 x 480", magic = "89 50 4e 47 0d 0a  (.PNG..)" },
			["holiday.jpg"] = { kind = "Zip archive data (this is not a JPEG!)", magic = "50 4b 03 04  (PK..)",
				zip = { ["note.txt"] = "If you are reading this, you checked the real file type. Case code: " .. code(S) },
				on = { unzip = function(ctx) ctx:done("unzip") end } },
		},
	}
end

local tools = F.tools(case)
return P.level({
	id = "22", slug = "filetype", title = "File Type Lab", week = 9,
	objective = "Identify a file by its contents (magic bytes), not its name.",
	briefing = "One file in the evidence folder is not what its name says. Find it and open it the right way.",
	lesson = "A file's extension is just part of its name and can lie. Tools like file read the first bytes (the magic number), which say what the file really is.",
	hints = {
		"ls evidence, then file evidence/<name> on each file.",
		"One .jpg is really a zip archive (its first bytes are PK). xxd shows the first bytes too.",
		"unzip evidence/holiday.jpg, read the note, then: case <code>",
	},
	station = "bench", user = "analyst",
	banner = "FILE TYPE LAB  |  evidence bench\nEvidence is in the evidence folder. Tools: file, xxd, unzip",
	help = "file <path> names the real type, xxd <path> shows the first bytes, unzip <path> opens an archive. case <code> logs the case code.",
	commands = { file = tools.file, xxd = tools.xxd, unzip = tools.unzip },
	files = function(ctx, S) return F.listing(case(ctx, S), "evidence") end,
	answer = {
		cmd = "case", usage = "case <code>", need = "unzip", needMsg = "You have not opened the hidden archive yet.",
		check = function(S, _, args) return string.lower(args[1]) == code(S) end,
		ok = "Case code accepted. A locker opens. Type ls.",
		fail = "Wrong case code.",
	},
	prize = { path = "locker/flag.txt", text = "Evidence locker: one flag, bagged and tagged." },
	answers = function(S, uid)
		return { "unzip evidence/holiday.jpg; case " .. code(S), "flag: " .. S:flag(uid, "22", "filetype") }
	end,
})
