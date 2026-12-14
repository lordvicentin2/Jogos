--!strict
-- Números do GDD. Fonte: doc "GDD — Arena tática medieval de fantasia".

local Config = {
	Round = {
		BuyTime = 20,
		CombatTime = 105, -- 1:45
		FuseTime = 40,
		EndTime = 5,
		RoundsToWin = 7,
		SwapAfterRound = 6,
		OvertimeGold = 5000,
		MaxMatchSeconds = 22 * 60,
	},
	Gold = {
		Start = 800,
		Win = 3000,
		LossBase = 1900,
		LossStreakBonus = 500,
		LossMax = 2900,
		Kill = 200,
		MeleeKill = 400,
		PlantTeam = 300,
		Defuse = 300,
		FlagCapture = 500,
		Cap = 9000,
	},
	Combat = {
		MaxHealth = 100,
		HelmetHeadshotFactor = 0.5, -- elmo reduz multiplicador pela metade
		BaseWalkSpeed = 16,
	},
	Armor = {
		Leather = { absorb = 25, price = 400 },
		Mail = { absorb = 50, price = 1000, helmet = true },
	},
	Crystal = {
		PlantTime = 4,
		DefuseTime = 7,
		DefuseTimeScroll = 4,
		ScrollPrice = 400,
		ExplosionRadius = 12,
		DefuseGraceSeconds = 1, -- progresso mantido se interrupção < 1 s
		DropVisibleBothTeams = 3,
	},
	Teams = { Attackers = "Attackers", Defenders = "Defenders" },
}

return Config
