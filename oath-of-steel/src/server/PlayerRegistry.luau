--!strict
-- Estado por jogador dentro da partida (nada é salvo em DataStore nesta fase).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Types = require(ReplicatedStorage.Shared.Types)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)

local states: { [Player]: Types.PlayerState } = {}

local Registry = {}

function Registry.get(player: Player): Types.PlayerState
	local s = states[player]
	if not s then
		s = {
			classId = "Knight",
			gold = Config.Gold.Start,
			armor = 0,
			helmet = false,
			weaponId = "longsword",
			lastAttack = 0,
			lossStreakBonus = 0,
		}
		states[player] = s
	end
	return s
end

function Registry.addGold(player: Player, amount: number)
	local s = Registry.get(player)
	s.gold = math.clamp(s.gold + amount, 0, Config.Gold.Cap)
	Registry.sync(player)
end

function Registry.sync(player: Player)
	local s = Registry.get(player)
	local hp = 0
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hp = hum.Health end
	Net.get("StatSync"):FireClient(player, s.gold, s.armor, hp)
end

Players.PlayerRemoving:Connect(function(p) states[p] = nil end)

return Registry
