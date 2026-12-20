-- Level 1: Welcome Desk (Downtown, week 1 First Flags). Teaches ls, cat and cd with heavy hints.
-- Clue trail: the door sign and a sticky note on the desk say "type help"; welcome.txt points to
-- the staff folder; staff/badge.txt holds the flag, but only after welcome.txt was read.
local L = {
	id = "1",
	slug = "welcome",
	title = "Welcome Desk",
	week = 1,
	objective = "Look around a computer with ls (list), cd (change folder) and cat (read a file).",
	briefing = "The Welcome Desk has a terminal for new agents. Read what is on it and find your visitor badge.",
	lesson = "Everything on a computer lives in files and folders. ls lists them, cd moves between them and cat reads them: the first three commands every hacker learns.",
	hints = {
		"Type ls to list the files here, then cat welcome.txt to read one.",
		"welcome.txt says where your badge is. Go into that folder with cd <folder>, then ls again.",
		"Type: cd staff   then:   cat badge.txt",
	},
}

L.stations = {
	desk = {
		user = "visitor",
		banner = "WELCOME DESK  |  visitor terminal\nNew agent? Start by typing ls to see the files on this desk.",
		help = "ls lists files, cat <file> reads one, cd <folder> goes into a folder, cd .. goes back.",
		fs = function(ctx)
			return {
				["welcome.txt"] = {
					read = function(c)
						c:done("welcome")
						return "Welcome to Cyber City, new agent!\n"
							.. "Your visitor badge is waiting in the staff folder, in a file called badge.txt.\n"
							.. "Go into the folder with:  cd staff\n"
							.. "Then list what is there with:  ls"
					end,
				},
				["rules.txt"] = "Desk rules:\n1. Never share your password.\n2. Never share your flags: every agent's flags are different.\n3. Lock the screen when you walk away.",
				staff = {
					["badge.txt"] = {
						read = function(c)
							if not c:need("welcome", "ACCESS DENIED: new agents must read welcome.txt first.") then return nil end
							c:done("badge")
							c:reveal()
							return "VISITOR BADGE issued to " .. c.player.Name .. "."
						end,
					},
					["roster.txt"] = "Front desk roster:\nMon-Fri  Ada (front desk)\nSat      Linus (security)\nSun      closed",
				},
			}
		end,
	},
}

function L.answers(S, uid)
	return { "flag: " .. S:flag(uid, "1", "welcome"), "path: cat welcome.txt, cd staff, cat badge.txt" }
end

return L
