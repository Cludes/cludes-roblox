-- Run in Studio (execute_luau, Edit). Prints "<instance path> <fnv1a32>" for every Cyber City 2 script,
-- in the format tools/checksum.py compares against the repo.
local roots = {
	game:GetService("ReplicatedStorage"):FindFirstChild("CC2"),
	game:GetService("ServerStorage"):FindFirstChild("CC2Build"),
	game:GetService("ServerStorage"):FindFirstChild("CC2Tests"),
	game:GetService("ServerScriptService"):FindFirstChild("CC2"),
	game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("CC2Client"),
}

local function fnv1a(s: string): string
	local h = 0x811C9DC5
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		-- h * 0x01000193 mod 2^32 = h * 0x193 + (h mod 256) * 2^24, all exact in a double.
		h = (h * 0x193 + bit32.band(h, 0xFF) * 0x1000000) % 4294967296
	end
	return string.format("%08x", h)
end

local function path(inst: Instance): string
	local parts = {}
	local cur = inst
	while cur and cur ~= game do
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(parts, ".")
end

local lines = {}
for _, root in roots do
	if root then
		local list = root:GetDescendants()
		table.insert(list, root)
		for _, s in list do
			if s:IsA("LuaSourceContainer") then
				local src = string.gsub((s :: any).Source, "\r", "")
				src = string.gsub(src, "%s+$", "")
				table.insert(lines, path(s) .. " " .. fnv1a(src))
			end
		end
	end
end
table.sort(lines)
return table.concat(lines, "\n")
