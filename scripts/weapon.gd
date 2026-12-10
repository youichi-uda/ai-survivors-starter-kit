class_name Weapon
extends Node2D
## A weapon the player owns. Behaviour comes from `data.kind`; numbers come from `data`
## scaled by `level` and the GameState multipliers.

@export var data: WeaponData
@export var level: int = 1

var _cooldown := 0.0
var _angle := 0.0


func current_damage() -> float:
	return data.damage * (1.0 + 0.3 * (level - 1)) * GameState.damage_mult


func current_count() -> int:
	return data.count + floori((level - 1) / 2.0)


func current_cooldown() -> float:
	return maxf(0.05, data.cooldown * GameState.cooldown_mult * pow(0.92, level - 1))


func _process(delta: float) -> void:
	if data == null or not GameState.is_playing():
		return
	_cooldown -= delta
	match data.kind:
		WeaponData.Kind.PROJECTILE:
			if _cooldown <= 0.0 and _fire():
				_cooldown = current_cooldown()
		WeaponData.Kind.ORBIT:
			_angle = fmod(_angle + deg_to_rad(data.speed) * delta, TAU)
			if _cooldown <= 0.0:
				_cooldown = current_cooldown()
				_orbit_hit()
		WeaponData.Kind.AURA:
			if _cooldown <= 0.0:
				_cooldown = current_cooldown()
				for e in enemies_within(global_position, data.reach):
					e.hit(current_damage())
	queue_redraw()


## Enemies within `radius` of `point`, nearest first.
func enemies_within(point: Vector2, radius: float) -> Array[Enemy]:
	var out: Array[Enemy] = []
	for n in get_tree().get_nodes_in_group("enemies"):
		var e := n as Enemy
		if e != null and e.hp > 0.0 and e.global_position.distance_to(point) <= radius + e.data.radius:
			out.append(e)
	out.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return a.global_position.distance_squared_to(point) < b.global_position.distance_squared_to(point))
	return out


## Orb centres in global coordinates (ORBIT only).
func orb_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var n := current_count()
	for i in n:
		out.append(global_position + Vector2.from_angle(_angle + TAU * i / n) * data.reach)
	return out


func _fire() -> bool:
	var targets := enemies_within(global_position, data.reach)
	if targets.is_empty():
		return false
	var root := get_tree().get_first_node_in_group("projectiles_root")
	if root == null:
		return false
	for i in current_count():
		var target := targets[i % targets.size()]
		var p := Projectile.new()
		p.velocity = global_position.direction_to(target.global_position) * data.speed
		p.damage = current_damage()
		p.radius = data.size
		p.pierce = data.pierce
		p.color = data.color
		p.lifetime = data.reach / maxf(data.speed, 1.0) * 1.5
		root.add_child(p)
		p.global_position = global_position
	return true


func _orbit_hit() -> void:
	for pos in orb_positions():
		for e in enemies_within(pos, data.size):
			e.hit(current_damage())


func _draw() -> void:
	if data == null:
		return
	match data.kind:
		WeaponData.Kind.ORBIT:
			for pos in orb_positions():
				draw_circle(to_local(pos), data.size, data.color)
				draw_circle(to_local(pos), data.size * 0.45, Color(1, 1, 1, 0.8))
		WeaponData.Kind.AURA:
			var c := data.color
			draw_circle(Vector2.ZERO, data.reach, Color(c.r, c.g, c.b, 0.12))
			draw_arc(Vector2.ZERO, data.reach, 0.0, TAU, 48, Color(c.r, c.g, c.b, 0.5), 2.0)
