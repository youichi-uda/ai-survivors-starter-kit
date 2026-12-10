class_name Main
extends Node2D
## Root of one run (scenes/main.tscn).
## Public methods are the hooks that tests and MCP's execute_game_script use:
##   spawn_enemy(id, at)  choose_upgrade(index)  apply_upgrade(upgrade)  available_upgrades()  restart()

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const GEM_SCENE := preload("res://scenes/xp_gem.tscn")

## Survive this many seconds to win.
@export var run_length: float = 300.0
@export var starting_weapon: WeaponData
## 0 = a new seed every run. Also settable with `-- --seed=123` on the command line.
@export var fixed_seed: int = 0
## Take the first card automatically on level-up (tests, balance runs, attract mode).
@export var auto_pick_upgrades: bool = false
@export var arena_half: Vector2 = Vector2(1200, 1200)

## Cards currently on screen (empty unless GameState.state == LEVEL_UP).
var current_choices: Array[UpgradeData] = []
## upgrade id -> times taken this run.
var upgrade_picks: Dictionary = {}
var _serial := 0

@onready var player: Player = %Player
@onready var enemies_root: Node2D = %Enemies
@onready var projectiles_root: Node2D = %Projectiles
@onready var pickups_root: Node2D = %Pickups
@onready var hud: Hud = %HUD


func _ready() -> void:
	GameState.reset_run(_seed_from_args())
	GameState.enemy_killed.connect(_on_enemy_killed)
	GameState.leveled_up.connect(_on_leveled_up)
	player.arena_half = arena_half
	var cam := player.get_node("Camera2D") as Camera2D
	cam.limit_left = int(-arena_half.x)
	cam.limit_top = int(-arena_half.y)
	cam.limit_right = int(arena_half.x)
	cam.limit_bottom = int(arena_half.y)
	if starting_weapon != null:
		player.add_weapon(starting_weapon)
	hud.choice_picked.connect(choose_upgrade)
	hud.restart_requested.connect(restart)
	queue_redraw()


func _process(delta: float) -> void:
	if auto_pick_upgrades and GameState.state == GameState.State.LEVEL_UP and not current_choices.is_empty():
		choose_upgrade(0)
	if GameState.is_playing():
		GameState.elapsed += delta
		if GameState.elapsed >= run_length:
			GameState.set_state(GameState.State.WON)


func _unhandled_input(event: InputEvent) -> void:
	match GameState.state:
		GameState.State.LEVEL_UP:
			for i in 3:
				if event.is_action_pressed("choose_%d" % (i + 1)):
					choose_upgrade(i)
					get_viewport().set_input_as_handled()
		GameState.State.GAME_OVER, GameState.State.WON:
			if event.is_action_pressed("restart"):
				restart()


func spawn_enemy(enemy_id: StringName, at: Vector2) -> Enemy:
	var data: EnemyData = Catalog.enemies.get(enemy_id)
	if data == null:
		push_error("Unknown enemy id: %s (see res://data/enemies/)" % enemy_id)
		return null
	var e: Enemy = ENEMY_SCENE.instantiate()
	e.data = data
	_serial += 1
	e.name = "%s_%d" % [enemy_id, _serial]
	enemies_root.add_child(e)
	e.global_position = at
	return e


## Cards that can be offered right now, in Catalog order.
func available_upgrades() -> Array[UpgradeData]:
	var out: Array[UpgradeData] = []
	for u in Catalog.upgrades:
		if _is_available(u):
			out.append(u)
	return out


func offer_choices() -> Array[UpgradeData]:
	var pool := available_upgrades()
	var non_heal: Array[UpgradeData] = pool.filter(func(u: UpgradeData) -> bool: return u.kind != UpgradeData.Kind.HEAL)
	if non_heal.size() >= 3:
		pool = non_heal
	for i in range(pool.size() - 1, 0, -1):
		var j := GameState.rng.randi_range(0, i)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	current_choices = pool.slice(0, 3)
	hud.show_choices(current_choices)
	return current_choices


func choose_upgrade(index: int) -> void:
	if GameState.state != GameState.State.LEVEL_UP or index < 0 or index >= current_choices.size():
		return
	apply_upgrade(current_choices[index])
	current_choices.clear()
	hud.hide_choices()
	GameState.finish_level_up()


func apply_upgrade(u: UpgradeData) -> void:
	upgrade_picks[u.id] = int(upgrade_picks.get(u.id, 0)) + 1
	match u.kind:
		UpgradeData.Kind.WEAPON_LEVEL:
			var w := player.get_weapon(u.weapon.id)
			if w != null:
				w.level = mini(w.level + 1, u.weapon.max_level)
		UpgradeData.Kind.NEW_WEAPON:
			player.add_weapon(u.weapon)
		UpgradeData.Kind.STAT:
			if u.stat == &"max_hp":
				GameState.player_max_hp += u.amount
				GameState.heal_player(u.amount)
			elif u.stat in GameState:
				GameState.set(u.stat, float(GameState.get(u.stat)) + u.amount)
			else:
				push_error("Unknown stat '%s' in upgrade %s" % [u.stat, u.id])
		UpgradeData.Kind.HEAL:
			GameState.heal_player(u.amount)


func restart() -> void:
	get_tree().reload_current_scene()


func _is_available(u: UpgradeData) -> bool:
	if u.max_picks > 0 and int(upgrade_picks.get(u.id, 0)) >= u.max_picks:
		return false
	match u.kind:
		UpgradeData.Kind.WEAPON_LEVEL:
			var w := player.get_weapon(u.weapon.id) if u.weapon != null else null
			return w != null and w.level < u.weapon.max_level
		UpgradeData.Kind.NEW_WEAPON:
			return u.weapon != null and player.get_weapon(u.weapon.id) == null
	return true


func _on_enemy_killed(_enemy_id: StringName, at: Vector2, xp_value: int) -> void:
	var gem: XpGem = GEM_SCENE.instantiate()
	gem.value = xp_value
	pickups_root.add_child(gem)
	gem.global_position = at


func _on_leveled_up(_new_level: int) -> void:
	offer_choices()
	if auto_pick_upgrades:
		choose_upgrade.call_deferred(0)


func _seed_from_args() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			return int(arg.get_slice("=", 1))
	return fixed_seed


func _draw() -> void:
	draw_rect(Rect2(-arena_half, arena_half * 2.0), Color(0.12, 0.13, 0.2))
	var step := 64.0
	var c := Color(1, 1, 1, 0.05)
	var x := -arena_half.x
	while x <= arena_half.x:
		draw_line(Vector2(x, -arena_half.y), Vector2(x, arena_half.y), c)
		x += step
	var y := -arena_half.y
	while y <= arena_half.y:
		draw_line(Vector2(-arena_half.x, y), Vector2(arena_half.x, y), c)
		y += step
	draw_rect(Rect2(-arena_half, arena_half * 2.0), Color(1, 0.6, 0.8, 0.6), false, 4.0)
