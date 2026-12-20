-- Level 10: Telegraph Office (Old Town, week 5). A word in Morse code: printed on the ticker tape
-- and blinked by the signal lamp on the desk. The Morse chart is on the wall.
local P = require(script.Parent.Parent.Puzzle)
local C = require(script.Parent.Parent.Cipher)
local World = require(script.Parent.Parent.World)

local WORDS = { "signal", "relay", "comet", "radio", "pulse", "beacon", "static", "orbit", "falcon", "ember" }
local function word(S)
	return S:pick(0, "l10word", WORDS)
end

return P.level({
	id = "10", slug = "morse", title = "Telegraph Office", week = 5,
	objective = "Decode Morse code from a tape and a blinking light.",
	briefing = "A telegram is coming in. Read it from the ticker tape (or the blinking lamp) and reply with the word.",
	lesson = "Morse code turns letters into short and long signals, so it works over a wire, a light or a sound. Any signal can carry a message, and anyone who sees it can read it.",
	hints = {
		"The ticker tape on the desk shows dots and dashes. The lamp blinks the same thing.",
		"Use the chart on the wall, or the tool: morse -d <dots and dashes>",
		"Reply with the decoded word: send <word>",
	},
	station = "key", user = "operator",
	banner = "TELEGRAPH OFFICE  |  operator key\nIncoming message on the ticker tape. Tools: morse",
	help = "morse -d <code> decodes (letters split by spaces). send <word> replies.",
	tools = { "morse" },
	setup = function(city, S)
		local code = C.morseencode(word(S))
		World.set(city, "L10 Telegraph Office", "Clue_Tape", "TICKER TAPE\n" .. code)
		-- The lamp blinks the word: dot 0.3 s, dash 0.9 s, gaps 0.3 / 0.9 s, then a pause.
		local lamp = World.part(city, "L10 Telegraph Office", "SignalLamp")
		if lamp then
			task.spawn(function()
				while true do
					for sym in string.gmatch(code, ".") do
						if sym == "." or sym == "-" then
							lamp.Color = Color3.fromRGB(255, 240, 160)
							lamp.Material = Enum.Material.Neon
							task.wait(sym == "." and 0.3 or 0.9)
							lamp.Color = Color3.fromRGB(60, 50, 30)
							lamp.Material = Enum.Material.SmoothPlastic
							task.wait(0.3)
						else
							task.wait(0.6)
						end
					end
					task.wait(3)
				end
			end)
		end
	end,
	files = function()
		return {
			["log.txt"] = P.note("log", function()
				return "Incoming telegram on the tape. Confirm it by sending the word back: send <word>"
			end),
		}
	end,
	answer = {
		cmd = "send", usage = "send <word>", need = "log", needMsg = "Send what? Check log.txt first.",
		check = function(S, _, args) return string.lower(args[1]) == word(S) end,
		ok = "Beep beep. The other end confirms. Type ls.",
		fail = "The other end does not understand.",
	},
	prize = { path = "desk/telegram.txt", text = "TELEGRAM: WELL DONE STOP HERE IS YOUR FLAG STOP" },
	answers = function(S, uid)
		return { "send " .. word(S) .. " (" .. C.morseencode(word(S)) .. ")", "flag: " .. S:flag(uid, "10", "morse") }
	end,
})
