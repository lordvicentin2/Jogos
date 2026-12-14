--!strict
-- Máquina de estados da partida (modo Cristal): Buy -> Combat -> [Planted] -> RoundEnd.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Registry = require(script.Parent.PlayerRegistry)
local Economy = require(script.Parent.EconomyService)
local Combat = require(script.Parent.CombatService)
local Crystal = require(script.Parent.CrystalService)

local Match = {}
local phase: string = "Lobby"
local score: { [string]: number } = { Attackers = 0, Defenders = 0 }
local roundNumber = 0
local roundThread: thread? = nil
local MIN_PLAYERS = 2

local function team(name: string): Team
	local t = Teams:FindFirstChild(name) :: Team?
	if not t then
		t = Instance.new("Team")
		assert(t)
		t.Name = name
		t.AutoAssignable = false
		t.Parent = Teams
	end
	return t :: Team
end

local function playersOf(name: string): { Player }
	local out = {}
	for _, p in Players:GetPlayers() do
		if p.Team and p.Team.Name == name then table.insert(out, p) end
	end
	return out
end

local function broadcast(endsAt: number)
	Net.get("PhaseChanged"):FireAllClients(phase, endsAt, score.Attackers, score.Defenders, roundNumber)
end

local function setPhase(p: string, duration: number)
	phase = p
	Economy.buyOpen = (p == "Buy")
	Combat.active = (p == "Combat" or p == "Planted")
	Crystal.enabled = Combat.active
	broadcast(workspace:GetServerTimeNow() + duration)
end

local function aliveCount(name: string): number
	local n = 0
	for _, p in playersOf(name) do
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then n += 1 end
	end
	return n
end

local function respawnAll()
	for _, p in Players:GetPlayers() do
		p:LoadCharacter()
		task.defer(Registry.sync, p)
	end
end

local function swapSides()
	for _, p in playersOf(Config.Teams.Attackers) do p.Team = team(Config.Teams.Defenders) end
	for _, p in playersOf(Config.Teams.Defenders) do p.Team = team(Config.Teams.Attackers) end
	score.Attackers, score.Defenders = score.Defenders, score.Attackers
	for _, p in Players:GetPlayers() do
		local s = Registry.get(p)
		s.gold = Config.Gold.Start
		s.lossStreakBonus = 0
	end
end

local function endRound(winner: string)
	if roundThread then task.cancel(roundThread); roundThread = nil end
	Crystal.reset()
	score[winner] += 1
	local loser = if winner == Config.Teams.Attackers then Config.Teams.Defenders else Config.Teams.Attackers
	Economy.roundPayout(playersOf(winner), playersOf(loser))
	setPhase("RoundEnd", Config.Round.EndTime)
	task.wait(Config.Round.EndTime)

	if score[winner] >= Config.Round.RoundsToWin then
		setPhase("MatchEnd", 10)
		task.wait(10)
		score.Attackers, score.Defenders = 0, 0
		roundNumber = 0
		phase = "Lobby"
		Match.tryStart()
		return
	end
	if roundNumber == Config.Round.SwapAfterRound then swapSides() end
	Match.startRound()
end

function Match.startRound()
	roundNumber += 1
	Crystal.reset()
	respawnAll()
	setPhase("Buy", Config.Round.BuyTime)
	roundThread = task.spawn(function()
		task.wait(Config.Round.BuyTime)
		setPhase("Combat", Config.Round.CombatTime)
		local deadline = os.clock() + Config.Round.CombatTime
		while os.clock() < deadline and phase == "Combat" do task.wait(0.25) end
		if phase == "Combat" then
			-- tempo acabou sem plantar: defensores vencem
			roundThread = nil
			endRound(Config.Teams.Defenders)
		end
	end)
end

function Match.tryStart()
	if phase ~= "Lobby" or #Players:GetPlayers() < MIN_PLAYERS then return end
	-- distribui nos dois times alternadamente
	local i = 0
	for _, p in Players:GetPlayers() do
		p.Team = team(if i % 2 == 0 then Config.Teams.Attackers else Config.Teams.Defenders)
		i += 1
	end
	Match.startRound()
end

-- Eventos do cristal
Crystal.onPlanted = function()
	if roundThread then task.cancel(roundThread); roundThread = nil end
	for _, p in playersOf(Config.Teams.Attackers) do Registry.addGold(p, Config.Gold.PlantTeam) end
	setPhase("Planted", Config.Round.FuseTime)
end
Crystal.onDefused = function(_defuser) endRound(Config.Teams.Defenders) end
Crystal.onExploded = function() endRound(Config.Teams.Attackers) end

-- Eliminação: checada a cada morte
Combat.onKill = function(_killer, _victim, _melee)
	if phase == "Combat" then
		if aliveCount(Config.Teams.Defenders) == 0 then endRound(Config.Teams.Attackers)
		elseif aliveCount(Config.Teams.Attackers) == 0 then endRound(Config.Teams.Defenders) end
	end
	-- Em "Planted", só desarme ou explosão decidem (GDD).
end

Net.get("SelectClass").OnServerEvent:Connect(function(player, classId)
	local Classes = require(ReplicatedStorage.Shared.Classes)
	if typeof(classId) == "string" and Classes.Classes[classId] and phase ~= "Combat" and phase ~= "Planted" then
		local s = Registry.get(player)
		s.classId = classId
		s.weaponId = Classes.Classes[classId].weapons[1].id
	end
end)

Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(char)
		local Classes = require(ReplicatedStorage.Shared.Classes)
		local s = Registry.get(p)
		local class = Classes.Classes[s.classId]
		local hum = char:WaitForChild("Humanoid") :: Humanoid
		hum.MaxHealth = class.maxHealth
		hum.Health = class.maxHealth
		hum.WalkSpeed = Config.Combat.BaseWalkSpeed * class.speedMult
		s.armor = math.max(s.armor, class.naturalArmor)
	end)
	task.wait(1)
	Match.tryStart()
end)

return Match
