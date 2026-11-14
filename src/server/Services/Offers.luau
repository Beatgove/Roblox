-- Shop suggestions at the moment a player needs something: a shield right after being
-- robbed, a cash pack when a roll is too expensive, more pens when they're full. The client
-- shows a small card with a Buy button (never a purchase prompt out of nowhere), and each
-- player sees at most one every Config.Offers.gapSeconds.

local Players = game:GetService("Players")

local Config = require(game.ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local Passes = require(script.Parent.Passes)
local Net = require(script.Parent.Net)

local Offers = {}

local lastAny: { [Player]: number } = {}
local lastKey: { [Player]: { [string]: number } } = {}

-- key: a Config.Products or Config.GamePasses key. reason: one line shown on the card.
function Offers.Suggest(player: Player, key: string, reason: string)
	local pass = Config.GamePasses[key]
	local item = pass or Config.Products[key]
	if not item or item.id == 0 or (pass and Passes.Owns(player, key)) then
		return
	end
	local data = DataService.Get(player)
	-- Not during the first-time guide: new players should learn the game first.
	if not data or (data.tutorial or 99) < 99 then
		return
	end
	local t = os.clock()
	local mine = lastKey[player]
	if not mine then
		mine = {}
		lastKey[player] = mine
	end
	if (lastAny[player] and t - lastAny[player] < Config.Offers.gapSeconds) or (mine[key] and t - mine[key] < Config.Offers.repeatSeconds) then
		return
	end
	lastAny[player] = t
	mine[key] = t
	Net.Fx(player, "offer", { key = key, pass = pass ~= nil, reason = reason })
end

Players.PlayerRemoving:Connect(function(player)
	lastAny[player] = nil
	lastKey[player] = nil
end)

return Offers
