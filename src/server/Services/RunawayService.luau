-- Runaway slimes: every few minutes a wild slime hops around the street and the first
-- player to catch it keeps it. Gives a quiet server (few players, nobody to steal from)
-- something to chase, so it comes more often when few players are on (Config.Runaway).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require(game.ReplicatedStorage.Shared.Config)
local PlotService = require(script.Parent.PlotService)
local SlimeModel = require(script.Parent.SlimeModel)
local Roller = require(script.Parent.Roller)
local Net = require(script.Parent.Net)
local Signals = require(script.Parent.Signals)
local Analytics = require(script.Parent.Analytics)

local RunawayService = {}

local rng = Random.new()
local active = false

local function randomSpot(): Vector3
	local area = Config.EventDrops.area
	local z = rng:NextNumber(area.zMin, area.zMax) * (if rng:NextNumber() < 0.5 then 1 else -1)
	return Vector3.new(rng:NextNumber(-area.x, area.x), 0, z)
end

function RunawayService.Spawn()
	if active then
		return
	end
	local cfg = Config.Runaway
	local def = Roller.Slime(cfg.luck)
	local mut = Roller.Mutation(cfg.luck)
	local rarity = Config.RarityByName[def.rarity]
	local name = Config.DisplayName(def.id, mut, nil, nil)

	local model = SlimeModel.Create(def.id, 1, mut, nil, nil)
	local root = model.PrimaryPart
	if not root then
		model:Destroy()
		return
	end
	active = true
	local lift = Vector3.new(0, root.Size.Y / 2 + 0.5, 0)
	local from = randomSpot()
	local to = randomSpot()
	local legStart = os.clock()
	local legTime = math.max((to - from).Magnitude / cfg.speed, 0.5)
	model:PivotTo(CFrame.new(from + lift))

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CatchPrompt"
	prompt.ActionText = "Catch!"
	prompt.ObjectText = name .. " (" .. def.rarity .. ")"
	prompt.HoldDuration = cfg.holdSeconds
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = root
	model.Name = "RunawaySlime"
	model.Parent = workspace

	Net.NotifyAll("🏃 A wild " .. name .. " is loose on the street! First to catch it keeps it!", if rarity.order >= 4 then "epic" else "good")
	Net.FxAll("rareSpawn", { pos = from + lift, color = rarity.color, order = rarity.order })

	local born = os.clock()
	local done = false
	local conn
	local function finish()
		done = true
		active = false
		if conn then
			conn:Disconnect()
		end
		model:Destroy()
	end

	conn = RunService.Heartbeat:Connect(function()
		if done then
			return
		end
		local t = os.clock()
		if t - born > cfg.lifeSeconds then
			finish()
			Net.NotifyAll("💨 The wild " .. name .. " got away!", "info")
			return
		end
		local alpha = (t - legStart) / legTime
		if alpha >= 1 then
			from = to
			to = randomSpot()
			legStart = t
			legTime = math.max((to - from).Magnitude / cfg.speed, 0.5)
			alpha = 0
		end
		local flat = to - from
		local facing = if flat.Magnitude > 0.1 then CFrame.lookAt(Vector3.zero, flat.Unit) else CFrame.identity
		local hop = math.abs(math.sin((t - born) * 5)) * 2
		model:PivotTo(CFrame.new(from:Lerp(to, alpha) + lift + Vector3.new(0, hop, 0)) * facing)
	end)

	prompt.Triggered:Connect(function(player)
		if done or not PlotService.GetPlot(player) then
			return
		end
		local pos = root.Position
		finish()
		Net.FxAll("buy", { pos = pos, color = rarity.color, order = rarity.order })
		Net.Fx(player, "reveal", { name = name, rarity = def.rarity, mut = mut, quiet = rarity.order < 4 and mut == nil })
		PlotService.AddOrPay(player, { id = def.id, born = os.time(), mut = mut })
		Net.NotifyAll("🏃 " .. player.DisplayName .. " caught the wild " .. name .. "!", "good")
		Signals.Progress(player, "catch")
		Analytics.Custom(player, "RunawayCaught", rarity.order)
	end)
end

function RunawayService.Start()
	task.spawn(function()
		while true do
			local cfg = Config.Runaway
			local n = #Players:GetPlayers()
			task.wait(if n <= cfg.quietPlayers then cfg.everyQuiet else cfg.every)
			if #Players:GetPlayers() > 0 then
				local ok, err = pcall(RunawayService.Spawn)
				if not ok then
					active = false
					warn("[Runaway]", err)
				end
			end
		end
	end)
end

return RunawayService
