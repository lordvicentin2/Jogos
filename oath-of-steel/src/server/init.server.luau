--!strict
-- Bootstrap do servidor: a ordem importa só para criar os Remotes cedo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Net) -- garante a pasta Remotes
require(script.PlayerRegistry)
require(script.EconomyService)
require(script.CombatService)
require(script.CrystalService)
require(script.MatchService)
print("[OathOfSteel] servidor pronto")
