-- Server-wide events: every few minutes a random event (Golden Hour, Lava Storm, Candy Party,
-- Cash Frenzy, Lucky Hour, and holiday ones) runs for everyone. Other services read Roller.ActiveEvent().

local Config = require(game.ReplicatedStorage.Shared.Config)
local Net = require(script.Parent.Net)

local EventService = {}

local last: string? = nil
local count = 0

function EventService.Run(key: string, seconds: number?, byName: string?)
	local def = Config.Events[key]
	if not def then
		return
	end
	local length = seconds or Config.EventSeconds
	last = key
	workspace:SetAttribute("Event", key)
	workspace:SetAttribute("EventStart", workspace:GetServerTimeNow())
	workspace:SetAttribute("EventUntil", workspace:GetServerTimeNow() + length)
	local who = if byName then byName .. " started " else ""
	Net.Banner(who .. def.title .. "! " .. def.desc, length, "event")
	Net.FxAll("event", { key = key })
end

-- Seconds left of a scheduled event (the Slime Storm, the New Year party), or 0. Nothing
-- random or bought should cut one of those short.
function EventService.ScheduledLeft(): number
	local def = Config.Events[workspace:GetAttribute("Event") or ""]
	if not def or not def.scheduled then
		return 0
	end
	return math.max(0, (workspace:GetAttribute("EventUntil") or 0) - workspace:GetServerTimeNow())
end

function EventService.Start()
	task.spawn(function()
		while true do
			task.wait(Config.EventEverySeconds)
			-- Admin Abuse runs its own back-to-back chain.
			if (workspace:GetAttribute("AdminAbuseUntil") or 0) > workspace:GetServerTimeNow() then
				continue
			end
			-- The Slime Storm and the New Year party own the sky while they run.
			if EventService.ScheduledLeft() > 0 then
				continue
			end
			-- During a holiday, every few events is the holiday's own (Config.Holidays).
			count += 1
			local holiday = workspace:GetAttribute("Holiday")
			local h = holiday and Config.Holidays[holiday]
			if h and count % h.eventEvery == 0 and Config.Events[h.event] then
				EventService.Run(h.event)
				continue
			end
			-- Never the same event twice in a row.
			local options = {}
			for _, k in Config.EventKeys do
				if k ~= last then
					table.insert(options, k)
				end
			end
			EventService.Run(options[math.random(1, #options)])
		end
	end)
end

return EventService
