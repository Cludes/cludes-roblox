-- Roblox badges for beating each district boss and Apex Tower. IDS is filled in once the badges
-- exist on the experience; a missing id awards nothing. Badges show on the player's profile.
local Badges = {}

-- Challenge id ("B1".."B8", "F") -> badge id. Badges are free only 5 a day per game, so B6, B7,
-- B8 and F are created the day after the first five.
Badges.IDS = {
	B1 = 3311847153694102, -- Uplink Tower Cracked
	B2 = 3156401492558327, -- Clock Tower Cracked
	B3 = 178483419463328, -- Web Spire Cracked
	B4 = 2131295078301209, -- Lighthouse Cracked
	B5 = 4169639704454334, -- Lens Tower Cracked
} :: { [string]: number }

local given: { [number]: { [string]: boolean } } = {}

-- Awards every badge the record has earned, once per player per server.
function Badges.check(player: Player, d: any)
	local mine = given[player.UserId]
	if not mine then
		mine = {}
		given[player.UserId] = mine
	end
	for id, badge in Badges.IDS do
		if d.handed[id] and not mine[id] then
			mine[id] = true
			task.spawn(function()
				local ok, err = pcall(function()
					return game:GetService("BadgeService"):AwardBadgeAsync(player.UserId, badge)
				end)
				if not ok then warn("[CC2] badge " .. id .. " not awarded: " .. tostring(err)) end
			end)
		end
	end
end

return Badges
