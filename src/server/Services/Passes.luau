-- Caches game pass ownership per player.

local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local Config = require(game.ReplicatedStorage.Shared.Config)

local Passes = {}

local owned: { [Player]: { [string]: boolean } } = {}
Passes.Changed = Instance.new("BindableEvent")

-- The client reads this to show OWNED in the shop.
local function publish(player: Player)
	local keys = {}
	local set: { [string]: boolean } = owned[player] or {}
	for key, has in set do
		if has then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	player:SetAttribute("Passes", table.concat(keys, ","))
end

local function check(player: Player, id: number): (boolean, boolean)
	local ok, result = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, id)
	return ok, ok and result == true
end

function Passes.Load(player: Player)
	local set = {}
	local failed: { string } = {}
	for key, pass in Config.GamePasses do
		if Config.StudioOwnsAllPasses and RunService:IsStudio() then
			set[key] = true
		elseif pass.id ~= 0 then
			local ok, has = check(player, pass.id)
			set[key] = has
			if not ok then
				table.insert(failed, key)
			end
		end
	end
	owned[player] = set
	publish(player)
	-- If Roblox didn't answer, a paying player would be missing their pass all session:
	-- keep asking in the background until it does.
	if #failed > 0 then
		task.spawn(function()
			for attempt = 1, 5 do
				task.wait(5 * attempt)
				if owned[player] ~= set then
					return
				end
				for i = #failed, 1, -1 do
					local key = failed[i]
					local ok, has = check(player, Config.GamePasses[key].id)
					if ok then
						table.remove(failed, i)
						if has and owned[player] == set and not set[key] then
							Passes.Grant(player, key)
						end
					end
				end
				if #failed == 0 then
					return
				end
			end
		end)
	end
end

function Passes.Owns(player: Player, key: string): boolean
	local set = owned[player]
	return set ~= nil and set[key] == true
end

function Passes.Grant(player: Player, key: string)
	local set = owned[player]
	if set then
		set[key] = true
		publish(player)
		Passes.Changed:Fire(player, key)
	end
end

function Passes.KeyForId(passId: number): string?
	for key, pass in Config.GamePasses do
		if pass.id == passId and pass.id ~= 0 then
			return key
		end
	end
	return nil
end

function Passes.Release(player: Player)
	owned[player] = nil
end

return Passes
