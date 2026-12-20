-- Level 23: Metadata Gallery (Forensics Lab, week 6). A photo's EXIF metadata hides a price tag
-- written in hex.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local C = require(script.Parent.Parent.Cipher)
local Secrets = require(script.Parent.Parent.Secrets)

local function code(S)
	return S:pick(0, "l23code", Secrets.Words)
end

local function case(_, S)
	return {
		files = {
			["harbour.jpg"] = { kind = "JPEG image data", exif = { { "Make", "Nebula Optics" }, { "Model", "N-7" }, { "DateTime", "2026:12:01 18:22:10" } } },
			["skyline.jpg"] = { kind = "JPEG image data", exif = { { "Make", "Nebula Optics" }, { "Artist", "M. Ito" }, { "GPS", "near Apex Tower" } } },
			["sunset.jpg"] = { kind = "JPEG image data", exif = {
				{ "Make", "Pixel Pod" }, { "Model", "PP-2" }, { "DateTime", "2026:12:19 20:47:03" }, { "GPS", "Harbour, pier 3" },
				{ "Artist", "anonymous" }, { "Comment", "price tag (hex): " .. C.hexencode(code(S)) },
			}, on = { exif = function(ctx) ctx:done("exif") end } },
		},
	}
end

local tools = F.tools(case)
return P.level({
	id = "23", slug = "metadata", title = "Metadata Gallery", week = 6,
	objective = "Read the metadata (EXIF) stored inside photos.",
	briefing = "One photo in the gallery is secretly for sale. Its price tag is hidden in the photo's own data.",
	lesson = "Photos carry metadata: camera, time, often GPS location, sometimes comments. Posting a photo can tell strangers where and when it was taken unless the metadata is removed.",
	hints = {
		"ls gallery, then exif gallery/<photo> shows each photo's metadata.",
		"One photo has a Comment field. Its value is written in hex.",
		"hex -d <the hex> gives the code, then: buy <code>",
	},
	station = "plinth", user = "visitor",
	banner = "METADATA GALLERY  |  plinth screen\nThe photos are in the gallery folder. Tools: exif, hex",
	help = "exif <photo> shows its metadata. hex -d <text> decodes hex. buy <code> buys the hidden piece.",
	tools = { "hex" },
	commands = { exif = tools.exif },
	files = function(ctx, S) return F.listing(case(ctx, S), "gallery") end,
	answer = {
		cmd = "buy", usage = "buy <code>", need = "exif", needMsg = "You have not looked at the photo that is for sale.",
		check = function(S, _, args) return string.lower(args[1]) == code(S) end,
		ok = "Sold! The piece is wrapped for you. Type ls.",
		fail = "That is not the price tag.",
	},
	prize = { path = "purchase/receipt.txt", text = "Receipt for one secret photograph. Printed on the back: a flag." },
	answers = function(S, uid)
		return { "exif gallery/sunset.jpg, hex -d the comment; buy " .. code(S), "flag: " .. S:flag(uid, "23", "metadata") }
	end,
})
