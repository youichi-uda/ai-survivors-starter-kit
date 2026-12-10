class_name Spawner
extends Node
## Spawns enemies from Catalog.waves (res://data/waves/*.tres) using GameState.rng,
## so the same run_seed gives the same spawns.

@export var max_enemies: int = 220
## Distance from the player where enemies appear (just outside the 1280x720 view).
@export var spawn_distance: float = 760.0
@export var enabled: bool = true

var _timers: Dictionary = {}  # wave index -> accumulated seconds

@onready var main: Main = get_parent() as Main


func _process(delta: float) -> void:
	if not enabled or not GameState.is_playing() or main == null:
		return
	var t := GameState.elapsed
	for i in Catalog.waves.size():
		var w: WaveEntry = Catalog.waves[i]
		if w.enemy == null or w.spawn_interval < 0.05:
			continue
		if t < w.start_time or (w.end_time > 0.0 and t >= w.end_time):
			continue
		_timers[i] = float(_timers.get(i, w.spawn_interval)) + delta
		while _timers[i] >= w.spawn_interval:
			_timers[i] -= w.spawn_interval
			for b in w.batch:
				if main.enemies_root.get_child_count() >= max_enemies:
					return
				main.spawn_enemy(w.enemy.id, spawn_point())


func spawn_point() -> Vector2:
	var angle := GameState.rng.randf() * TAU
	var p := main.player.global_position + Vector2.from_angle(angle) * spawn_distance
	return p.clamp(-main.arena_half, main.arena_half)
