-- New Year countdown (Config.NewYear): a party at midnight in three time zones every Jan 1.
-- Every server works the schedule out from the clock, like the Slime Storm, so it needs no
-- yearly setup. Being there at midnight pays a bonus, and everyone who plays while it is
-- Jan 1 somewhere on the list gets the exclusive New Year slime once a year.

local Players = game:GetService("Players")

local Config = require(game.ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local EventService = require(script.Parent.EventService)
local Net = require(script.Parent.Net)
local PlotService = require(script.Parent.PlotService)
local Rewards = require(script.Parent.Rewards)

local NewYearService = {}

local N = Config.NewYear
local LENGTH = N.minutes * 60

-- Unix time of Jan 1, 00:00 UTC.
local function jan1(year: number): number
	local y = year - 1
	local days = y * 365 + y // 4 - y // 100 + y // 400
	return (days - 719162) * 86400
end

local function yearOf(now: number): number
	return (os.date("!*t", now) :: any).year
end

-- The next midnight whose party hasn't ended yet: start time, its city and the new year.
function NewYearService.Next(now: number): (number, string, number)
	local year = yearOf(now)
	while true do
		for _, z in N.midnights do
			local start = jan1(year) + z.hour * 3600
			if start + LENGTH > now then
				return start, z.city, year
			end
		end
		year += 1
	end
end

-- Tracked here, not read back from the Event attribute: an admin's event during the party
-- must not make the loop restart it every second.
local partyUntil = 0
local warned: { [string]: boolean } = {}
local askedToFreePen: { [Player]: boolean } = {}

local function countdown(start: number, city: string, year: number)
	Net.FxAll("newYearCountdown", { at = start, city = city, year = year })
end

-- The New Year slime, once per player per year. With full pens it waits for a free one.
local function giveSlimes(key: string)
	for _, player in Players:GetPlayers() do
		local data = DataService.Get(player)
		-- After the first-time guide, so it doesn't get in the way of "buy your first slime".
		if not data or data.newYear[key] or data.tutorial < 99 or not PlotService.GetPlot(player) then
			continue
		end
		if PlotService.AddSlime(player, { id = N.slime, born = os.time() }) then
			data.newYear[key] = true
			Net.Fx(player, "reveal", { name = Config.SlimeName(N.slime), rarity = Config.SlimeById[N.slime].rarity })
			Net.Notify(player, "🎆 Happy New Year! " .. Config.SlimeName(N.slime) .. " is yours to keep.", "epic")
		elseif not askedToFreePen[player] then
			askedToFreePen[player] = true
			Net.Notify(player, "🎆 A New Year slime is waiting for you! Free up a pen to get it.", "epic")
		end
	end
end

local function begin(start: number, seconds: number, city: string, year: number, slimeKey: string?)
	partyUntil = os.time() + seconds
	EventService.Run("NewYear", seconds)
	Net.FxAll("newYear", { city = city, year = year })
	local onTime = os.time() - start <= 30 -- a server opened mid-party: the bonus is for being there
	-- After the "HAPPY NEW YEAR" message, so the rewards don't cover it.
	task.wait(6)
	giveSlimes(slimeKey or tostring(year)) -- before the bonus roll can take the last free pen
	if not onTime then
		return
	end
	local key = tostring(start)
	for _, player in Players:GetPlayers() do
		local data = DataService.Get(player)
		if data and PlotService.GetPlot(player) and not data.newYear[key] then
			data.newYear[key] = true
			local reward = N.midnightReward
			if PlotService.IsRookie(player) then
				-- The cash alone would end their Rookie Shield, so new players just get the roll.
				reward = table.clone(reward)
				reward.cashSeconds, reward.cashMin = nil, nil
			end
			local ok, got = pcall(Rewards.Grant, player, reward)
			if ok then
				Net.Notify(player, "🎆 Midnight bonus: " .. got .. "!", "epic")
			else
				warn("[NewYearService]", got)
			end
		end
	end
end

local function step(now: number)
	local start, city, year = NewYearService.Next(now)
	workspace:SetAttribute("NewYearCity", city)
	workspace:SetAttribute("NextNewYear", start)
	if now >= start then
		if now >= partyUntil then
			task.spawn(begin, start, start + LENGTH - now, city, year)
		end
	else
		for _, m in N.warnMinutes do
			local key = start .. ":" .. m
			if not warned[key] and start - now <= m * 60 then
				warned[key] = true
				-- A server that opens late skips the warnings it missed.
				if start - now > m * 60 - 30 then
					Net.Banner("🎆 It's " .. year .. " in " .. city .. " in " .. m .. (if m == 1 then " minute" else " minutes") .. "! Stay for the midnight bonus.", 8, "event")
				end
			end
		end
		local key = start .. ":go"
		if not warned[key] and start - now <= 11 then
			warned[key] = true
			countdown(start, city, year)
		end
	end
	local thisYear = yearOf(now)
	local since = now - jan1(thisYear)
	if since >= 10 and since < N.slimeHours * 3600 and now % 5 == 0 then
		giveSlimes(tostring(thisYear))
	end
end

function NewYearService.Start()
	Players.PlayerRemoving:Connect(function(player)
		askedToFreePen[player] = nil
	end)
	task.spawn(function()
		while true do
			local ok, err = pcall(step, os.time())
			if not ok then
				warn("[NewYearService]", err)
			end
			task.wait(1)
		end
	end)
end

-- For the Studio debug hook: the last 10 seconds, the party and the slime, right now.
function NewYearService.RunNow(seconds: number?)
	task.spawn(function()
		local start = os.time() + 11
		local year = yearOf(start) + 1
		countdown(start, "STUDIO", year)
		task.wait(start - workspace:GetServerTimeNow())
		for _, player in Players:GetPlayers() do
			local data = DataService.Get(player)
			if data then
				data.newYear.test = nil -- its own key, so testing never uses up the real one
			end
		end
		begin(start, seconds or 60, "STUDIO", year, "test")
	end)
end

return NewYearService
