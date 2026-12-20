-- Level 25: Disk Lab (Forensics Lab, week 9). A disk image with a deleted file: deleting only
-- removes the name, the data is still there for icat.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local Secrets = require(script.Parent.Parent.Secrets)

local function code(S)
	return S:pick(0, "l25code", Secrets.Words) .. S:digits(0, "l25d", 3)
end

local function case(_, S)
	return {
		disks = {
			["suspect.img"] = {
				{ inode = 11, name = "notes.txt", deleted = false, text = "Buy milk. Call the landlord." },
				{ inode = 12, name = "shopping.txt", deleted = false, text = "eggs, bread, a new hard drive" },
				{ inode = 13, name = "secret.txt", deleted = true, text = "Deleted, so nobody will ever find it. Recovery code: " .. code(S),
					on = function(ctx) ctx:done("icat") end },
				{ inode = 14, name = "photo.jpg", deleted = false, text = "(binary image data)" },
			},
		},
	}
end

local tools = F.tools(case)
return P.level({
	id = "25", slug = "disk", title = "Disk Lab", week = 9,
	objective = "Recover a deleted file from a disk image.",
	briefing = "The suspect deleted a file before handing over the drive. Deleted is not gone.",
	lesson = "Deleting a file usually only removes its name from the list; the data stays on the disk until something overwrites it. Forensic tools can still read it.",
	hints = {
		"fls disks/suspect.img lists every file on the disk image, even deleted ones (marked *).",
		"Each file has an inode number. icat prints a file by its number.",
		"icat disks/suspect.img <inode of the deleted file>, then: recover <code>",
	},
	station = "rig", user = "analyst",
	banner = "DISK LAB  |  imaging rig\nThe drive image is in disks. Tools: fls, icat",
	help = "fls <image> lists files (* = deleted), icat <image> <inode> prints one. recover <code> logs the recovery.",
	commands = { fls = tools.fls, icat = tools.icat },
	files = function(ctx, S) return F.listing(case(ctx, S), "disks") end,
	answer = {
		cmd = "recover", usage = "recover <code>", need = "icat", needMsg = "You have not recovered the deleted file yet.",
		check = function(S, _, args) return string.lower(args[1]) == code(S) end,
		ok = "Recovery logged. The evidence safe opens. Type ls.",
		fail = "That is not the recovery code.",
	},
	prize = { path = "safe/flag.txt", text = "In the evidence safe: a flag, recovered from deleted space." },
	answers = function(S, uid)
		return { "icat disks/suspect.img 13; recover " .. code(S), "flag: " .. S:flag(uid, "25", "disk") }
	end,
})
