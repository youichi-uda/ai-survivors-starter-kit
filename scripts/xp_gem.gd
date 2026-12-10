class_name XpGem
extends Node2D
## Dropped by enemies. Flies to the player inside the pickup radius and gives `value` XP.

@export var value: int = 1

var _magnet := false
var _player: Player


func _ready() -> void:
	add_to_group("pickups")
	_player = get_tree().get_first_node_in_group("player") as Player


func _process(delta: float) -> void:
	if not GameState.is_playing() or _player == null:
		return
	var to := _player.global_position - global_position
	var d := to.length()
	if d < _player.pickup_radius * GameState.pickup_mult:
		_magnet = true
	if _magnet and d > 0.01:
		global_position += to / d * minf(d, 560.0 * delta)
	if d < _player.body_radius + 6.0:
		GameState.add_xp(value)
		queue_free()


func _draw() -> void:
	var s := 5.0 + minf(value, 5) * 1.0
	var pts := PackedVector2Array([Vector2(0, -s), Vector2(s * 0.7, 0), Vector2(0, s), Vector2(-s * 0.7, 0)])
	draw_colored_polygon(pts, Color(0.4, 0.9, 1.0) if value < 3 else Color(1.0, 0.85, 0.3))
