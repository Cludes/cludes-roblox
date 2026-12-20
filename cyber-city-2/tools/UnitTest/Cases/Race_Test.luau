-- Tests for the Cyber Circuit: the track's centre line (Layout), lap logic (Race.step) and the
-- saved best lap (Progress.normalise).
return function(t)
	local L = require(game:GetService("ReplicatedStorage").CC2.Layout:Clone())
	local Race = require(game:GetService("ServerScriptService").CC2.Race:Clone())
	local Progress = require(game:GetService("ServerScriptService").CC2.Progress:Clone())
	local expect = t.expect

	-- The centre line has no jumps and ends where it starts.
	t.test("circuit centre line is continuous and closed", function()
		local len = L.circuitLength()
		local prev = L.circuitAt(0)
		local worst = 0
		for i = 1, 2000 do
			local p = L.circuitAt(i * len / 2000)
			worst = math.max(worst, (p - prev).Magnitude)
			prev = p
		end
		expect.truthy(worst < len / 2000 + 0.01)
		expect.truthy((L.circuitAt(len - 0.001) - L.circuitAt(0)).Magnitude < 0.01)
	end)

	-- The track stays east of the city's ring road.
	t.test("circuit stays outside the city", function()
		for s = 0, L.circuitLength(), 5 do
			local p = L.circuitAt(s)
			expect.truthy(p.X - L.Circuit.width / 2 > L.CITY_EDGE + 100)
		end
	end)

	local cps = Race.checkpoints(L)
	local function drive(stepSize: number, dtPerStep: number, skip: ((number) -> boolean)?)
		local st, lap = nil, nil
		local now = 0
		local len = L.circuitLength()
		-- Approach the start line, then one full lap and a little more.
		for s = -60, len + 40, stepSize do
			now += dtPerStep
			if not (skip and skip(s)) then
				local laps
				st, laps = Race.step(st, L.circuitAt(s), now, cps, Race.RADIUS)
				lap = lap or laps
			end
		end
		return lap
	end

	-- Driving the whole lap at car speed (11 studs per 0.1 s sample) times it.
	t.test("a full lap is timed", function()
		local lap = drive(11, 0.1)
		expect.truthy(lap ~= nil and math.abs(lap - (L.circuitLength() + 0) / 110) < 1)
	end)

	-- Skipping the far bend (cutting across the infield) gives no lap.
	t.test("a lap that skips a checkpoint does not count", function()
		local len = L.circuitLength()
		local lap = drive(11, 0.1, function(s) return s > len * 0.42 and s < len * 0.58 end)
		expect.equal(lap, nil)
	end)

	-- Best laps load only when they make sense.
	t.test("bestLap is kept only when sensible", function()
		expect.equal(Progress.normalise({ bestLap = 18.456 }).bestLap, 18.46)
		expect.equal(Progress.normalise({ bestLap = 2 }).bestLap, nil)
		expect.equal(Progress.normalise({ bestLap = "fast" }).bestLap, nil)
	end)
end
