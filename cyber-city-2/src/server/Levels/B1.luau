-- Boss 1: Uplink Tower (Downtown, week 4). Everything from Downtown plus two-factor login.
-- 1. Lobby terminal: the staff directory names the sysadmin; the README gives the username format.
-- 2. Admin terminal: password = team motto (sticky note on the admin's monitor) + the year the tower
--    opened (lobby poster), as the admin's own hint says. Needs the directory read first.
-- 3. Two-factor: the admin's phone on the desk shows a 6-digit code that changes every 30 seconds.
-- 4. The uplink folder opens and the flag is inside.
local World = require(script.Parent.Parent.World)

local L = {
	id = "B1",
	slug = "uplink",
	title = "Uplink Tower",
	week = 4,
	objective = "Chain what Downtown taught (usernames, weak passwords, clues on desks) and beat a two-factor login.",
	briefing = "Uplink Tower's sysadmin guards the city uplink. Find who they are, get their password and get past their two-factor code.",
	lesson = "Two-factor login means a stolen password is not enough. It only works if the second factor stays with its owner: never leave your phone unlocked on your desk.",
	hints = {
		"Start at the lobby terminal: the staff directory says who the sysadmin is and how usernames are made.",
		"The admin's password hint is on the admin terminal. The motto is on a sticky note, the year on the lobby poster.",
		"After logging in, read the code on the phone next to the admin terminal and type: verify <code>. Codes change every 30 seconds.",
	},
}

local FIRST = { "Rory", "Imani", "Corin", "Yara", "Bastian", "Elodie", "Hugo", "Saskia" }
local LAST = { "Vance", "Achterberg", "Mbeki", "Sorensen", "Tanaka", "Okonjo", "Laurent", "Dubois" }
local MOTTOS = { "skyline", "signal", "upward", "beacon", "antenna", "horizon", "relay", "orbit" }
local OTHERS = { { "Ada Finch", "Reception" }, { "Linus Ward", "Security" }, { "Grace Holt", "Facilities" }, { "Alan Pike", "Network ops" } }

local function admin(S)
	local first, last = S:pick(0, "b1first", FIRST), S:pick(0, "b1last", LAST)
	local motto, year = S:pick(0, "b1motto", MOTTOS), S:int(0, "b1year", 1994, 2016)
	return first, last, string.lower(string.sub(first, 1, 1) .. last), motto .. tostring(year), motto, year
end

local function code(S, window: number): string
	return S:digits(0, "b1otp:" .. window, 6)
end
local function window(): number
	return math.floor(os.time() / 30)
end

function L.setup(city, S)
	local _, _, _, _, motto, year = admin(S)
	World.set(city, "B1 Uplink Tower", "Clue_Poster", "UPLINK TOWER\nkeeping the city online\nsince " .. year)
	World.set(city, "B1 Uplink Tower", "Clue_Sticky", "team motto:\n" .. motto)
	task.spawn(function()
		while true do
			local w = window()
			World.set(city, "B1 Uplink Tower", "Clue_Phone", "UPLINK AUTH\n" .. code(S, w) .. "\nnew code in " .. (30 - os.time() % 30) .. " s")
			task.wait(1)
		end
	end)
end

L.stations = {
	lobby = {
		user = "visitor",
		banner = "UPLINK TOWER  |  lobby kiosk\nVisitors: browse the staff folder.",
		fs = function(ctx)
			local first, last = admin(ctx.shell.deps.Secrets)
			local rows = { "UPLINK TOWER STAFF DIRECTORY" }
			for i, o in OTHERS do
				table.insert(rows, string.format("%-18s %s", o[1], o[2]))
				if i == 2 then table.insert(rows, string.format("%-18s %s", first .. " " .. last, "Sysadmin (uplink)")) end
			end
			return {
				staff = {
					["directory.txt"] = {
						read = function(c)
							c:done("directory")
							return table.concat(rows, "\n")
						end,
					},
					["README.txt"] = "Staff log in with their first initial plus surname, lower case (e.g. afinch).",
				},
			}
		end,
	},
	admin = {
		user = "locked",
		banner = "UPLINK ADMIN  |  restricted\nlogin <username> <password>, then verify <code>\nAdmin's password hint: our team motto followed by the year the tower opened.",
		help = "login <username> <password>, then verify <6-digit code> from the admin's phone.",
		fs = function(ctx)
			if not ctx:has("2fa") then return { ["notice.txt"] = "Restricted. Two-factor login required." } end
			return {
				uplink = {
					["flag.txt"] = {
						read = function(c)
							if not c:need("2fa", "ACCESS DENIED: two-factor login first.") then return nil end
							c:reveal()
							return "City uplink controls unlocked. Downtown is yours."
						end,
					},
					["routes.txt"] = "uplink -> harbour relay -> world",
				},
			}
		end,
		commands = {
			login = function(ctx, args)
				if ctx:has("login") then ctx:say("Password accepted already. Now: verify <code>") return end
				if not ctx:need("directory", "Who are you trying to log in as? Nobody here has looked up the staff directory.") then return end
				if #args < 2 then ctx:say("usage: login <username> <password>") return end
				local _, _, user, pass = admin(ctx.shell.deps.Secrets)
				local s = ctx.sess.strikes
				if string.lower(args[1]) == user and args[2] == pass then
					s[ctx.station] = 0
					ctx:done("login")
					ctx:say("Password accepted. Two-factor code required: verify <code> (it is on the admin's phone).")
					return
				end
				s[ctx.station] = (s[ctx.station] or 0) + 1
				if s[ctx.station] >= 3 then
					s[ctx.station] = 0
					ctx.shell:lock(ctx.player, ctx.station, 30)
					ctx:say("LOCKED for 30 seconds after 3 failed logins.")
				else
					ctx:say(string.format("Login failed (attempt %d of 3).", s[ctx.station]))
				end
			end,
			verify = function(ctx, args)
				if ctx:has("2fa") then ctx:say("Already verified. Type ls.") return end
				if not ctx:need("login", "verify comes after a correct password: login first.") then return end
				local S = ctx.shell.deps.Secrets
				local w = window()
				local s = ctx.sess.strikes
				if args[1] and (args[1] == code(S, w) or args[1] == code(S, w - 1)) then
					s[ctx.station] = 0
					ctx:done("2fa")
					ctx.term.user = "sysadmin"
					ctx:say("Two-factor accepted. Welcome, sysadmin. Type ls.")
					return
				end
				s[ctx.station] = (s[ctx.station] or 0) + 1
				if s[ctx.station] >= 3 then
					s[ctx.station] = 0
					ctx.shell:lock(ctx.player, ctx.station, 30)
					ctx:say("LOCKED for 30 seconds after 3 wrong codes. The phone shows a fresh code every 30 seconds.")
				else
					ctx:say(string.format("Wrong or expired code (attempt %d of 3).", s[ctx.station]))
				end
			end,
		},
	},
}

function L.answers(S, uid)
	local first, last, user, pass = admin(S)
	return { "admin " .. first .. " " .. last .. ": login " .. user .. " " .. pass .. "; then verify the phone code", "flag: " .. S:flag(uid, "B1", "uplink") }
end

return L
