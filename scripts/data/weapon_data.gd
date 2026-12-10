class_name WeaponData
extends Resource
## One weapon. To add a weapon, add a .tres file in res://data/weapons/ (Catalog finds it).
## Then add an UpgradeData with kind NEW_WEAPON so players can get it on level-up.

enum Kind {
	PROJECTILE, ## Fires `count` bullets at the nearest enemies within `reach`.
	ORBIT,      ## `count` orbs circle the player at distance `reach`, hitting every `cooldown` s.
	AURA,       ## Damages every enemy within `reach` every `cooldown` s.
}

@export var id: StringName = &""
@export var display_name: String = ""
@export var kind: Kind = Kind.PROJECTILE
@export var damage: float = 10.0
## Seconds between shots (PROJECTILE) or damage ticks (ORBIT, AURA).
@export var cooldown: float = 0.8
## Bullet speed in px/s (PROJECTILE) or orbit speed in degrees/s (ORBIT).
@export var speed: float = 480.0
## Targeting range (PROJECTILE), orbit radius (ORBIT) or aura radius (AURA), in px.
@export var reach: float = 420.0
@export var count: int = 1
## Bullet or orb radius in px.
@export var size: float = 6.0
## Extra enemies a bullet passes through.
@export var pierce: int = 0
@export var color: Color = Color(1.0, 0.45, 0.7)
@export var max_level: int = 5
