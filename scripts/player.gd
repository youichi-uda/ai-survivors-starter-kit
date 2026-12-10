class_name Player
extends Node2D
## The player. Moves with the move_* input actions; weapons are child nodes of $Weapons,
## each named after its WeaponData id (e.g. Player/Weapons/pop_shot).

@export var move_speed: float = 230.0
## Gems inside this radius fly to the player (times GameState.pickup_mult).
@export var pickup_radius: float = 70.0
@export var body_radius: float = 14.0
## Seconds of invulnerability after a hit.
@export var hurt_cooldown: float = 0.5
## Ignore all damage. For tests, balance runs and recording.
@export var god_mode: bool = false
## Steer automatically away from enemies (used by tools/balance_report.gd and attract mode).
@export var autopilot: bool = false

var arena_half := Vector2(1200, 1200)
var facing := Vector2.RIGHT
var _hurt_timer := 0.0

@onready var weapons_root: Node2D = $Weapons


func _ready() -> void:
	add_to_group("player")


func _process(delta: float) -> void:
	_hurt_timer = maxf(0.0, _hurt_timer - delta)
	if GameState.is_playing():
		var dir := _autopilot_dir() if autopilot else Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if dir != Vector2.ZERO:
			facing = dir.normalized()
		position += dir * move_speed * GameState.move_speed_mult * delta
		position = position.clamp(-arena_half + Vector2.ONE * body_radius, arena_half - Vector2.ONE * body_radius)
	queue_redraw()


func take_damage(amount: float) -> void:
	if god_mode or _hurt_timer > 0.0:
		return
	_hurt_timer = hurt_cooldown
	GameState.damage_player(amount)


func add_weapon(data: WeaponData) -> Weapon:
	var existing := get_weapon(data.id)
	if existing != null:
		return existing
	var w := Weapon.new()
	w.name = String(data.id)
	w.data = data
	weapons_root.add_child(w)
	return w


func get_weapon(id: StringName) -> Weapon:
	return weapons_root.get_node_or_null(NodePath(String(id))) as Weapon


func weapon_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for w in weapons_root.get_children():
		ids.append(String(w.name))
	return ids


func _autopilot_dir() -> Vector2:
	var push := Vector2.ZERO
	for e in get_tree().get_nodes_in_group("enemies"):
		var away: Vector2 = global_position - (e as Node2D).global_position
		var d := away.length()
		if d < 260.0 and d > 0.01:
			push += away / (d * d)
	if push.length() > 0.004:
		return push.normalized()
	# Nothing close: collect the nearest gem, else drift back toward the centre.
	var best: Node2D = null
	for g in get_tree().get_nodes_in_group("pickups"):
		var gem := g as Node2D
		if best == null or gem.global_position.distance_squared_to(global_position) < best.global_position.distance_squared_to(global_position):
			best = gem
	if best != null:
		return global_position.direction_to(best.global_position)
	return (-global_position).normalized() if global_position.length() > 100.0 else Vector2.ZERO


func _draw() -> void:
	var blink := _hurt_timer > 0.0 and int(_hurt_timer * 20.0) % 2 == 0
	var body := Color(1, 1, 1) if blink else Color(0.55, 0.75, 1.0)
	draw_circle(Vector2(0, 4), body_radius, Color(0, 0, 0, 0.25))
	draw_circle(Vector2.ZERO, body_radius, body)
	var eye := facing * 5.0
	draw_circle(eye + facing.orthogonal() * 4.0, 2.5, Color(0.1, 0.1, 0.2))
	draw_circle(eye - facing.orthogonal() * 4.0, 2.5, Color(0.1, 0.1, 0.2))
