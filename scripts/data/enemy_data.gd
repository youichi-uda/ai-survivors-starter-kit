class_name EnemyData
extends Resource
## One enemy type. Add a .tres in res://data/enemies/, then reference it from a WaveEntry.

@export var id: StringName = &""
@export var display_name: String = ""
@export var max_hp: float = 12.0
## Movement speed toward the player, px/s.
@export var speed: float = 70.0
## Damage per touch (the player has a short invulnerability after each hit).
@export var contact_damage: float = 6.0
@export var xp_value: int = 1
@export var radius: float = 12.0
@export var color: Color = Color(0.45, 0.85, 0.5)
