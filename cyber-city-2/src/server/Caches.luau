--!strict
-- Data caches: nine hidden bonus finds (a shed in every district park, one in the cave). Holding
-- E at a cache downloads it once: +50 XP and a true security fact. The proximity prompt only
-- fires near the cache, so the server needs no other check. Found caches save in Progress.bonus.
local Caches = {}

Caches.XP = 50
Caches.KEYS = { "downtown", "oldtown", "web", "harbour", "forensics", "factory", "crypto", "vault", "cave" }
Caches.FACTS = {
	downtown = "A strong password is long: four random words beat eight symbols you cannot remember.",
	oldtown = "The first recorded computer bug was a real moth, found in a relay in 1947 and taped into the logbook.",
	web = "The padlock in your browser means the connection is encrypted. It does not prove the site is honest.",
	harbour = "Two-factor login stops most stolen-password attacks, because the password alone is no longer enough.",
	forensics = "Deleting a file usually removes only its name; the data stays on the disk until it is overwritten.",
	factory = "Many attacks use security holes that already have a fix. Installing updates closes them.",
	crypto = "Change one letter of a file and its hash changes completely. That is how downloads are checked.",
	vault = "Bug bounty programs pay people who find security holes and report them instead of using them.",
	cave = "The word hacker first meant someone who explores how systems work, not someone who breaks in.",
}

function Caches.count(d: any): number
	local n = 0
	for _, k in Caches.KEYS do
		if d.bonus[k] then n += 1 end
	end
	return n
end

-- Gives the cache to the player's record. Returns the message to show.
function Caches.claim(d: any, key: string): string
	if not Caches.FACTS[key] then return "This cache is empty." end
	if d.bonus[key] then
		return string.format("Already downloaded. You have found %d of %d data caches.", Caches.count(d), #Caches.KEYS)
	end
	d.bonus[key] = true
	d.xp += Caches.XP
	return string.format("DATA CACHE %d of %d: +%d XP.  %s", Caches.count(d), #Caches.KEYS, Caches.XP, Caches.FACTS[key])
end

-- deps: Progress, send, onChange
function Caches.start(deps)
	local CollectionService = game:GetService("CollectionService")
	local function wire(part: Instance)
		local key = part:GetAttribute("Cache")
		if type(key) ~= "string" or part:FindFirstChild("Download") then return end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "Download"
		prompt.ActionText = "Download"
		prompt.ObjectText = "Data cache"
		prompt.HoldDuration = 1
		prompt.MaxActivationDistance = 8
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
		prompt.Triggered:Connect(function(player)
			local d = deps.Progress:get(player.UserId)
			if not d then return end
			local before = d.bonus[key]
			local msg = Caches.claim(d, key)
			if not before then
				deps.Progress:mark(player.UserId)
				deps.onChange(player.UserId)
			end
			deps.send(player, "toast", msg)
		end)
	end
	for _, part in CollectionService:GetTagged("CC2Cache") do wire(part) end
	CollectionService:GetInstanceAddedSignal("CC2Cache"):Connect(wire)
end

return Caches
