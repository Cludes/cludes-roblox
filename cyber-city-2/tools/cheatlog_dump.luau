-- Prints the running server's cheat log (Studio playtests only). The command bar has its own copy
-- of every module, so reading CheatLog there shows an empty log; this goes through the test hook,
-- which hands over the live one.
-- Run (Play, then execute_luau on Server):
--   return game.ServerStorage.CC2TestHook:Invoke("cheatlog_dump")
return function(api)
	local CheatLog = api.internals.CheatLog
	local list = CheatLog.list()
	local out = { string.format("cheat log: %d entries", #list) }
	for _, e in list do
		table.insert(out, CheatLog.format(e))
	end
	return table.concat(out, "\n")
end
