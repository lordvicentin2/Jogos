--!strict

export type WeaponKind = "Melee" | "Ranged"

export type Weapon = {
	id: string,
	name: string,
	kind: WeaponKind,
	damage: number,
	headshotMult: number,
	range: number, -- metros (melee: alcance; ranged: alcance máximo do projétil)
	cooldown: number, -- segundos entre ataques
	price: number, -- 0 = inicial
}

export type Class = {
	id: string,
	name: string,
	speedMult: number,
	naturalArmor: number,
	maxHealth: number,
	weapons: { Weapon },
}

export type MatchPhase = "Lobby" | "Buy" | "Combat" | "Planted" | "RoundEnd" | "MatchEnd"

export type PlayerState = {
	classId: string,
	gold: number,
	armor: number,
	helmet: boolean,
	weaponId: string,
	lastAttack: number,
	lossStreakBonus: number,
}

return nil
