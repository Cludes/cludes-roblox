-- Level 19: Wi-Fi Ferry (Harbour, week 6). A captured WPA handshake can be guessed against offline,
-- with no lockout. The usual wordlist fails; the captain's habit plus the ship's sign give the key.
local P = require(script.Parent.Parent.Puzzle)
local NetSim = require(script.Parent.Parent.NetSim)
local World = require(script.Parent.Parent.World)

local SHIPS = { "Albatross", "Seahorse", "Corsair", "Marlin", "Tidewalker", "Kestrel", "Nautilus", "Driftwood" }
local function secret(S)
	local ship, year = S:pick(0, "l19ship", SHIPS), S:int(0, "l19year", 1978, 2015)
	return ship, year, string.lower(ship) .. tostring(year)
end
local COMMON = { "password", "12345678", "qwerty123", "letmein", "harbour1", "ferry2024", "sunshine", "iloveyou", "admin123", "welcome1" }

local function net(_, S)
	local ship, _, key = secret(S)
	return {
		handshakes = { ["ferry.cap"] = { ssid = "MV-" .. string.upper(ship), key = key, onCrack = function(ctx) ctx:done("cracked") end } },
		wordlists = { ["common.txt"] = COMMON },
	}
end

local tools = NetSim.tools(net)
return P.level({
	id = "19", slug = "wifi", title = "Wi-Fi Ferry", week = 6,
	objective = "Crack a captured Wi-Fi handshake offline with a smart guess.",
	briefing = "You captured the ferry's Wi-Fi handshake. The usual password list will not crack it, but the captain is predictable.",
	lesson = "A captured Wi-Fi handshake can be guessed against offline forever, with no lockout. Only a long, random passphrase survives that.",
	hints = {
		"aircrack captures/ferry.cap wordlists/common.txt tries the usual passwords. It will not be enough.",
		"cat notes.txt: the captain's habit. The ship's sign on the wall gives the name and the year.",
		"aircrack captures/ferry.cap <shipname><year> (lower case) to test your guess, then: join <password>",
	},
	station = "ferry", user = "passenger",
	banner = "WI-FI FERRY  |  deck terminal\nA handshake capture is in captures. Tools: aircrack",
	help = "aircrack <handshake> <wordlist or one guess> tests passwords offline. join <password> joins the Wi-Fi.",
	commands = { aircrack = tools.aircrack },
	setup = function(city, S)
		local ship, year = secret(S)
		World.set(city, "L19 Wi-Fi Ferry", "Clue_Sign", "MV " .. string.upper(ship) .. "\nbuilt " .. year)
	end,
	files = function()
		return {
			captures = { ["ferry.cap"] = "(WPA handshake: test passwords against it with aircrack)" },
			wordlists = { ["common.txt"] = table.concat(COMMON, "\n") },
			["notes.txt"] = "Overheard: the captain sets every password to the ship's name followed by the year she was built.",
		}
	end,
	answer = {
		cmd = "join", usage = "join <password>", need = "cracked", needMsg = "Confirm the key against the handshake with aircrack first.",
		check = function(S, _, args)
			local _, _, key = secret(S)
			return args[1] == key
		end,
		ok = "Joined the ferry Wi-Fi. A shared folder appears. Type ls.",
		fail = "The access point rejects that key.",
	},
	prize = { path = "shared/ticket.txt", text = "Ferry ticket, seat number: a flag." },
	answers = function(S, uid)
		local _, _, key = secret(S)
		return { "aircrack captures/ferry.cap " .. key .. "; join " .. key, "flag: " .. S:flag(uid, "19", "wifi") }
	end,
})
