--!strict
-- As 6 classes do GDD. Dano/cooldown: AJUSTAR em playtest.
local Types = require(script.Parent.Types)
type Class = Types.Class

local function w(id: string, name: string, kind: Types.WeaponKind, dmg: number, hs: number, range: number, cd: number, price: number): Types.Weapon
	return { id = id, name = name, kind = kind, damage = dmg, headshotMult = hs, range = range, cooldown = cd, price = price }
end

local Classes: { [string]: Class } = {
	Knight = {
		id = "Knight", name = "Knight", speedMult = 0.9, naturalArmor = 25, maxHealth = 100,
		weapons = {
			w("longsword", "Longsword", "Melee", 35, 2, 9, 0.6, 0),
			w("battleaxe", "Battle Axe", "Melee", 45, 2, 8, 0.8, 1700),
			w("warspear", "War Spear", "Melee", 38, 2, 13, 0.7, 2300),
			w("siegehammer", "Siege Hammer", "Melee", 55, 2, 8, 1.1, 3100),
		},
	},
	Archer = {
		id = "Archer", name = "Archer", speedMult = 1.0, naturalArmor = 0, maxHealth = 100,
		weapons = {
			w("shortbow", "Short Bow", "Ranged", 30, 3, 120, 0.9, 0),
			w("recurve", "Recurve Bow", "Ranged", 40, 3, 150, 1.1, 2000),
			w("warbow", "War Longbow", "Ranged", 70, 4, 200, 1.6, 4500),
			w("huntdagger", "Hunting Dagger", "Melee", 25, 2, 7, 0.45, 0),
		},
	},
	Crossbowman = {
		id = "Crossbowman", name = "Crossbowman", speedMult = 1.0, naturalArmor = 10, maxHealth = 100,
		weapons = {
			w("handxbow", "Hand Crossbow", "Ranged", 28, 2.5, 90, 0.8, 0),
			w("repeater", "Repeating Crossbow", "Ranged", 22, 2.5, 90, 0.35, 2700),
			w("arbalest", "Heavy Arbalest", "Ranged", 55, 3, 140, 1.5, 3400),
			w("runicblunder", "Runic Blunderbuss", "Ranged", 60, 1.5, 15, 1.3, 1800),
		},
	},
	ArcaneMage = {
		id = "ArcaneMage", name = "Arcane Mage", speedMult = 0.95, naturalArmor = 20, maxHealth = 90,
		weapons = {
			w("sparkwand", "Spark Wand", "Ranged", 20, 2, 80, 0.5, 0),
			w("flamestaff", "Flame Staff", "Ranged", 35, 2, 90, 1.0, 2400),
			w("froststaff", "Frost Staff", "Ranged", 30, 2, 90, 1.0, 2600),
			w("stormorb", "Storm Orb", "Ranged", 12, 1.5, 60, 0.15, 3800),
		},
	},
	Rogue = {
		id = "Rogue", name = "Rogue", speedMult = 1.1, naturalArmor = 0, maxHealth = 100,
		weapons = {
			w("twindaggers", "Twin Daggers", "Melee", 28, 2, 7, 0.4, 0),
			w("throwknives", "Throwing Knives", "Ranged", 25, 2.5, 40, 0.5, 1500),
			w("wristxbow", "Wrist Crossbow", "Ranged", 30, 2.5, 60, 0.9, 2100),
			w("scythe", "Short Scythe", "Melee", 35, 2, 10, 0.7, 2500),
		},
	},
	WarCleric = {
		id = "WarCleric", name = "War Cleric", speedMult = 0.95, naturalArmor = 15, maxHealth = 100,
		weapons = {
			w("blessmace", "Blessed Mace", "Melee", 32, 2, 8, 0.6, 0),
			w("flail", "Flail", "Melee", 40, 2, 9, 0.8, 1900),
			w("sacredhammer", "Sacred Hammer", "Melee", 50, 2, 8, 1.0, 3000),
			w("lighttome", "Tome of Light", "Ranged", 26, 2, 70, 0.7, 2800),
		},
	},
}

local function findWeapon(classId: string, weaponId: string): Types.Weapon?
	local class = Classes[classId]
	if not class then return nil end
	for _, wp in class.weapons do
		if wp.id == weaponId then return wp end
	end
	return nil
end

return { Classes = Classes, findWeapon = findWeapon }
