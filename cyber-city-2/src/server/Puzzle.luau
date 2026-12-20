-- Builds the common shape of a level: a station whose files must be read (steps), an answer
-- command with strikes and a fair lockout, and a prize file that reveals the flag once solved.
-- Level modules supply only their content. Everything still runs through Shell, so step gating,
-- logging and per-player flags work the same as in hand-written levels.
local Cipher = require(script.Parent.Cipher)

local Puzzle = {}

-- A file whose reading is a step: Puzzle.note("order", function(ctx, S) return text end)
function Puzzle.note(step: string, text: (any, any) -> string)
	return {
		read = function(c)
			c:done(step)
			return text(c, c.shell.deps.Secrets)
		end,
	}
end

-- def: id, slug, title, week, objective, briefing, lesson, hints, setup?, answers,
--   station = key, banner, help?, user?, tools = { "caesar", ... }, commands = { extra tools }?,
--   files = function(ctx, S) -> table   (shown before and after solving),
--   answer = { cmd, usage, args = 1, need = step?, needMsg?, check = function(S, uid, args, ctx) -> bool,
--              ok = text, fail = text?, strikes = 3, lock = 30, lockMsg? },
--   prize = { path = "dir/file.txt", text = "..." }
function Puzzle.level(def)
	local L = {
		id = def.id, slug = def.slug, title = def.title, week = def.week, objective = def.objective,
		briefing = def.briefing, lesson = def.lesson, hints = def.hints, setup = def.setup, answers = def.answers,
	}
	local a = def.answer
	local commands = Cipher.tools(def.tools or {})
	for k, v in def.commands or {} do commands[k] = v end
	commands[a.cmd] = function(ctx, args)
		if ctx:has("solved") then ctx:say("Already done. Type ls.") return end
		if a.need and not ctx:need(a.need, a.needMsg) then return end
		if #args < (a.args or 1) then ctx:say("usage: " .. a.usage) return end
		local s = ctx.sess.strikes
		if a.check(ctx.shell.deps.Secrets, ctx.uid, args, ctx) then
			s[ctx.station] = 0
			ctx:done("solved")
			ctx:say(a.ok)
			return
		end
		s[ctx.station] = (s[ctx.station] or 0) + 1
		local limit = a.strikes or 3
		if s[ctx.station] >= limit then
			s[ctx.station] = 0
			ctx.shell:lock(ctx.player, ctx.station, a.lock or 30)
			ctx:say(a.lockMsg or string.format("LOCKED for %d seconds after %d wrong answers. Check your work and try again.", a.lock or 30, limit))
		else
			ctx:say(string.format("%s (attempt %d of %d)", a.fail or "Wrong.", s[ctx.station], limit))
		end
	end
	L.stations = {
		[def.station] = {
			user = def.user or "guest",
			banner = def.banner,
			help = def.help,
			commands = commands,
			fs = function(ctx)
				local files = def.files(ctx, ctx.shell.deps.Secrets)
				if ctx:has("solved") then
					local dir, file = string.match(def.prize.path, "^(.-)/([^/]+)$")
					files[dir] = files[dir] or {}
					files[dir][file] = {
						read = function(c)
							if not c:need("solved", "ACCESS DENIED: solve it first.") then return nil end
							c:reveal()
							return def.prize.text
						end,
					}
				end
				return files
			end,
		},
	}
	return L
end

return Puzzle
