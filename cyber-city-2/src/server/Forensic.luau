-- Evidence tools for the Forensics Lab. Each level supplies a case: files (with text, a true type,
-- hidden archive contents, metadata, embedded strings, a steganography payload) and disk images
-- (with deleted entries). Tools find files by name, so paths like evidence/photo.jpg work.
--
-- case(ctx, S) -> {
--   files = { [name]: { text = string?, magic = string?, kind = string?, zip = { [name]: string }?,
--             exif = { {key, value} }?, strings = { string }?, stego = { pass = string, text = string }?,
--             on = { [tool]: (ctx) -> () }? } },
--   disks = { [name]: { { inode = number, name = string, deleted = boolean, text = string } } },
-- }
local Forensic = {}

local function base(p: string?): string
	return string.match(p or "", "([^/]+)$") or ""
end

function Forensic.tools(caseFn)
	local function case(ctx) return caseFn(ctx, ctx.shell.deps.Secrets) end
	local function get(ctx, path)
		local f = (case(ctx).files or {})[base(path)]
		if not f then ctx:say("No such file: " .. tostring(path)) end
		return f
	end
	local function fire(ctx, f, tool)
		if f.on and f.on[tool] then f.on[tool](ctx) end
	end
	local function lines(text: string): { string }
		local out = {}
		for l in string.gmatch(text .. "\n", "([^\n]*)\n") do table.insert(out, l) end
		return out
	end
	return {
		grep = function(ctx, args)
			local pattern, path = args[1], args[2]
			if not pattern or not path then ctx:say("usage: grep <text> <file>   (shows the lines that contain the text)") return end
			local f = get(ctx, path)
			if not f then return end
			local n = 0
			for _, l in lines(f.text or "") do
				if string.find(string.lower(l), string.lower(pattern), 1, true) then
					n += 1
					if n <= 60 then ctx:say(l) end
				end
			end
			if n > 60 then ctx:say(string.format("... %d more lines (narrow your search)", n - 60)) end
			if n == 0 then ctx:say("(no matches)") end
			fire(ctx, f, "grep")
		end,
		count = function(ctx, args)
			local pattern, path = args[1], args[2]
			if not pattern or not path then ctx:say("usage: count <text> <file>   (how many lines contain the text)") return end
			local f = get(ctx, path)
			if not f then return end
			local n = 0
			for _, l in lines(f.text or "") do
				if string.find(string.lower(l), string.lower(pattern), 1, true) then n += 1 end
			end
			ctx:say(tostring(n))
		end,
		file = function(ctx, args)
			local f = get(ctx, args[1])
			if not f then return end
			ctx:say(base(args[1]) .. ": " .. (f.kind or "ASCII text"))
			fire(ctx, f, "file")
		end,
		xxd = function(ctx, args)
			local f = get(ctx, args[1])
			if not f then return end
			local magic = f.magic or "48 65 6c 6c 6f"
			ctx:say("00000000: " .. magic .. "  (first bytes of the file)")
		end,
		unzip = function(ctx, args)
			local f = get(ctx, args[1])
			if not f then return end
			if not f.zip then ctx:say("unzip: " .. base(args[1]) .. " is not a zip archive.") return end
			ctx:say("Archive: " .. base(args[1]))
			for name, text in f.zip do
				ctx:say("  inflating: " .. name)
				ctx:say("  --- " .. name .. " ---")
				ctx:say(text)
			end
			fire(ctx, f, "unzip")
		end,
		exif = function(ctx, args)
			local f = get(ctx, args[1])
			if not f then return end
			if not f.exif then ctx:say("No EXIF metadata.") return end
			for _, kv in f.exif do ctx:say(string.format("%-14s: %s", kv[1], kv[2])) end
			fire(ctx, f, "exif")
		end,
		strings = function(ctx, args)
			local f = get(ctx, args[1])
			if not f then return end
			for _, s in f.strings or { "(no readable text)" } do ctx:say(s) end
			fire(ctx, f, "strings")
		end,
		steghide = function(ctx, args)
			if args[1] ~= "extract" or not args[2] then ctx:say("usage: steghide extract <image> <passphrase>") return end
			local f = get(ctx, args[2])
			if not f then return end
			if not f.stego then ctx:say("steghide: nothing is embedded in " .. base(args[2]) .. ".") return end
			if args[3] ~= f.stego.pass then ctx:say("steghide: could not extract any data with that passphrase!") return end
			ctx:say("wrote extracted data to \"hidden.txt\":")
			ctx:say(f.stego.text)
			fire(ctx, f, "steghide")
		end,
		fls = function(ctx, args)
			local d = (case(ctx).disks or {})[base(args[1])]
			if not d then ctx:say("usage: fls <disk image>   (lists files, * marks deleted ones)") return end
			for _, e in d do ctx:say(string.format("%s r/r %d:  %s", e.deleted and "*" or " ", e.inode, e.name)) end
		end,
		icat = function(ctx, args)
			local d = (case(ctx).disks or {})[base(args[1])]
			local inode = tonumber(args[2] or "")
			if not d or not inode then ctx:say("usage: icat <disk image> <inode>   (prints a file by its number, even a deleted one)") return end
			for _, e in d do
				if e.inode == inode then
					ctx:say(e.text)
					if e.on then e.on(ctx) end
					return
				end
			end
			ctx:say("icat: no inode " .. inode)
		end,
	}
end

-- A folder listing for ls: name -> short description, so files show up in the shell.
function Forensic.listing(caseTable, folder: string): { [string]: any }
	local dir = {}
	for name, f in caseTable.files or {} do dir[name] = f.listing or "(evidence file: inspect it with the lab tools)" end
	for name in caseTable.disks or {} do dir[name] = "(disk image: use fls and icat)" end
	return { [folder] = dir }
end

return Forensic
