-- Real save round trip against the Studio test store (CyberCity2_test, never the live store).
-- Needs Studio API access (Game Settings > Security > Enable Studio Access to API Services).
-- Writes a marker into the player's test record with one Progress object, reads it back with a
-- second one (as a rejoin would), checks XP, a data cache and the best lap survived, then puts
-- the record back as it was.
-- Run (Play, then execute_luau on Server):
--   return game.ServerStorage.CC2TestHook:Invoke("save_roundtrip")
return function(api)
	local p = api.players()[1]
	local Progress = require(game:GetService("ServerScriptService").CC2.Progress:Clone())
	local store, name = Progress.liveStore()
	assert(name == "CyberCity2_test", "refusing to touch " .. name)
	local uid = p.UserId

	local writer = Progress.new(store)
	if not writer:load(uid) then
		return "save round trip: SKIPPED (Studio API access is off, so the store cannot be reached)"
	end
	local d = writer:get(uid)
	local before = table.clone(d)
	before.bonus = table.clone(d.bonus)
	local marker = Random.new():NextInteger(100000, 999999)
	d.xp = marker
	d.bonus.cave = true
	d.bestLap = 21.37
	local saved = writer:save(uid, true)

	local reader = Progress.new(store)
	local loaded = reader:load(uid)
	local got = reader:get(uid)
	local ok = saved == "saved" and loaded and got.xp == marker and got.bonus.cave == true and got.bestLap == 21.37

	-- Put the record back.
	writer.data[uid] = Progress.normalise(before)
	local restored = writer:save(uid, true)
	return string.format("save round trip: %s (save %s, reload %s, xp %s of %d, cache %s, lap %s; restore %s)",
		ok and "PASS" or "FAIL", saved, tostring(loaded), tostring(got and got.xp), marker,
		tostring(got and got.bonus.cave), tostring(got and got.bestLap), restored)
end
