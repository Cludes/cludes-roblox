-- Level 5: Reset Desk (Downtown, week 4). Account recovery by security questions, answered from
-- the owner's public social feed (OSINT). Clues (per server): the FriendFeed wall screen shows the
-- handle and three posts that answer the three questions.
local World = require(script.Parent.Parent.World)

local L = {
	id = "5",
	slug = "reset",
	title = "Reset Desk",
	week = 4,
	objective = "Take over an account through its password reset by answering security questions from public posts.",
	briefing = "An employee forgot their password and the reset only asks three security questions. Their social feed is on the big screen. Can you get in?",
	lesson = "Security questions are weak when the answers are public. Treat them like passwords (give made-up answers you store safely) and switch on two-factor login.",
	hints = {
		"The FriendFeed screen shows the account's handle and a few posts. Start the reset with: reset <handle without the @>",
		"Each question is answered by one post: the school, the band and the home town.",
		"Answer with: answer <text>, for example: answer Maple Grove Primary. A wrong answer restarts the reset after a short wait.",
	},
}

local FIRST = { "Mo", "Priya", "Tomas", "Ines", "Kai", "Zara", "Felix", "Noor", "Oscar", "Lena" }
local LAST = { "Reyes", "Castell", "Whitlock", "Ambrose", "Delacroix", "Faraday", "Quinlan", "Stroud", "Marlowe", "Petrov" }
local SCHOOLS = { "Maple Grove Primary", "Harbourview Primary", "Cedar Hill Primary", "Bluegum Primary", "Riverside Primary", "Kingfisher Primary" }
local BANDS = { "Neon Nomads", "The Static", "Pixel Riot", "Byte Club", "Glass Wolves", "Echo Engine" }
local CITIES = { "Port Sable", "Ashford Bay", "New Corvin", "Lumen City", "Saltmarsh", "Ironvale" }

local function person(S)
	local first, last = S:pick(0, "l5first", FIRST), S:pick(0, "l5last", LAST)
	return {
		first = first, last = last,
		user = string.lower(first .. last),
		school = S:pick(0, "l5school", SCHOOLS), band = S:pick(0, "l5band", BANDS), city = S:pick(0, "l5city", CITIES),
	}
end

local QUESTIONS = {
	{ key = "school", text = "Security question 1 of 3: What was the name of your first school?" },
	{ key = "band", text = "Security question 2 of 3: What is your favourite band?" },
	{ key = "city", text = "Security question 3 of 3: In which city did you grow up?" },
}

function L.setup(city, S)
	local p = person(S)
	World.set(city, "L05 Reset Desk", "Clue_Feed", table.concat({
		"FRIENDFEED   @" .. p.user .. "  (" .. p.first .. " " .. p.last .. ")",
		"\"Throwback to sports day at " .. p.school .. "!\"",
		"\"Front row for " .. p.band .. " last night. Best band ever!!\"",
		"\"Missing home today. " .. p.city .. ", you raised me.\"",
		"\"First week at the Reset Desk. Wish me luck!\"",
	}, "\n"))
end

local function norm(s: string): string
	return string.lower((string.gsub(s, "%s+", " ")))
end

L.stations = {
	desk = {
		user = "guest",
		banner = "ACCOUNT RECOVERY  |  Reset Desk\nForgot your password?  reset <username>",
		help = "reset <username> starts a reset. answer <text> answers the current question. newpass <password> sets a new password.",
		fs = function(ctx)
			if not ctx:has("newpass") then
				return { ["help.txt"] = "Account recovery: reset <username>, then answer three security questions." }
			end
			return {
				["account"] = {
					["flag.txt"] = {
						read = function(c)
							if not c:need("newpass", "ACCESS DENIED: finish the reset first.") then return nil end
							c:reveal()
							return "Account taken over. The owner never knew."
						end,
					},
					["inbox.txt"] = "From IT: please set real security answers, not your life story.",
				},
			}
		end,
		commands = {
			reset = function(ctx, args)
				local p = person(ctx.shell.deps.Secrets)
				if not args[1] then ctx:say("usage: reset <username>") return end
				if string.lower(args[1]) ~= p.user then ctx:say("No account called " .. args[1] .. ".") return end
				ctx.sess.steps[ctx.id] = {}
				ctx:done("reset")
				ctx.term.q = 1
				ctx:say("Reset started for " .. p.user .. ".")
				ctx:say(QUESTIONS[1].text)
			end,
			answer = function(ctx, args)
				if not ctx:need("reset", "Start a reset first: reset <username>") then return end
				local q = ctx.term.q or 1
				if q > #QUESTIONS then ctx:say("All questions answered. Set a password: newpass <password>") return end
				local p = person(ctx.shell.deps.Secrets)
				local given = norm(table.concat(args, " "))
				if given == norm(p[QUESTIONS[q].key]) then
					ctx:done("q" .. q)
					ctx.term.q = q + 1
					if q < #QUESTIONS then
						ctx:say("Correct.")
						ctx:say(QUESTIONS[q + 1].text)
					else
						ctx:say("Identity confirmed. Choose a new password (8+ characters): newpass <password>")
					end
				else
					ctx.sess.steps[ctx.id] = {}
					ctx.term.q = 1
					ctx.shell:lock(ctx.player, ctx.station, 20)
					ctx:say("Wrong answer. For security the reset is cancelled; start again in 20 seconds.")
				end
			end,
			newpass = function(ctx, args)
				if not (ctx:need("q1") and ctx:need("q2") and ctx:need("q3")) then return end
				if not args[1] or #args[1] < 8 then ctx:say("Password must be at least 8 characters.") return end
				ctx:done("newpass")
				ctx.term.user = person(ctx.shell.deps.Secrets).user
				ctx:say("Password changed. You are logged in. Type ls.")
			end,
		},
	},
}

function L.answers(S, uid)
	local p = person(S)
	return { "reset " .. p.user .. "; answers: " .. p.school .. " / " .. p.band .. " / " .. p.city, "flag: " .. S:flag(uid, "5", "reset") }
end

return L
