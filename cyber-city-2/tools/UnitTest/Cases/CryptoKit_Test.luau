-- Tests for ServerScriptService.CC2.CryptoKit: Vigenere, XOR and the tiny-RSA number theory.
return function(t)
	-- The original, not a clone: CryptoKit requires its siblings, and a clone has no parent.
	local K = require(game:GetService("ServerScriptService").CC2.CryptoKit)
	local expect = t.expect

	-- The textbook Vigenere example.
	t.test("vigenere matches the classic example", function()
		expect.equal(K.vigenere("ATTACKATDAWN", "LEMON", 1), "LXFOPVEFRNHR")
		expect.equal(K.vigenere("LXFOPVEFRNHR", "lemon", -1), "ATTACKATDAWN")
	end)

	-- Spaces do not use up key letters.
	t.test("vigenere skips non-letters", function()
		expect.equal(K.vigenere(K.vigenere("hi there", "key", 1), "key", -1), "hi there")
	end)

	-- XOR twice with the same key is the original.
	t.test("xor round trip", function()
		local ct = K.xor("TRADE AT DAWN", "key")
		expect.equal(K.xor(ct, "key"), "TRADE AT DAWN")
	end)

	-- Known plaintext gives back the key.
	t.test("xor with known plaintext reveals the key", function()
		local ct = K.xor("TRADE", "pin")
		expect.equal(K.xor(ct, "TRADE"), "pinpi")
	end)

	-- Factoring small numbers.
	t.test("factor finds both primes", function()
		expect.deepEqual(K.factor(3233), { 53, 61 })
	end)

	-- The RSA textbook numbers: e = 17, phi = 3120 gives d = 2753.
	t.test("modinv gives the RSA private exponent", function()
		expect.equal(K.modinv(17, 3120), 2753)
		expect.equal(K.modinv(6, 9), nil)
	end)

	-- Encrypt then decrypt with the textbook key.
	t.test("powmod round trip with the textbook key", function()
		local c = K.powmod(65, 17, 3233)
		expect.equal(c, 2790)
		expect.equal(K.powmod(c, 2753, 3233), 65)
	end)
end
