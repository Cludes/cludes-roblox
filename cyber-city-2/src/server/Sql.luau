--!strict
-- A tiny SQL WHERE-clause evaluator, enough for real SQL injection to work the way it does on a
-- real site: the query is built by gluing the player's text into quotes, then parsed. Supports
-- 'strings', numbers, column names, =, AND, OR (AND binds tighter), and -- comments.
-- Pure, so it is unit-tested.
local Sql = {}

export type Row = { [string]: string }

-- Tokens: { kind = "str" | "num" | "id" | "op", v = string }. Errors on an unclosed quote.
function Sql.tokens(q: string): { { kind: string, v: string } }
	local out = {}
	local i = 1
	while i <= #q do
		local c = string.sub(q, i, i)
		if string.match(c, "%s") then
			i += 1
		elseif string.sub(q, i, i + 1) == "--" then
			break -- comment: ignore the rest of the query
		elseif c == "'" then
			local j = string.find(q, "'", i + 1, true)
			if not j then error("SQL syntax error: unclosed quote", 0) end
			table.insert(out, { kind = "str", v = string.sub(q, i + 1, j - 1) })
			i = j + 1
		elseif c == "=" or c == "(" or c == ")" or c == "," or c == "*" or c == ";" then
			table.insert(out, { kind = "op", v = c })
			i += 1
		elseif string.match(c, "%d") then
			local num = string.match(q, "^%d+", i) :: string
			table.insert(out, { kind = "num", v = num })
			i += #num
		elseif string.match(c, "[%a_]") then
			local word = string.match(q, "^[%w_]+", i) :: string
			table.insert(out, { kind = "id", v = string.lower(word) })
			i += #word
		else
			error("SQL syntax error near '" .. c .. "'", 0)
		end
	end
	return out
end

-- Evaluates a WHERE clause (tokens) against one row.
function Sql.matches(toks, row: Row): boolean
	local pos = 1
	local function value(t): string
		if not t then error("SQL syntax error: missing value", 0) end
		if t.kind == "str" or t.kind == "num" then return t.v end
		if t.kind == "id" then
			local v = row[t.v]
			if v == nil then error("SQL error: no column " .. t.v, 0) end
			return v
		end
		error("SQL syntax error near " .. t.v, 0)
	end
	local function comparison(): boolean
		local a = toks[pos]
		local op = toks[pos + 1]
		if not op or op.v ~= "=" then
			-- A bare value counts as true when it is a non-zero number (like 1).
			pos += 1
			return value(a) ~= "0" and value(a) ~= ""
		end
		local b = toks[pos + 2]
		pos += 3
		return value(a) == value(b)
	end
	local function conj(): boolean
		local v = comparison()
		while toks[pos] and toks[pos].kind == "id" and toks[pos].v == "and" do
			pos += 1
			local w = comparison()
			v = v and w
		end
		return v
	end
	local v = conj()
	while toks[pos] and toks[pos].kind == "id" and toks[pos].v == "or" do
		pos += 1
		local w = conj()
		v = v or w
	end
	if toks[pos] and not (toks[pos].kind == "op" and toks[pos].v == ";") then
		error("SQL syntax error near " .. toks[pos].v, 0)
	end
	return v
end

-- Runs "SELECT * FROM t WHERE <where>" over rows; returns the matching rows.
function Sql.select(rows: { Row }, where: string): { Row }
	local toks = Sql.tokens(where)
	local out = {}
	for _, r in rows do
		if Sql.matches(toks, r) then table.insert(out, r) end
	end
	return out
end

return Sql
