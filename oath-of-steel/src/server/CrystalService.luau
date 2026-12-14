--!strict
-- Plantar/desarmar o cristal. O MatchService escuta onPlanted/onDefused/onExploded.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Registry = require(script.Parent.PlayerRegistry)

local Crystal = {}
Crystal.enabled = false
Crystal.planted = false
Crystal.onPlanted = nil :: (() -> ())?
Crystal.onDefused = nil :: ((defuser: Player) -> ())?
Crystal.onExploded = nil :: (() -> ())?

local ALTAR_RADIUS = 6 -- studs do centro do altar para poder plantar/desarmar
local channels: { [Player]: { kind: string, progress: number, lastTick: number } } = {}
local fuseThread: thread? = nil

local function altars(): { BasePart }
	local out = {}
	for _, inst in workspace:GetChildren() do
		if inst:IsA("BasePart") and (inst.Name == "AltarA" or inst.Name == "AltarB") then
			table.insert(out, inst)
		end
	end
	return out
end

local function nearAltar(player: Player): boolean
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return false end
	for _, altar in altars() do
		if (altar.Position - root.Position).Magnitude <= ALTAR_RADIUS then return true end
	end
	return false
end

function Crystal.reset()
	Crystal.planted = false
	table.clear(channels)
	if fuseThread then task.cancel(fuseThread); fuseThread = nil end
end

local function finishPlant()
	Crystal.planted = true
	table.clear(channels)
	if Crystal.onPlanted then Crystal.onPlanted() end
	fuseThread = task.delay(Config.Round.FuseTime, function()
		fuseThread = nil
		if Crystal.planted and Crystal.onExploded then Crystal.onExploded() end
	end)
end

local function finishDefuse(player: Player)
	Crystal.planted = false
	if fuseThread then task.cancel(fuseThread); fuseThread = nil end
	Registry.addGold(player, Config.Gold.Defuse)
	if Crystal.onDefused then Crystal.onDefused(player) end
end

-- Canalização por "ticks" vindos do cliente, revalidada no servidor a cada tick.
-- Progresso de desarme sobrevive a interrupções menores que DefuseGraceSeconds.
Net.get("ObjectiveAction").OnServerEvent:Connect(function(player, action)
	if not Crystal.enabled then return end
	local isAttacker = player.Team ~= nil and player.Team.Name == Config.Teams.Attackers
	local now = os.clock()

	if action == "cancel" then
		local ch = channels[player]
		if ch and ch.kind == "plant" then channels[player] = nil end
		-- desarme: mantém progresso; a janela de graça decide na retomada
		return
	end
	if action ~= "plant" and action ~= "defuse" then return end
	if action == "plant" and (Crystal.planted or not isAttacker) then return end
	if action == "defuse" and (not Crystal.planted or isAttacker) then return end
	if not nearAltar(player) then return end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end

	local ch = channels[player]
	if ch and ch.kind == action then
		local gap = now - ch.lastTick
		if action == "defuse" and gap > Config.Crystal.DefuseGraceSeconds + 0.5 then
			ch.progress = 0 -- interrupção longa: perde o progresso
		end
		ch.progress += math.min(gap, 0.5) -- cliente manda tick ~4x/s; limita trapaça
		ch.lastTick = now
	else
		channels[player] = { kind = action, progress = 0, lastTick = now }
		ch = channels[player]
	end
	assert(ch)

	local needed = if action == "plant" then Config.Crystal.PlantTime else Config.Crystal.DefuseTime
	if ch.progress >= needed then
		channels[player] = nil
		if action == "plant" then finishPlant() else finishDefuse(player) end
	end
end)

return Crystal
