-- Level 2: Sticky Note Office (Downtown, week 1). A password built from the owner's own life.
-- Clues (per server): the nameplate on the desk gives the name; the IT policy on the wall gives the
-- username format; the photo frame gives the pet and the year; the PC's password hint ties them.
local Secrets = require(script.Parent.Parent.Secrets)
local World = require(script.Parent.Parent.World)

local L = {
	id = "2",
	slug = "sticky",
	title = "Sticky Note Office",
	week = 1,
	objective = "Work out a weak password from things its owner left on show, and log in.",
	briefing = "Someone in this office built their password from their own life. Find their username and password and log in to their PC.",
	lesson = "People build passwords from pets, birthdays and hobbies, then leave the clues on their desk. A password manager and long random passwords beat that.",
	hints = {
		"Look around the desk and the walls. You need a username and a password.",
		"The IT policy on the wall says how usernames are made. The PC's hint says what the password is made of.",
		"Username: first letter of the first name plus the surname, lower case. Password: the pet's name plus the year, lower case, no spaces.",
	},
}

local FIRST = { "Dana", "Rory", "Moana", "Sami", "Kit", "Jules", "Remy", "Tess", "Ari", "Lou" }
local LAST = { "Kowalski", "Vance", "Okafor", "Lindqvist", "Moreau", "Haddad", "Ibarra", "Novak", "Sato", "Byrne" }

local function person(S)
	local first, last = S:pick(0, "l2first", FIRST), S:pick(0, "l2last", LAST)
	local pet, year = S:pick(0, "l2pet", Secrets.Pets), S:int(0, "l2year", 2008, 2021)
	local user = string.lower(string.sub(first, 1, 1) .. last)
	return first, last, pet, year, user, string.lower(pet) .. tostring(year)
end

function L.setup(city, S)
	local first, last, pet, year = person(S)
	World.set(city, "L02 Sticky Note Office", "Clue_Nameplate", "Office of\n" .. first .. " " .. last)
	World.set(city, "L02 Sticky Note Office", "Clue_Photo", pet .. "\nmy first dog, " .. year)
end

L.stations = {
	pc = {
		user = "locked",
		banner = "OFFICE PC  |  LOCKED\nLog in with:  login <username> <password>\nPassword hint set by the owner: my first pet's name and the year I got them, no spaces, lower case.",
		help = "login <username> <password> logs in. After that, ls and cat work on the owner's files.",
		fs = function(ctx)
			if not ctx:has("login") then
				return { ["README.txt"] = "This PC is locked. Log in first: login <username> <password>" }
			end
			return {
				["todo.txt"] = "1. Change my password (one day)\n2. Water the plant\n3. Stop leaving sticky notes everywhere",
				["flag.txt"] = {
					read = function(c)
						if not c:need("login", "ACCESS DENIED: log in first.") then return nil end
						c:reveal()
						return "Nice work. Weak passwords fall to a bit of looking around."
					end,
				},
			}
		end,
		commands = {
			login = function(ctx, args)
				local S = ctx.shell.deps.Secrets
				local _, _, _, _, user, pass = person(S)
				if ctx:has("login") then ctx:say("Already logged in. Try ls.") return end
				if #args < 2 then ctx:say("usage: login <username> <password>") return end
				local s = ctx.sess.strikes
				if string.lower(args[1]) ~= user then
					ctx:say("Login failed: no user called " .. args[1] .. ". Check the IT policy for the username format.")
				elseif args[2] ~= pass then
					s[ctx.station] = (s[ctx.station] or 0) + 1
					if s[ctx.station] >= 3 then
						s[ctx.station] = 0
						ctx.shell:lock(ctx.player, ctx.station, 30)
						ctx:say("ACCOUNT LOCKED for 30 seconds after 3 wrong passwords. Real systems do this to stop guessing.")
					else
						ctx:say(string.format("Login failed: wrong password (attempt %d of 3).", s[ctx.station]))
					end
				else
					s[ctx.station] = 0
					ctx:done("login")
					ctx.term.user = user
					ctx:say("Welcome back, " .. user .. ". Type ls to see your files.")
				end
			end,
		},
	},
}

function L.answers(S, uid)
	local _, _, _, _, user, pass = person(S)
	return { "login " .. user .. " " .. pass, "flag: " .. S:flag(uid, "2", "sticky") }
end

return L
