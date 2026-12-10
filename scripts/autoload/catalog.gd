extends Node
## Catalog: every game-data resource, discovered by folder.
## Add content by adding a .tres file. There is no list to edit.
## MCP: get_autoload("Catalog") shows the ids that were found.

const WEAPON_DIR := "res://data/weapons"
const ENEMY_DIR := "res://data/enemies"
const UPGRADE_DIR := "res://data/upgrades"
const WAVE_DIR := "res://data/waves"

var weapons: Dictionary = {}   # StringName -> WeaponData
var enemies: Dictionary = {}   # StringName -> EnemyData
var upgrades: Array[UpgradeData] = []  # sorted by id
var waves: Array[WaveEntry] = []       # sorted by start_time

@export var weapon_ids: PackedStringArray = []
@export var enemy_ids: PackedStringArray = []
@export var upgrade_ids: PackedStringArray = []
@export var wave_files: PackedStringArray = []


func _ready() -> void:
	reload()


func reload() -> void:
	weapons.clear()
	enemies.clear()
	upgrades.clear()
	waves.clear()
	for r in load_dir(WEAPON_DIR):
		if r is WeaponData:
			weapons[r.id] = r
	for r in load_dir(ENEMY_DIR):
		if r is EnemyData:
			enemies[r.id] = r
	for r in load_dir(UPGRADE_DIR):
		if r is UpgradeData:
			upgrades.append(r as UpgradeData)
	wave_files = []
	for r in load_dir(WAVE_DIR):
		if r is WaveEntry:
			waves.append(r as WaveEntry)
			wave_files.append(r.resource_path.get_file())
	upgrades.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool: return String(a.id) < String(b.id))
	waves.sort_custom(func(a: WaveEntry, b: WaveEntry) -> bool:
		if a.start_time == b.start_time:
			return a.resource_path < b.resource_path
		return a.start_time < b.start_time)
	weapon_ids = PackedStringArray(weapons.keys())
	enemy_ids = PackedStringArray(enemies.keys())
	upgrade_ids = PackedStringArray(upgrades.map(func(u: UpgradeData) -> String: return String(u.id)))


## Loads every .tres/.res in `path`, sorted by file name. Handles exported builds (.remap).
func load_dir(path: String) -> Array[Resource]:
	var out: Array[Resource] = []
	var names: Array[String] = []
	for f in DirAccess.get_files_at(path):
		var n := f.trim_suffix(".remap")
		if (n.ends_with(".tres") or n.ends_with(".res")) and not names.has(n):
			names.append(n)
	names.sort()
	for n in names:
		var r := load(path.path_join(n))
		if r != null:
			out.append(r)
	return out
