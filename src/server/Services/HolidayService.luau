-- Holidays (Config.Holidays): special events on the calendar. Every server works out from
-- the UTC date which holiday is on and sets workspace "Holiday" / "HolidayUntil". While one
-- is on, Roller adds its slimes and traits, EventService mixes in its own event, the clients
-- change the sky and the music, and this dresses up the map (DECORATE).

local Players = game:GetService("Players")

local Config = require(game.ReplicatedStorage.Shared.Config)
local Net = require(script.Parent.Net)
local MapBuilder = require(script.Parent.MapBuilder)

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

-- ===== Winter Fest decorations =====

local WHITE = Color3.fromRGB(245, 248, 255)

-- A snowman standing on the ground, facing along `look`.
local function snowman(pos: Vector3, look: Vector3, size: number)
	local cf = CFrame.lookAt(pos, pos + look)
	local y = 0
	local top = cf
	for i, d in { size, size * 0.72, size * 0.5 } do
		y += d * (if i == 1 then 0.45 else 0.4)
		top = cf * CFrame.new(0, y, 0)
		part({ Name = "Snowman", Shape = Enum.PartType.Ball, Size = Vector3.one * d, CFrame = top, Color = WHITE, Material = Enum.Material.Sand, CanCollide = i == 1 })
		y += d * 0.4
	end
	local head = size * 0.5
	for _, s in { -1, 1 } do
		part({ Name = "SnowmanEye", Shape = Enum.PartType.Ball, Size = Vector3.one * head * 0.14, CFrame = top * CFrame.new(s * head * 0.18, head * 0.1, -head * 0.45), Color = Color3.fromRGB(25, 25, 35), CanCollide = false })
	end
	part({ Name = "SnowmanNose", Size = Vector3.new(head * 0.12, head * 0.12, head * 0.45), CFrame = top * CFrame.new(0, 0, -head * 0.65), Color = Color3.fromRGB(255, 130, 30), CanCollide = false })
	part({ Name = "SnowmanHatBrim", Shape = Enum.PartType.Cylinder, Size = Vector3.new(head * 0.08, head * 0.95, head * 0.95), CFrame = top * CFrame.new(0, head * 0.42, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(30, 30, 40), CanCollide = false })
	part({ Name = "SnowmanHat", Shape = Enum.PartType.Cylinder, Size = Vector3.new(head * 0.5, head * 0.6, head * 0.6), CFrame = top * CFrame.new(0, head * 0.7, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(30, 30, 40), CanCollide = false })
	part({ Name = "SnowmanScarf", Shape = Enum.PartType.Cylinder, Size = Vector3.new(head * 0.2, head * 0.95, head * 0.95), CFrame = top * CFrame.new(0, -head * 0.42, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(220, 50, 60), Material = Enum.Material.Fabric, CanCollide = false })
end

-- A wrapped present with a ribbon.
local function gift(pos: Vector3, size: number, color: Color3, yaw: number)
	local cf = CFrame.new(pos + Vector3.new(0, size / 2, 0)) * CFrame.Angles(0, yaw, 0)
	part({ Name = "Gift", Size = Vector3.one * size, CFrame = cf, Color = color, Material = Enum.Material.SmoothPlastic })
	local ribbon = Color3.fromRGB(255, 225, 90)
	part({ Name = "GiftRibbon", Size = Vector3.new(size * 1.02, size * 1.02, size * 0.18), CFrame = cf, Color = ribbon, CanCollide = false })
	part({ Name = "GiftRibbon", Size = Vector3.new(size * 0.18, size * 1.02, size * 1.02), CFrame = cf, Color = ribbon, CanCollide = false })
	part({ Name = "GiftBow", Shape = Enum.PartType.Ball, Size = Vector3.one * size * 0.35, CFrame = cf * CFrame.new(0, size * 0.6, 0), Color = ribbon, CanCollide = false })
end

-- A big decorated tree: green tiers that get smaller, lights and a star on top.
local function tree(pos: Vector3, height: number)
	part({ Name = "TreeTrunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(height * 0.18, height * 0.1, height * 0.1), CFrame = CFrame.new(pos + Vector3.new(0, height * 0.09, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(110, 75, 45), Material = Enum.Material.Wood })
	local bulbs = { Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 220, 90), Color3.fromRGB(110, 200, 255), WHITE }
	local tiers = 5
	local n = 0
	for i = 1, tiers do
		local width = height * 0.6 * (1 - (i - 1) / (tiers + 0.6))
		local y = height * (0.2 + (i - 1) * 0.15)
		part({ Name = "TreeTier", Shape = Enum.PartType.Cylinder, Size = Vector3.new(height * 0.14, width, width), CFrame = CFrame.new(pos + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(35, 120 + i * 8, 60), Material = Enum.Material.Grass, CanCollide = i == 1 })
		for k = 1, 6 do
			n += 1
			local a = k / 6 * math.pi * 2 + i
			part({ Name = "TreeLight", Shape = Enum.PartType.Ball, Size = Vector3.one * height * 0.035, Position = pos + Vector3.new(math.cos(a) * width / 2, y - height * 0.05, math.sin(a) * width / 2), Color = bulbs[n % #bulbs + 1], Material = Enum.Material.Neon, CanCollide = false })
		end
	end
	local star = part({ Name = "TreeStar", Shape = Enum.PartType.Ball, Size = Vector3.one * height * 0.09, Position = pos + Vector3.new(0, height * 0.93, 0), Color = Color3.fromRGB(255, 225, 90), Material = Enum.Material.Neon, CanCollide = false })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 225, 150)
	light.Range = height
	light.Brightness = 1.5
	light.Shadows = false
	light.Parent = star
end

DECORATE.Winter = function()
	-- Snowmen along both picket fences, facing the street, clear of the base paths.
	for _, side in { 1, -1 } do
		for x = -192, 192, 32 do
			local clear = math.abs(x) > 12
			for _, px in MapBuilder.PlotXs do
				clear = clear and math.abs(x - px) > 12
			end
			if clear then
				snowman(Vector3.new(x, 0, side * 17.5), Vector3.new(0, 0, -side), 3)
			end
		end
	end
	-- Two big trees by the spawn with presents under them.
	local wrap = { Color3.fromRGB(230, 50, 60), Color3.fromRGB(60, 170, 90), Color3.fromRGB(80, 150, 255), Color3.fromRGB(190, 110, 255) }
	for _, x in { -22, 22 } do
		tree(Vector3.new(x, 0, -40), 22)
		for k = 1, 5 do
			local a = k / 5 * math.pi * 2
			gift(Vector3.new(x + math.cos(a) * 8, 0, -40 + math.sin(a) * 8), 1.6 + (k % 3) * 0.5, wrap[k % #wrap + 1], a)
		end
	end
	-- Present piles in the gardens between the bases.
	for _, side in { 1, -1 } do
		for i = 1, #MapBuilder.PlotXs - 1 do
			local x = (MapBuilder.PlotXs[i] + MapBuilder.PlotXs[i + 1]) / 2
			for k = -1, 1 do
				gift(Vector3.new(x + k * 4, 0, side * (MapBuilder.PlotZ - 12)), 2 + (k + 1) * 0.4, wrap[(i + k) % #wrap + 1], k * 0.5)
			end
		end
	end
	-- Red, white and icy street lights and bunting.
	recolor({ Bulb = true }, { Color3.fromRGB(255, 70, 70), WHITE, Color3.fromRGB(120, 200, 255) })
	recolor({ BuntingFlag = true }, { Color3.fromRGB(220, 50, 60), WHITE, Color3.fromRGB(60, 170, 90) })
end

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
