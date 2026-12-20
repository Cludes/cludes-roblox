-- Reverse-engineering tools for the Factory. A level supplies programs: their source lines (shown
-- by cat) and a Luau function that runs them. patch edits the player's own copy of a program, run
-- executes it (the run function sees the patched lines), plus helpers: chars, fromcodes, calc.
--
-- programs(ctx, S) -> { [name]: { lines = { string }, run = (ctx, lines, args) -> string } }
local RevEng = {}

local function base(p: string?): string
	return string.match(p or "", "([^/]+)$") or ""
end

-- A safe calculator: numbers, + - * / % and parentheses. Errors on anything else.
function RevEng.calc(expr: string): number
	local pos = 1
	local function skip()
		while string.sub(expr, pos, pos) == " " do pos += 1 end
	end
	local parseSum
	local function atom(): number
		skip()
		local c = string.sub(expr, pos, pos)
		if c == "(" then
			pos += 1
			local v = parseSum()
			skip()
			if string.sub(expr, pos, pos) ~= ")" then error("missing )", 0) end
			pos += 1
			return v
		elseif c == "-" then
			pos += 1
			return -atom()
		end
		local num = string.match(expr, "^%d+%.?%d*", pos)
		if not num then error("expected a number at position " .. pos, 0) end
		pos += #num
		return tonumber(num) :: number
	end
	local function product(): number
		local v = atom()
		while true do
			skip()
			local op = string.sub(expr, pos, pos)
			if op ~= "*" and op ~= "/" and op ~= "%" then return v end
			pos += 1
			local w = atom()
			if op == "*" then v *= w elseif op == "/" then v /= w else v %= w end
		end
	end
	function parseSum(): number
		local v = product()
		while true do
			skip()
			local op = string.sub(expr, pos, pos)
			if op ~= "+" and op ~= "-" then return v end
			pos += 1
			local w = product()
			if op == "+" then v += w else v -= w end
		end
	end
	local v = parseSum()
	skip()
	if pos <= #expr then error("unexpected '" .. string.sub(expr, pos, pos) .. "'", 0) end
	return v
end

function RevEng.tools(programsFn)
	local function programs(ctx) return programsFn(ctx, ctx.shell.deps.Secrets) end
	local function copy(ctx, name, prog)
		ctx.term.patches = ctx.term.patches or {}
		local own = ctx.term.patches[name]
		if not own then
			own = table.clone(prog.lines)
			ctx.term.patches[name] = own
		end
		return own
	end
	return {
		run = function(ctx, args)
			local name = base(args[1])
			local prog = programs(ctx)[name]
			if not prog then ctx:say("usage: run <program> [arguments]   (ls shows the programs)") return end
			local lines = (ctx.term.patches and ctx.term.patches[name]) or prog.lines
			ctx:say(prog.run(ctx, lines, { table.unpack(args, 2) }))
		end,
		patch = function(ctx, args)
			local name, n = base(args[1]), tonumber(args[2] or "")
			local prog = programs(ctx)[name]
			if not prog or not n or not args[3] then ctx:say("usage: patch <program> <line number> <new code>   (cat shows the line numbers)") return end
			local own = copy(ctx, name, prog)
			if n < 1 or n > #own then ctx:say("patch: " .. name .. " has lines 1 to " .. #own .. ".") return end
			local indent = string.match(own[n], "^(%s*)") or ""
			own[n] = indent .. table.concat(args, " ", 3)
			ctx:say("Patched line " .. n .. " of your copy of " .. name .. ":")
			ctx:say(string.format("%2d  %s", n, own[n]))
		end,
		chars = function(ctx, args)
			local text = table.concat(args, " ")
			if text == "" then ctx:say("usage: chars <text>   (shows each character's code)") return end
			local codes = {}
			for i = 1, #text do table.insert(codes, tostring(string.byte(text, i))) end
			ctx:say(table.concat(codes, " "))
		end,
		fromcodes = function(ctx, args)
			if #args == 0 then ctx:say("usage: fromcodes <n> <n> ...   (turns character codes back into text)") return end
			local out = {}
			for _, a in args do
				local v = tonumber(a)
				if not v or v < 32 or v > 126 then ctx:say("fromcodes: " .. a .. " is not a printable character code (32-126).") return end
				table.insert(out, string.char(v))
			end
			ctx:say(table.concat(out))
		end,
		calc = function(ctx, args)
			local expr = table.concat(args, " ")
			if expr == "" then ctx:say("usage: calc <expression>   e.g. calc (3 + 4) * 2 % 5") return end
			local ok, v = pcall(RevEng.calc, expr)
			ctx:say(ok and tostring(v) or ("calc: " .. tostring(v)))
		end,
	}
end

-- Source listing with line numbers, for cat.
function RevEng.listing(lines: { string }): string
	local out = {}
	for i, l in lines do table.insert(out, string.format("%2d  %s", i, l)) end
	return table.concat(out, "\n")
end

return RevEng
