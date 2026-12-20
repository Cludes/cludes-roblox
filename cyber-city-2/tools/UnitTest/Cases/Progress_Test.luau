-- Tests for ServerScriptService.CC2.Progress with a fake store (no real DataStore).
return function(t)
	local Progress = require(game:GetService("ServerScriptService").CC2.Progress:Clone())
	local expect = t.expect
	local noWait = function() end

	-- Fake DataStore: canned reads, recorded writes, optional failures.
	local function fakeStore(initial, failGets, failSets)
		local data = initial or {}
		local store = { gets = 0, sets = {}, data = data }
		function store:GetAsync(key)
			self.gets += 1
			if failGets then error("DataStore down") end
			return data[key]
		end
		function store:UpdateAsync(key, f)
			if failSets then error("DataStore down") end
			local value, uids = f(data[key])
			data[key] = value
			table.insert(self.sets, { key = key, value = value, uids = uids })
			return value
		end
		return store
	end

	-- A failed load must never be followed by a save that overwrites the real record.
	t.test("never saves after a failed load", function()
		local store = fakeStore({ User_5 = { xp = 900 } }, true)
		local p = Progress.new(store, noWait)
		expect.falsy(p:load(5))
		p:get(5).xp = 1
		p:mark(5)
		expect.equal(p:save(5, true), "skipped")
		expect.equal(#store.sets, 0)
		expect.equal(store.data.User_5.xp, 900)
	end)

	-- A load retries before giving up.
	t.test("load retries several times", function()
		local store = fakeStore({}, true)
		Progress.new(store, noWait):load(1)
		expect.truthy(store.gets >= 3)
	end)

	-- Good loads keep the saved values.
	t.test("loads saved data", function()
		local store = fakeStore({ User_7 = { v = 1, xp = 250, handed = { ["1"] = true }, found = {}, hints = {}, bonus = {} } })
		local p = Progress.new(store, noWait)
		expect.truthy(p:load(7))
		expect.equal(p:get(7).xp, 250)
		expect.truthy(p:get(7).handed["1"])
	end)

	-- Saves write the userId (for right-to-be-forgotten) under User_<id>.
	t.test("save passes the userId and the User_ key", function()
		local store = fakeStore({})
		local p = Progress.new(store, noWait)
		p:load(9)
		p:get(9).xp = 10
		p:mark(9)
		expect.equal(p:save(9), "saved")
		expect.equal(store.sets[1].key, "User_9")
		expect.deepEqual(store.sets[1].uids, { 9 })
	end)

	-- Unchanged data is not written again.
	t.test("clean data is not saved", function()
		local store = fakeStore({})
		local p = Progress.new(store, noWait)
		p:load(3)
		expect.equal(p:save(3), "skipped")
		expect.equal(#store.sets, 0)
	end)

	-- A failing save reports failure and keeps the data dirty for the next try.
	t.test("failed save stays dirty", function()
		local store = fakeStore({}, false, true)
		local p = Progress.new(store, noWait)
		p:load(4)
		p:mark(4)
		expect.equal(p:save(4), "failed")
		expect.truthy(p.dirty[4])
	end)

	-- Damaged records load as safe defaults; junk is dropped.
	t.test("normalise drops junk", function()
		local d = Progress.normalise({ xp = -5, handed = { ["1"] = true, ["2"] = "yes", [3] = true }, hints = { ["1"] = 99, ["2"] = 2 } })
		expect.equal(d.xp, 0)
		expect.truthy(d.handed["1"])
		expect.equal(d.handed["2"], nil)
		expect.equal(d.hints["1"], nil)
		expect.equal(d.hints["2"], 2)
		expect.deepEqual(Progress.normalise("garbage"), Progress.blank())
	end)
end
