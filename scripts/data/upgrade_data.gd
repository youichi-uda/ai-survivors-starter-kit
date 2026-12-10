class_name UpgradeData
extends Resource
## One level-up card. Add a .tres in res://data/upgrades/.

enum Kind {
	WEAPON_LEVEL, ## +1 level to `weapon` (only offered while the player has it and it is below max_level).
	NEW_WEAPON,   ## Gives `weapon` (only offered while the player does not have it).
	STAT,         ## Adds `amount` to GameState.<stat>; stat "max_hp" also heals by `amount`.
	HEAL,         ## Heals `amount` HP. Always available, used as the fallback card.
}

@export var id: StringName = &""
@export var title: String = ""
@export_multiline var description: String = ""
@export var kind: Kind = Kind.STAT
@export var weapon: WeaponData
## One of: damage_mult, cooldown_mult, move_speed_mult, pickup_mult, max_hp.
@export var stat: StringName = &""
@export var amount: float = 0.0
## How many times this card can be taken. 0 = unlimited.
@export var max_picks: int = 0
