-- Redeem codes, kept on the server only so players can't read them out of ReplicatedStorage.
-- Players type these in the CODES menu. Each works once per player.
-- cash: flat cash. incomeSeconds: or that many seconds of income if bigger.
-- luckMinutes: minutes of 5x dispenser luck. slime: a slime id to give.
-- from / expires: os.time() before / after which the code does not work (nil = no limit).
return {
	RELEASE = { cash = 1000, luckMinutes = 15, msg = "Welcome! $1K and 15 minutes of 5x LUCK!" },
	SLIMETIME = { cash = 2500, incomeSeconds = 300, msg = "Cash boost!" },
	LUCKY = { luckMinutes = 30, msg = "30 minutes of 5x LUCK!" },
	WINTER = { cash = 5000, luckMinutes = 20, msg = "Happy Winter Fest! $5K and 20 minutes of 5x LUCK!", from = os.time({ year = 2026, month = 12, day = 10, hour = 0 }), expires = os.time({ year = 2027, month = 1, day = 5, hour = 0 }) },
	HAPPY2027 = { cash = 2027, incomeSeconds = 300, luckMinutes = 20, msg = "Happy New Year! Cash and 20 minutes of 5x LUCK!", from = os.time({ year = 2026, month = 12, day = 31, hour = 0 }), expires = os.time({ year = 2027, month = 1, day = 8, hour = 0 }) },
	FREESLIME = { slime = "Codey", msg = "You got the exclusive Codey slime!" },
}
