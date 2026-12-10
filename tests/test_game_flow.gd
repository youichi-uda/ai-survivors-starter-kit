extends "res://tests/test_case.gd"
## Plays the real main scene with a fixed seed.

const MAIN_SCENE := preload("res://scenes/main.tscn")


func _start(seed_value: int = 1234) -> Main:
	var m: Main = MAIN_SCENE.instantiate()
	m.fixed_seed = seed_value
	tree.root.add_child(m)
	await frames(2)
	return m


func _stop(m: Main) -> void:
	m.queue_free()
	await frames(1)


func test_run_starts_playing_with_starting_weapon() -> void:
	var m := await _start()
	check_eq(GameState.state, GameState.State.PLAYING, "state after start")
	check_eq(GameState.run_seed, 1234, "fixed_seed is used")
	check(m.player.get_weapon(&"pop_shot") != null, "Player/Weapons/pop_shot exists")
	check(m.get_node_or_null("HUD/LevelUpPanel/VBox/Choice1") != null, "HUD node paths are stable")
	await _stop(m)


func test_kill_counts_and_drops_gem() -> void:
	var m := await _start()
	m.get_node("Spawner").enabled = false
	var e := m.spawn_enemy(&"jelly", m.player.global_position + Vector2(300, 0))
	check(e != null and e.is_in_group("enemies"), "spawn_enemy returns an Enemy in group 'enemies'")
	e.hit(9999.0)
	await frames(1)
	check_eq(GameState.kills, 1, "kills after one kill")
	check_eq(m.pickups_root.get_child_count(), 1, "one gem dropped")
	await _stop(m)


func test_projectile_weapon_kills_nearby_enemy() -> void:
	var m := await _start()
	m.get_node("Spawner").enabled = false
	m.player.god_mode = true
	m.spawn_enemy(&"jelly", m.player.global_position + Vector2(200, 0))
	Engine.time_scale = 4.0
	for i in 600:
		if GameState.kills > 0:
			break
		await tree.process_frame
	Engine.time_scale = 1.0
	check(GameState.kills >= 1, "Pop Shot kills a jelly 200 px away")
	await _stop(m)


func test_level_up_offers_three_cards_and_applies_one() -> void:
	var m := await _start()
	m.get_node("Spawner").enabled = false
	GameState.add_xp(GameState.xp_to_next)
	check_eq(GameState.state, GameState.State.LEVEL_UP, "state after enough XP")
	check_eq(m.current_choices.size(), 3, "three cards offered")
	var ids := {}
	for u in m.current_choices:
		ids[u.id] = true
	check_eq(ids.size(), 3, "cards are distinct")
	check(m.hud.level_up_panel.visible, "level-up panel is visible")
	var picked: UpgradeData = m.current_choices[0]
	m.choose_upgrade(0)
	check_eq(GameState.state, GameState.State.PLAYING, "back to PLAYING after choosing")
	check_eq(int(m.upgrade_picks.get(picked.id, 0)), 1, "picked card recorded")
	check(not m.hud.level_up_panel.visible, "panel hidden after choosing")
	await _stop(m)


func test_multiple_level_ups_queue() -> void:
	var m := await _start()
	m.get_node("Spawner").enabled = false
	GameState.add_xp(500)
	var queued := GameState.pending_level_ups
	check(queued >= 2, "500 XP gives several level-ups")
	for i in queued:
		m.choose_upgrade(0)
	check_eq(GameState.state, GameState.State.PLAYING, "all queued level-ups resolved")
	await _stop(m)


func test_same_seed_same_cards() -> void:
	var first: Array[String] = []
	var second: Array[String] = []
	for run in 2:
		var m := await _start(777)
		m.get_node("Spawner").enabled = false
		GameState.add_xp(GameState.xp_to_next)
		var out: Array[String] = first if run == 0 else second
		for u in m.current_choices:
			out.append(String(u.id))
		await _stop(m)
	check_eq(second, first, "seed 777 gives the same first cards")


func test_new_weapon_card_adds_weapon_node() -> void:
	var m := await _start()
	m.get_node("Spawner").enabled = false
	m.apply_upgrade(load("res://data/upgrades/new_orbit_candy.tres"))
	check(m.player.get_weapon(&"orbit_candy") != null, "Player/Weapons/orbit_candy exists")
	var offered := m.available_upgrades().map(func(u: UpgradeData) -> String: return String(u.id))
	check(not offered.has("new_orbit_candy"), "owned weapon is no longer offered as NEW")
	check(offered.has("level_orbit_candy"), "owned weapon can now be levelled")
	await _stop(m)


func test_player_dies_and_game_stops() -> void:
	var m := await _start()
	GameState.damage_player(GameState.player_max_hp + 1.0)
	check_eq(GameState.state, GameState.State.GAME_OVER, "state after lethal damage")
	check(m.hud.end_panel.visible, "end panel visible")
	await _stop(m)


func test_one_minute_simulation() -> void:
	var m := await _start(42)
	m.player.god_mode = true
	m.player.autopilot = true
	m.auto_pick_upgrades = true
	Engine.time_scale = 10.0
	var guard := 0
	while GameState.elapsed < 60.0 and guard < 20000:
		guard += 1
		await tree.process_frame
	Engine.time_scale = 1.0
	check(GameState.elapsed >= 60.0, "simulation reached 60 s")
	check(GameState.kills > 10, "weapons kill enemies over a minute (kills=%d)" % GameState.kills)
	check(GameState.level >= 2, "player levels up within a minute (level=%d)" % GameState.level)
	check(m.enemies_root.get_child_count() <= m.get_node("Spawner").max_enemies, "enemy cap respected")
	await _stop(m)
