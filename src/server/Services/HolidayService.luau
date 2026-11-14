-- Holidays (Config.Holidays): special events on the calendar. Every server works out from
-- the UTC date which holiday is on and sets workspace "Holiday" / "HolidayUntil". While one
-- is on, Roller adds its slimes and traits, EventService mixes in its own event, the clients
-- change the sky and the music, and this dresses up the map (DECORATE).

local Players = game:GetService("Players")

local Config = require(game.ReplicatedStorage.Shared.Config)
local Net = require(script.Parent.Net)

local HolidayService = {}

local current: string? = nil
local forced: string? = nil -- set from the Studio debug hook ("off" = none)
local decor: Folder? = nil

-- Unix time (UTC) of a { month, day } date in a given year.
local function utc(year: number, d): number
	local localGuess = os.time({ year = year, month = d.month, day = d.day, hour = 0 })
	local offset = os.time(os.date("!*t", localGuess) :: any) - localGuess
	return localGuess - offset
end

-- The holiday on right now and when it ends.
local function onNow(): (string?, number)
	if forced then
		if forced == "off" then
			return nil, 0
		end
		return forced, os.time() + 3 * 86400
	end
	local t = os.time()
	local year = (os.date("!*t", t) :: any).year
	for key, h in Config.Holidays do
		for _, y in { year - 1, year } do
			local from = utc(y, h.from)
			local to = utc(if h.to.month < h.from.month then y + 1 else y, h.to)
			if t >= from and t < to then
				return key, to
			end
		end
	end
	return nil, 0
end

local function part(props): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = decor
	return p
end

-- Swaps a set of map parts to holiday colours (and back, from their saved colour).
local function recolor(names: { [string]: boolean }, colors: { Color3 }?)
	local map = workspace:FindFirstChild("Map")
	local folder = map and map:FindFirstChild("Decor")
	if not folder then
		return
	end
	local i = 0
	for _, p in folder:GetChildren() do
		if p:IsA("BasePart") and names[p.Name] then
			if p:GetAttribute("BaseColor") == nil then
				p:SetAttribute("BaseColor", p.Color)
			end
			i += 1
			local c = if colors then colors[i % #colors + 1] else p:GetAttribute("BaseColor")
			p.Color = c
			local light = p:FindFirstChildOfClass("PointLight")
			if light then
				light.Color = c
			end
		end
	end
end

-- Decoration builders by holiday key: each fills `decor` with parts (see `part` above).
local DECORATE: { [string]: () -> () } = {}
HolidayService.Part = part -- for builders added to DECORATE

local function undecorate()
	if decor then
		decor:Destroy()
		decor = nil
	end
	recolor({ Bulb = true, BuntingFlag = true }, nil)
end

local function setHoliday(key: string?, untilT: number)
	workspace:SetAttribute("HolidayUntil", untilT)
	if key == current then
		return
	end
	current = key
	workspace:SetAttribute("Holiday", key)
	undecorate()
	if key and DECORATE[key] then
		local folder = Instance.new("Folder")
		folder.Name = "HolidayDecor"
		folder.Parent = workspace:FindFirstChild("Map") or workspace
		decor = folder
		DECORATE[key]()
	end
	if key then
		local h = Config.Holidays[key]
		Net.Banner(h.title .. " IS HERE! " .. h.desc, 10, "event")
	end
end

-- For the Studio debug hook: "off", a holiday key, or nil to follow the calendar again.
function HolidayService.Force(key: string?)
	forced = key
	setHoliday(onNow())
end

function HolidayService.Start()
	setHoliday(onNow())
	task.spawn(function()
		while true do
			task.wait(30)
			setHoliday(onNow())
		end
	end)
	Players.PlayerAdded:Connect(function(player)
		task.delay(8, function()
			local h = current and Config.Holidays[current]
			if h and player.Parent then
				local left = (workspace:GetAttribute("HolidayUntil") or 0) - os.time()
				Net.Notify(player, h.title .. " is on for " .. math.max(1, math.floor(left / 86400)) .. " more days! " .. h.desc, "epic")
			end
		end)
	end)
end

return HolidayService
