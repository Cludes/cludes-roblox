-- Level 3: Default Login Depot (Downtown, week 4). A router still on its factory password.
-- Clues (per server): the label on the router gives its model; the quick-start manual on the wall
-- lists the default login for every model. The player matches the two.
local Secrets = require(script.Parent.Parent.Secrets)
local World = require(script.Parent.Parent.World)

local L = {
	id = "3",
	slug = "default",
	title = "Default Login Depot",
	week = 4,
	objective = "Log in to a device that still uses its factory default password.",
	briefing = "The depot's router was installed in a hurry. Nobody changed the factory login. Find out what it is.",
	lesson = "Routers, cameras and printers ship with default passwords that are printed in public manuals. Change them the day you plug the device in.",
	hints = {
		"Every device has a label with its model. Manuals list the factory login for each model.",
		"Read the model on the router's label, then find that model in the quick-start manual on the wall.",
		"Type: login admin <the password from the manual's row for your model>",
	},
}

local MODELS = { "XR-200", "XR-310", "XR-450", "XR-520", "XR-600", "XR-710" }

local function defaults(S)
	local rows = {}
	for _, m in MODELS do
		rows[m] = S:pick(0, "l3pw" .. m, Secrets.Words) .. S:digits(0, "l3d" .. m, 2)
	end
	return rows, S:pick(0, "l3model", MODELS)
end

function L.setup(city, S)
	local rows, model = defaults(S)
	World.set(city, "L03 Default Login Depot", "Clue_RouterLabel", "NETLINK " .. model .. "\nS/N " .. string.upper(S:hex(0, "l3sn", 8)))
	local lines = { "NETLINK QUICK START", "Factory login (user admin):" }
	for _, m in MODELS do table.insert(lines, m .. "    admin / " .. rows[m]) end
	table.insert(lines, "Change it after setup!")
	World.set(city, "L03 Default Login Depot", "Clue_Manual", table.concat(lines, "\n"))
end

L.stations = {
	router = {
		user = "guest",
		banner = "NETLINK ROUTER  |  admin console\nLogin required:  login <user> <password>",
		help = "login <user> <password> opens the admin console. After that, ls and cat work.",
		fs = function(ctx)
			if not ctx:has("login") then
				return { ["status.txt"] = "Router online. Admin login required." }
			end
			return {
				["config.txt"] = {
					read = function(c)
						if not c:need("login", "ACCESS DENIED: log in first.") then return nil end
						c:reveal()
						return "wifi_name = DEPOT-WIFI\nadmin_password = (factory default)\nremote_admin = ON  (very bad idea)"
					end,
				},
				["logs.txt"] = "boot ok\nadmin login from the internet: 4 attempts today",
			}
		end,
		commands = {
			login = function(ctx, args)
				if ctx:has("login") then ctx:say("Already logged in. Try ls.") return end
				if #args < 2 then ctx:say("usage: login <user> <password>") return end
				local rows, model = defaults(ctx.shell.deps.Secrets)
				local s = ctx.sess.strikes
				if string.lower(args[1]) == "admin" and args[2] == rows[model] then
					s[ctx.station] = 0
					ctx:done("login")
					ctx.term.user = "admin"
					ctx:say("Welcome, admin. Type ls.")
					return
				end
				s[ctx.station] = (s[ctx.station] or 0) + 1
				if s[ctx.station] >= 3 then
					s[ctx.station] = 0
					ctx.shell:lock(ctx.player, ctx.station, 30)
					ctx:say("LOCKED for 30 seconds after 3 failed logins. Check the label and the manual again.")
				else
					ctx:say(string.format("Login failed (attempt %d of 3).", s[ctx.station]))
				end
			end,
		},
	},
}

function L.answers(S, uid)
	local rows, model = defaults(S)
	return { "model " .. model .. ": login admin " .. rows[model], "flag: " .. S:flag(uid, "3", "default") }
end

return L
