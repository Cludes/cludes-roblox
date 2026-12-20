--!strict
-- Helpers for the Vault District: reading numbers written in any base, position shuffles and
-- their inverses, a short (and so forgeable) signature, plus the terminal tools that use them.
-- Pure functions, unit-tested.
local CryptoKit = require(script.Parent.CryptoKit)

local Vault = {}

-- A value written as decimal (98), hex (0x62), octal (0o142), binary (0b1100010) or a quoted
-- character ('b'). Returns nil when it is none of those.
function Vault.parse(v: string): number?
	local ch = string.match(v, "^'(.)'$")
	if ch then return string.byte(ch) end
	local prefix, digits = string.match(string.lower(v), "^0([xob])(%w+)$")
	if prefix then
		return tonumber(digits, prefix == "x" and 16 or prefix == "o" and 8 or 2)
	end
	if string.match(v, "^%d+$") then return tonumber(v) end
	return nil
end

-- out[i] = text[perm[i]]: perm says which input position lands in each output position.
function Vault.shuffle(text: string, perm: { number }): string
	local out = table.create(#perm)
	for i, src in perm do out[i] = string.sub(text, src, src) end
	return table.concat(out)
end

function Vault.invert(perm: { number }): { number }
	local inv = table.create(#perm)
	for i, src in perm do inv[src] = i end
	return inv
end

-- The strongroom's signature: the first 3 hex digits of the hash. Only 4096 possible values.
function Vault.sig(text: string): string
	return string.sub(CryptoKit.hash(text), 1, 3)
end

local function toBase(n: number, b: number): string
	if n == 0 then return "0" end
	local digits = "0123456789abcdef"
	local out = ""
	while n > 0 do
		local d = n % b
		out = string.sub(digits, d + 1, d + 1) .. out
		n = n // b
	end
	return out
end

function Vault.tools(perm: { number }?)
	return {
		convert = function(ctx, args)
			local n = args[1] and Vault.parse(args[1])
			if not n or n > 1e6 then
				ctx:say("usage: convert <value>   e.g. convert 98, convert 0x62, convert 0o142, convert 0b1100010, convert 'b'")
				return
			end
			local ch = (n >= 32 and n <= 126) and string.char(n) or "(not printable)"
			ctx:say(string.format("dec %d   hex 0x%s   oct 0o%s   bin 0b%s   char %s", n, toBase(n, 16), toBase(n, 8), toBase(n, 2), ch))
		end,
		scramble = function(ctx, args)
			local p = perm or {}
			local text = args[1]
			if not text or #text ~= #p or #args > 1 then
				ctx:say(string.format("usage: scramble <text of exactly %d characters, no spaces>   (runs the door's shuffle on it)", #p))
				return
			end
			ctx:say(Vault.shuffle(text, p))
		end,
		forge = function(ctx, args)
			local target, text = args[1], table.concat(args, " ", 2)
			if not target or not string.match(target, "^%x%x%x$") or text == "" then
				ctx:say("usage: forge <3-digit signature> <text>   (tries <text> #1, #2, ... until the signature matches)")
				return
			end
			target = string.lower(target)
			for n = 1, 50000 do
				local candidate = text .. " #" .. n
				if Vault.sig(candidate) == target then
					ctx:say(string.format("MATCH after %d tries: %s   (sig %s)", n, candidate, target))
					return
				end
			end
			ctx:say("No match in 50000 tries.")
		end,
	}
end

return Vault
