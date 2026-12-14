--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Classes = require(ReplicatedStorage.Shared.Classes)
local Net = require(ReplicatedStorage.Shared.Net)
local Registry = require(script.Parent.PlayerRegistry)

local Economy = {}
Economy.buyOpen = false -- MatchService liga/desliga

local function toast(player: Player, msg: string)
	Net.get("Toast"):FireClient(player, msg)
end

-- Compra validada no servidor: só na fase de compra.
function Economy.tryBuy(player: Player, itemId: string)
	if not Economy.buyOpen then return toast(player, "Shop closed") end
	local s = Registry.get(player)

	if itemId == "leather" or itemId == "mail" then
		local a = if itemId == "leather" then Config.Armor.Leather else Config.Armor.Mail
		if s.gold < a.price then return toast(player, "Not enough gold") end
		s.gold -= a.price
		s.armor = a.absorb
		s.helmet = (itemId == "mail")
		Registry.sync(player)
		return
	end

	local weapon = Classes.findWeapon(s.classId, itemId)
	if not weapon then return toast(player, "Not your class weapon") end
	if s.gold < weapon.price then return toast(player, "Not enough gold") end
	s.gold -= weapon.price
	s.weaponId = weapon.id
	Registry.sync(player)
end

function Economy.roundPayout(winners: { Player }, losers: { Player })
	for _, p in winners do
		local s = Registry.get(p)
		s.lossStreakBonus = 0
		Registry.addGold(p, Config.Gold.Win)
	end
	for _, p in losers do
		local s = Registry.get(p)
		local loss = math.min(Config.Gold.LossBase + s.lossStreakBonus, Config.Gold.LossMax)
		s.lossStreakBonus = math.min(s.lossStreakBonus + Config.Gold.LossStreakBonus, Config.Gold.LossMax - Config.Gold.LossBase)
		Registry.addGold(p, loss)
	end
end

Net.get("Buy").OnServerEvent:Connect(function(player, itemId)
	if typeof(itemId) == "string" then Economy.tryBuy(player, itemId) end
end)

return Economy
