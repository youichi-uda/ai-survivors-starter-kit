class_name Enemy
extends Node2D
## One enemy. Stats come from `data` (res://data/enemies/*.tres). Lives under World/Enemies,
## named "<id>_<serial>", in group "enemies".

@export var data: EnemyData
@export var hp: float = 1.0

var _flash := 0.0
var _wobble := 0.0
var _player: Player


func _ready() -> void:
	add_to_group("enemies")
	if data != null:
		hp = data.max_hp
	_player = get_tree().get_first_node_in_group("player") as Player
	_wobble = randf() * TAU


func _process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta)
	if GameState.is_playing() and _player != null and data != null:
		_wobble += delta * 8.0
		var to := _player.global_position - global_position
		var d := to.length()
		if d > 0.5:
			global_position += to / d * data.speed * delta
		if d < data.radius + _player.body_radius:
			_player.take_damage(data.contact_damage)
	queue_redraw()


func hit(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	_flash = 0.08
	if hp <= 0.0:
		GameState.register_kill(data.id, global_position, data.xp_value)
		queue_free()


func _draw() -> void:
	if data == null:
		return
	var r := data.radius
	var squash := Vector2(1.0 + 0.08 * sin(_wobble), 1.0 - 0.08 * sin(_wobble))
	var body := data.color.lerp(Color.WHITE, 0.8) if _flash > 0.0 else data.color
	draw_set_transform(Vector2.ZERO, 0.0, squash)
	draw_circle(Vector2(0, 3), r, Color(0, 0, 0, 0.25))
	draw_circle(Vector2.ZERO, r, body)
	draw_circle(Vector2(-r * 0.35, -r * 0.2), r * 0.18, Color(0.1, 0.1, 0.15))
	draw_circle(Vector2(r * 0.35, -r * 0.2), r * 0.18, Color(0.1, 0.1, 0.15))
	draw_set_transform(Vector2.ZERO)
