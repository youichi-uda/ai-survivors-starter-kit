extends "res://tests/test_case.gd"
## Checks every data file in res://data. Adding content? Run these first.


func test_catalog_finds_content() -> void:
	check(Catalog.weapons.size() >= 1, "at least one weapon in data/weapons")
	check(Catalog.enemies.size() >= 1, "at least one enemy in data/enemies")
	check(Catalog.waves.size() >= 1, "at least one wave in data/waves")
	check(Catalog.upgrades.size() >= 3, "at least three upgrades in data/upgrades")


func test_ids_are_set_and_unique() -> void:
	var counts := {"weapons": 0, "enemies": 0, "upgrades": 0}
	for r in Catalog.load_dir(Catalog.WEAPON_DIR):
		check(r is WeaponData and r.id != &"", "%s: WeaponData with an id" % r.resource_path)
		counts.weapons += 1
	for r in Catalog.load_dir(Catalog.ENEMY_DIR):
		check(r is EnemyData and r.id != &"", "%s: EnemyData with an id" % r.resource_path)
		counts.enemies += 1
	for r in Catalog.load_dir(Catalog.UPGRADE_DIR):
		check(r is UpgradeData and r.id != &"", "%s: UpgradeData with an id" % r.resource_path)
		counts.upgrades += 1
	check_eq(Catalog.weapons.size(), counts.weapons, "weapon ids are unique")
	check_eq(Catalog.enemies.size(), counts.enemies, "enemy ids are unique")
	check_eq(Catalog.upgrades.size(), counts.upgrades, "upgrade files all loaded")
	var seen := {}
	for u in Catalog.upgrades:
		check(not seen.has(u.id), "upgrade id %s is unique" % u.id)
		seen[u.id] = true


func test_numbers_are_sane() -> void:
	for w: WeaponData in Catalog.weapons.values():
		check(w.damage > 0.0, "%s: damage > 0" % w.id)
		check(w.cooldown >= 0.05, "%s: cooldown >= 0.05" % w.id)
		check(w.reach > 0.0, "%s: reach > 0" % w.id)
		check(w.count >= 1, "%s: count >= 1" % w.id)
		check(w.max_level >= 1, "%s: max_level >= 1" % w.id)
		if w.kind == WeaponData.Kind.PROJECTILE:
			check(w.speed > 0.0, "%s: projectile speed > 0" % w.id)
	for e: EnemyData in Catalog.enemies.values():
		check(e.max_hp > 0.0 and e.speed >= 0.0 and e.radius > 0.0, "%s: hp, speed, radius" % e.id)
		check(e.xp_value >= 0, "%s: xp_value >= 0" % e.id)
	for wv in Catalog.waves:
		check(wv.enemy != null, "%s: has an enemy" % wv.resource_path)
		check(wv.spawn_interval >= 0.05, "%s: spawn_interval >= 0.05" % wv.resource_path)
		check(wv.batch >= 1, "%s: batch >= 1" % wv.resource_path)
		check(wv.end_time == 0.0 or wv.end_time > wv.start_time, "%s: end_time after start_time" % wv.resource_path)
		if wv.enemy != null:
			check(Catalog.enemies.has(wv.enemy.id), "%s: enemy %s is in data/enemies" % [wv.resource_path, wv.enemy.id])


func test_upgrades_are_wired() -> void:
	var has_heal := false
	for u in Catalog.upgrades:
		match u.kind:
			UpgradeData.Kind.WEAPON_LEVEL, UpgradeData.Kind.NEW_WEAPON:
				check(u.weapon != null and Catalog.weapons.has(u.weapon.id), "%s: weapon is in data/weapons" % u.id)
			UpgradeData.Kind.STAT:
				check(u.stat == &"max_hp" or u.stat in GameState, "%s: stat '%s' exists on GameState" % [u.id, u.stat])
				check(u.amount != 0.0, "%s: amount is not 0" % u.id)
			UpgradeData.Kind.HEAL:
				has_heal = has_heal or u.max_picks == 0
	check(has_heal, "an unlimited HEAL upgrade exists (fallback card when everything is maxed)")
	for w: WeaponData in Catalog.weapons.values():
		var obtainable := false
		for u in Catalog.upgrades:
			if u.kind == UpgradeData.Kind.NEW_WEAPON and u.weapon != null and u.weapon.id == w.id:
				obtainable = true
		if w.id != &"pop_shot":
			check(obtainable, "weapon %s has a NEW_WEAPON upgrade (otherwise players never get it)" % w.id)
