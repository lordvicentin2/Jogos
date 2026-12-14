--!strict
-- Dano 100% no servidor: cooldown, alcance e linha de visão validados aqui.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(ReplicatedStorage.Shared.Config)
local Classes = require(ReplicatedStorage.Shared.Classes)
local Net = require(ReplicatedStorage.Shared.Net)
local Registry = require(script.Parent.PlayerRegistry)

local Combat = {}
Combat.active = false -- MatchService liga durante Combat/Planted
Combat.onKill = nil :: ((killer: Player, victim: Player, melee: boolean) -> ())?

local RANGE_SLACK = 1.25 -- tolerância de latência no alcance

local function applyDamage(attacker: Player, victimChar: Model, base: number, headshotMult: number, headshot: boolean)
	local hum = victimChar:FindFirstChildOfClass("Humanoid")
	local victim = Players:GetPlayerFromCharacter(victimChar)
	if not hum or not victim or hum.Health <= 0 then return end
	if victim.Team == attacker.Team then return end -- sem fogo amigo nesta fase

	local s = Registry.get(victim)
	local dmg = base
	if headshot then
		local mult = if s.helmet then 1 + (headshotMult - 1) * Config.Combat.HelmetHeadshotFactor else headshotMult
		dmg *= mult
	end
	-- Armadura absorve: consome pontos de armadura antes da vida.
	local absorbed = math.min(s.armor, dmg * 0.5)
	s.armor -= absorbed
	dmg -= absorbed
	hum:TakeDamage(dmg)
	Registry.sync(victim)

	if hum.Health <= 0 then
		local weapon = Classes.findWeapon(Registry.get(attacker).classId, Registry.get(attacker).weaponId)
		local melee = weapon ~= nil and weapon.kind == "Melee"
		Registry.addGold(attacker, if melee then Config.Gold.MeleeKill else Config.Gold.Kill)
		if Combat.onKill then Combat.onKill(attacker, victim, melee) end
	end
end

Net.get("Attack").OnServerEvent:Connect(function(attacker, victimChar, hitHead)
	if not Combat.active then return end
	if typeof(victimChar) ~= "Instance" or not victimChar:IsA("Model") then return end
	local s = Registry.get(attacker)
	local weapon = Classes.findWeapon(s.classId, s.weaponId)
	if not weapon then return end

	-- Cooldown no servidor
	local now = os.clock()
	if now - s.lastAttack < weapon.cooldown * 0.9 then return end
	s.lastAttack = now

	-- Alcance no servidor
	local aRoot = attacker.Character and attacker.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local vRoot = victimChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not aRoot or not vRoot then return end
	local dist = (aRoot.Position - vRoot.Position).Magnitude
	if dist > weapon.range * RANGE_SLACK then return end

	-- Linha de visão (não atacar através de parede)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { attacker.Character :: Model, victimChar }
	local hit = workspace:Raycast(aRoot.Position, vRoot.Position - aRoot.Position, params)
	if hit then return end

	applyDamage(attacker, victimChar, weapon.damage, weapon.headshotMult, hitHead == true)
end)

return Combat
