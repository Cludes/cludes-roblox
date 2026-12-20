-- Level 24: Stego Studio (Forensics Lab, week 9). A message hidden inside an image with steghide;
-- strings gives the hint that the passphrase is the painting's title, shown on the wall.
local P = require(script.Parent.Parent.Puzzle)
local F = require(script.Parent.Parent.Forensic)
local World = require(script.Parent.Parent.World)
local Secrets = require(script.Parent.Parent.Secrets)

local TITLES = { "Afterglow", "Nightshade", "Overdrive", "Mirage", "Prism", "Voltage", "Daydream", "Monolith" }
local function secret(S)
	return S:pick(0, "l24title", TITLES), S:pick(0, "l24code", Secrets.Words)
end

local function case(_, S)
	local title, code = secret(S)
	return {
		files = {
			["canvas.jpg"] = { kind = "JPEG image data", strings = { "JFIF", "Adobe", "steghide was here: the passphrase is the painting's title, in lower case" },
				stego = { pass = string.lower(title), text = "Hidden note from the artist. Signature code: " .. code },
				on = { steghide = function(ctx) ctx:done("steg") end } },
			["sketch.png"] = { kind = "PNG image data", strings = { "IHDR", "IDAT", "IEND" } },
		},
	}
end

local tools = F.tools(case)
return P.level({
	id = "24", slug = "stego", title = "Stego Studio", week = 9,
	objective = "Find and extract a message hidden inside an image (steganography).",
	briefing = "The artist hid a message inside one of the studio's images. It needs a passphrase to come out.",
	lesson = "Steganography hides data inside ordinary-looking files like photos. The image looks normal; only someone who knows to look, and has the passphrase, finds the message.",
	hints = {
		"strings studio/canvas.jpg shows any readable text inside the image.",
		"It says the passphrase is the painting's title. The title is on the sign on the wall.",
		"steghide extract studio/canvas.jpg <title in lower case>, then: sign <code>",
	},
	station = "easel", user = "visitor",
	banner = "STEGO STUDIO  |  easel screen\nThe images are in the studio folder. Tools: strings, steghide",
	help = "strings <file> shows readable text in a file. steghide extract <image> <passphrase> pulls out hidden data. sign <code> signs the artwork.",
	commands = { strings = tools.strings, steghide = tools.steghide },
	setup = function(city, S)
		local title = secret(S)
		World.set(city, "L24 Stego Studio", "Clue_Sign", "NOW SHOWING\n\"" .. title .. "\"")
	end,
	files = function(ctx, S) return F.listing(case(ctx, S), "studio") end,
	answer = {
		cmd = "sign", usage = "sign <code>", need = "steg", needMsg = "You have not found the hidden message yet.",
		check = function(S, _, args)
			local _, code = secret(S)
			return string.lower(args[1]) == code
		end,
		ok = "The artwork is signed. A drawer opens. Type ls.",
		fail = "Wrong signature code.",
	},
	prize = { path = "drawer/flag.txt", text = "In the artist's drawer: a flag, painted in invisible ink (now visible)." },
	answers = function(S, uid)
		local title, code = secret(S)
		return { "steghide extract studio/canvas.jpg " .. string.lower(title) .. "; sign " .. code, "flag: " .. S:flag(uid, "24", "stego") }
	end,
})
