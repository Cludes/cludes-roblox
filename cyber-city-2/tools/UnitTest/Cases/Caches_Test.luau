-- Tests for ServerScriptService.CC2.Caches: a cache pays out once, counts, and every key has a fact.
return function(t)
	local Caches = require(game:GetService("ServerScriptService").CC2.Caches:Clone())
	local expect = t.expect

	-- The first download pays XP and says which cache it was; the second pays nothing.
	t.test("a cache pays once", function()
		local d = { xp = 0, bonus = {} }
		local first = Caches.claim(d, "web")
		expect.truthy(string.find(first, "DATA CACHE 1 of 9", 1, true) ~= nil)
		expect.equal(d.xp, Caches.XP)
		local again = Caches.claim(d, "web")
		expect.truthy(string.find(again, "Already downloaded", 1, true) ~= nil)
		expect.equal(d.xp, Caches.XP)
	end)

	-- Unknown keys give nothing.
	t.test("an unknown cache gives nothing", function()
		local d = { xp = 0, bonus = {} }
		Caches.claim(d, "nowhere")
		expect.equal(d.xp, 0)
		expect.equal(Caches.count(d), 0)
	end)

	-- Nine keys, nine facts, all short enough for a toast.
	t.test("every cache has a fact", function()
		expect.equal(#Caches.KEYS, 9)
		for _, k in Caches.KEYS do
			expect.truthy(Caches.FACTS[k] ~= nil and #Caches.FACTS[k] <= 120)
		end
	end)
end
