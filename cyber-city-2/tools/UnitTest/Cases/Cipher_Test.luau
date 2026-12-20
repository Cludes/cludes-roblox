-- Tests for ServerScriptService.CC2.Cipher: known values and round trips.
return function(t)
	local Cipher = require(game:GetService("ServerScriptService").CC2.Cipher:Clone())
	local expect = t.expect

	-- Caesar keeps case and punctuation and wraps around the alphabet.
	t.test("caesar shifts letters only", function()
		expect.equal(Cipher.caesar("Hello, Zed!", 3), "Khoor, Chg!")
		expect.equal(Cipher.caesar("Khoor", -3), "Hello")
	end)

	-- ROT13 is its own inverse.
	t.test("rot13 twice is the original", function()
		expect.equal(Cipher.rot13("Cyber City"), "Plore Pvgl")
		expect.equal(Cipher.rot13(Cipher.rot13("Cyber City")), "Cyber City")
	end)

	-- Base64 matches the standard test vectors.
	t.test("base64 standard vectors", function()
		expect.equal(Cipher.b64encode("f"), "Zg==")
		expect.equal(Cipher.b64encode("fo"), "Zm8=")
		expect.equal(Cipher.b64encode("foo"), "Zm9v")
		expect.equal(Cipher.b64encode("foobar"), "Zm9vYmFy")
		expect.equal(Cipher.b64decode("Zm9vYmE="), "fooba")
	end)

	-- Invalid base64 is rejected, not garbled.
	t.test("base64 rejects junk", function()
		expect.equal(Cipher.b64decode("abc"), nil)
		expect.equal(Cipher.b64decode("ab!d"), nil)
		expect.equal(Cipher.b64decode("a=bc"), nil)
	end)

	-- Hex round trip, with or without spaces.
	t.test("hex round trip", function()
		expect.equal(Cipher.hexencode("hi"), "6869")
		expect.equal(Cipher.hexdecode("68 69"), "hi")
		expect.equal(Cipher.hexdecode("6g"), nil)
	end)

	-- Binary in 8-bit groups.
	t.test("binary round trip", function()
		expect.equal(Cipher.binencode("A"), "01000001")
		expect.equal(Cipher.bindecode("01101000 01101001"), "hi")
		expect.equal(Cipher.bindecode("0110100"), nil)
	end)

	-- Letter numbers.
	t.test("a1z26 round trip", function()
		expect.equal(Cipher.a1z26encode("Owl"), "15 23 12")
		expect.equal(Cipher.a1z26decode("15 23 12"), "OWL")
		expect.equal(Cipher.a1z26decode("0 27"), nil)
	end)

	-- Morse with word gaps.
	t.test("morse round trip", function()
		expect.equal(Cipher.morseencode("sos hi"), "... --- ... / .... ..")
		expect.equal(Cipher.morsedecode("... --- ... / .... .."), "SOS HI")
		expect.equal(Cipher.morsedecode("......."), "?")
	end)

	-- Every byte survives base64 and hex.
	t.test("all bytes round trip", function()
		local all = {}
		for i = 0, 255 do table.insert(all, string.char(i)) end
		local s = table.concat(all)
		expect.equal(Cipher.b64decode(Cipher.b64encode(s)), s)
		expect.equal(Cipher.hexdecode(Cipher.hexencode(s)), s)
	end)

	-- Unprintable bytes are shown as ?.
	t.test("printable hides control bytes", function()
		expect.equal(Cipher.printable("a\0b\255"), "a?b?")
	end)
end
