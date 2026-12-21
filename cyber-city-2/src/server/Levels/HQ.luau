-- Cyber HQ: hand in flags, see missions and rank. Not a challenge itself (id "hq").
local Layout = require(game:GetService("ReplicatedStorage"):WaitForChild("CC2"):WaitForChild("Layout"))

local HQ = { id = "hq", title = "Cyber HQ" }

-- Where a challenge is, in words a player can follow.
local function whereIs(id: string): string
	if id == "F" then return "Apex Tower, in The Core at the end of Root Boulevard" end
	if string.sub(id, 1, 1) == "B" then
		local d = Layout.Districts[tonumber(string.sub(id, 2))]
		return string.format("%s, the boss tower on %s in %s", d.boss, d.ew, d.name)
	end
	local n = tonumber(id) :: number
	local d = Layout.levelDistrict(n)
	return string.format("%d %s, %s", n, d.ew, d.name)
end
HQ.whereIs = whereIs

local function titleOf(levels, id: string): string
	local lvl = levels[id]
	if lvl then return lvl.title end
	if id == "F" then return "Apex Tower" end
	if string.sub(id, 1, 1) == "B" then return Layout.Districts[tonumber(string.sub(id, 2))].boss end
	return Layout.Levels[tonumber(id)].title
end

local function label(id: string): string
	if id == "F" then return "FINAL" end
	if string.sub(id, 1, 1) == "B" then return "BOSS " .. string.sub(id, 2) end
	return "LEVEL " .. id
end

HQ.stations = {
	desk = {
		user = "agent",
		banner = "CYBER HQ  |  Mission control\nHand in flags with:  submit CC2{...}\nSee what to do next:  missions",
		help = "submit <flag> hands in a flag. missions shows your next job. rank shows your XP.",
		fs = function(ctx)
			return {
				["readme.txt"] = "Welcome, agent. Every building with a number is a mission.\nFind the flag inside, bring it here and type: submit <flag>\nStuck? Type hint at the level's terminal (it costs a little XP).\nPress M for the city map. Pick a mission there and a beam leads you to it.",
				["ranks.txt"] = (function()
					local lines = {}
					for _, r in ctx.shell.deps.Rules.Ranks do table.insert(lines, string.format("%6d XP  %s", r.xp, r.name)) end
					return table.concat(lines, "\n")
				end)(),
			}
		end,
		commands = {
			submit = function(ctx, args)
				local flag = args[1]
				local deps = ctx.shell.deps
				if not flag or not string.match(flag, "^CC2{[%w_]+}$") then
					ctx:say("usage: submit CC2{something_1a2b3c4d}")
					return
				end
				local d = deps.Progress:get(ctx.uid)
				if not d then ctx:say("Your save is still loading. Try again in a moment.") return end
				local match
				for id, lvl in deps.Levels do
					if lvl.slug and deps.Secrets:flag(ctx.uid, id, lvl.slug) == flag then match = id end
				end
				if not match then
					-- Someone else's flag? Flags are personal, so that means it was shared.
					for uid in ctx.shell.sessions do
						if uid ~= ctx.uid then
							for id, lvl in deps.Levels do
								if lvl.slug and deps.Secrets:flag(uid, id, lvl.slug) == flag then
									deps.CheatLog.add(ctx.player, "copied flag", string.format("level %s flag of user %d", id, uid))
									ctx:say("REFUSED: that flag belongs to another agent. Flags are personal: uncover your own.")
									return
								end
							end
						end
					end
					ctx:say("Unknown flag. Check the spelling: flags look like CC2{word_1a2b3c4d}.")
					return
				end
				if d.handed[match] then ctx:say("Already handed in: " .. label(match) .. " " .. titleOf(deps.Levels, match) .. ".") return end
				if deps.Rules.status(match, d) == "locked" then
					deps.CheatLog.add(ctx.player, "locked hand-in", "flag for " .. match .. " before its prerequisites")
					ctx:say("REFUSED: that mission is still locked for you. Type missions.")
					return
				end
				if not ctx.sess.revealed[match] then
					deps.CheatLog.add(ctx.player, "flag without proof", "flag for " .. match .. " not uncovered this session")
					ctx:say("REFUSED: HQ has no record of you uncovering this flag in this session.")
					ctx:say("Flags change every server. Go back and finish the level's last step to get today's flag.")
					return
				end
				d.handed[match] = true
				local xp = deps.Rules.reward(match, d.hints[match] or 0)
				d.xp += xp
				deps.Progress:mark(ctx.uid)
				ctx:say(string.format("ACCEPTED: %s %s.  +%d XP  (total %d, rank: %s)", label(match), titleOf(deps.Levels, match), xp, d.xp, deps.Rules.rank(d.xp)))
				local lvl = deps.Levels[match]
				if lvl and lvl.lesson then ctx:say("Lesson: " .. lvl.lesson) end
				local nxt = deps.Rules.next(d)
				if nxt then
					ctx:say(string.format("Next: %s %s at %s.", label(nxt), titleOf(deps.Levels, nxt), whereIs(nxt)))
				else
					ctx:say("That was everything. You beat Cyber City.")
				end
				if deps.onChange then deps.onChange(ctx.uid) end
			end,
			missions = function(ctx, _args)
				local deps = ctx.shell.deps
				local d = deps.Progress:get(ctx.uid)
				if not d then ctx:say("Your save is still loading.") return end
				local nxt = deps.Rules.next(d)
				local caches = 0
				for _ in d.bonus do caches += 1 end
				local cacheLine = string.format("Data caches found: %d of 9. They are hidden around the city; explore to find them.", caches)
				if not nxt then
					ctx:say("Every mission is done. Legend.")
					ctx:say(cacheLine)
					if deps.Daily and d.daily ~= deps.Daily.day(os.time()) then ctx:say("Daily mission waiting: type  daily  at any terminal.") end
					return
				end
				local lvl = deps.Levels[nxt]
				ctx:say(string.format("NEXT: %s %s", label(nxt), titleOf(deps.Levels, nxt)))
				ctx:say("Where: " .. whereIs(nxt))
				if lvl then
					ctx:say("Course week " .. tostring(lvl.week) .. ": " .. Layout.Weeks[lvl.week])
					ctx:say("Objective: " .. lvl.objective)
					ctx:say("Briefing: " .. lvl.briefing)
				else
					ctx:say("(This mission is still being built.)")
				end
				local done = 0
				for _, id in deps.Rules.Chain do if d.handed[id] then done += 1 end end
				ctx:say(string.format("Progress: %d of %d handed in. Open the MAP to see them all.", done, #deps.Rules.Chain))
				ctx:say(cacheLine)
				if deps.Daily and d.daily ~= deps.Daily.day(os.time()) then ctx:say("Daily mission waiting: type  daily  at any terminal.") end
			end,
			rank = function(ctx, _args)
				local d = ctx.shell.deps.Progress:get(ctx.uid)
				if not d then return end
				ctx:say(string.format("%d XP, rank: %s", d.xp, ctx.shell.deps.Rules.rank(d.xp)))
				for _, r in ctx.shell.deps.Rules.Ranks do
					if r.xp > d.xp then ctx:say(string.format("Next rank %s at %d XP.", r.name, r.xp)) break end
				end
			end,
		},
	},
}

return HQ
