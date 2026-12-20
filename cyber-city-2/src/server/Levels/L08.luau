-- Level 8: Base64 Post Office (Old Town, week 5). A delivery note in base64 gives a PO box and a
-- collection code. The poster in the hall teaches how to recognise base64.
local P = require(script.Parent.Parent.Puzzle)
local C = require(script.Parent.Parent.Cipher)
local Secrets = require(script.Parent.Parent.Secrets)

local function secret(S)
	return S:int(0, "l8box", 10, 99), S:pick(0, "l8code", Secrets.Words)
end

return P.level({
	id = "8", slug = "base64", title = "Base64 Post Office", week = 5,
	objective = "Recognise base64 and decode it.",
	briefing = "A parcel is waiting, but its delivery note is encoded. Decode it and collect the parcel.",
	lesson = "Base64 turns any data into letters and digits so it can travel safely through email and the web. It is an encoding, not encryption: anyone can decode it.",
	hints = {
		"cat inbox/parcel.txt shows the encoded note.",
		"Letters, digits, + and / with = at the end: that is base64. Decode it with base64 -d <text>.",
		"The note gives a box number and a code: collect <box> <code>",
	},
	station = "counter", user = "customer",
	banner = "OLD TOWN POST OFFICE  |  collections\nCheck your inbox folder. Tools: base64",
	help = "base64 -d <text> decodes. collect <box> <code> collects a parcel.",
	tools = { "base64" },
	files = function()
		return {
			inbox = {
				["parcel.txt"] = P.note("parcel", function(_, S)
					local box, code = secret(S)
					return "Delivery note (encoded):\n" .. C.b64encode("PO BOX " .. box .. " | collection code " .. code)
				end),
			},
		}
	end,
	answer = {
		cmd = "collect", usage = "collect <box> <code>", args = 2, need = "parcel", needMsg = "Which parcel? Read inbox/parcel.txt first.",
		check = function(S, _, args)
			local box, code = secret(S)
			return tonumber(args[1]) == box and string.lower(args[2]) == code
		end,
		ok = "The clerk hands over a parcel. Type ls.",
		fail = "No parcel for that box and code.",
	},
	prize = { path = "parcel/contents.txt", text = "Inside the parcel, wrapped in base64 bubble wrap: a flag." },
	answers = function(S, uid)
		local box, code = secret(S)
		return { "collect " .. box .. " " .. code, "flag: " .. S:flag(uid, "8", "base64") }
	end,
})
