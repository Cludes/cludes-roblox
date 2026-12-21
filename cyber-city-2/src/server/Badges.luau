-- Roblox badges for beating each district boss and Apex Tower. IDS is filled in once the badges
-- exist on the experience; a missing id awards nothing. Badges show on the player's profile.
local Badges = {}

Badges.IDS = {} :: { [string]: number } -- challenge id ("B1".."B8", "F") -> badge id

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
