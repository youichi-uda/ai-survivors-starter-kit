class_name Projectile
extends Node2D
## A bullet fired by a PROJECTILE weapon. Lives under World/Projectiles.

var velocity := Vector2.ZERO
var damage := 10.0
var radius := 6.0
var pierce := 0
var color := Color.WHITE
var lifetime := 1.2
var _hit_ids: Dictionary = {}


func _ready() -> void:
	add_to_group("projectiles")


func _process(delta: float) -> void:
	if not GameState.is_playing():
		return
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	for n in get_tree().get_nodes_in_group("enemies"):
		var e := n as Enemy
		if e == null or e.hp <= 0.0 or _hit_ids.has(e.get_instance_id()):
			continue
		if e.global_position.distance_to(global_position) < e.data.radius + radius:
			_hit_ids[e.get_instance_id()] = true
			e.hit(damage)
			pierce -= 1
			if pierce < 0:
				queue_free()
				return
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.45, Color(1, 1, 1, 0.9))
