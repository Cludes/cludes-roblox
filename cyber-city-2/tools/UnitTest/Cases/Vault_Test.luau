-- Tests for ServerScriptService.CC2.Vault: number bases, shuffles and the short signature.
return function(t)
	-- The original, not a clone: Vault requires CryptoKit, and a clone has no parent.
	local V = require(game:GetService("ServerScriptService").CC2.Vault)
	local expect = t.expect

	-- The same byte in every notation.
	t.test("parse reads every base", function()
		for _, v in { "98", "0x62", "0X62", "0o142", "0b1100010", "'b'" } do
			expect.equal(V.parse(v), 98)
		end
	end)

	-- Junk is not a number.
	t.test("parse refuses junk", function()
		expect.equal(V.parse("0x"), nil)
		expect.equal(V.parse("abc"), nil)
		expect.equal(V.parse("0o9"), nil)
	end)

	-- Shuffling then applying the inverse gives back the original.
	t.test("invert undoes a shuffle", function()
		local perm = { 3, 1, 4, 2 }
		local s = V.shuffle("abcd", perm)
		expect.equal(s, "cadb")
		expect.equal(V.shuffle(s, V.invert(perm)), "abcd")
	end)

	-- The signature is 3 hex digits of the hash.
	t.test("sig is the hash's first 3 hex digits", function()
		local CryptoKit = require(game:GetService("ServerScriptService").CC2.CryptoKit)
		expect.equal(V.sig("hello"), string.sub(CryptoKit.hash("hello"), 1, 3))
		expect.equal(#V.sig("anything"), 3)
	end)
end
