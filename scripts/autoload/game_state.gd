extends Node
## GameState: the single source of truth for one run.
## MCP: read it with get_autoload("GameState"); change it with execute_game_script,
## e.g. `GameState.add_xp(50)` or `GameState.player_hp = 1`.

signal state_changed(new_state: int)
signal leveled_up(new_level: int)
signal enemy_killed(enemy_id: StringName, at: Vector2, xp_value: int)
signal player_hp_changed(hp: float, max_hp: float)

enum State { PLAYING, LEVEL_UP, GAME_OVER, WON }

@export var state: State = State.PLAYING
@export var elapsed: float = 0.0
@export var level: int = 1
@export var xp: int = 0
@export var xp_to_next: int = 5
@export var kills: int = 0
@export var player_hp: float = 100.0
@export var player_max_hp: float = 100.0
## Seed of this run. The same seed gives the same spawns and level-up cards.
@export var run_seed: int = 0
@export var pending_level_ups: int = 0
## Multipliers raised by STAT upgrades (data/upgrades/stat_*.tres).
@export var damage_mult: float = 1.0
@export var cooldown_mult: float = 1.0
@export var move_speed_mult: float = 1.0
@export var pickup_mult: float = 1.0

var rng := RandomNumberGenerator.new()


func reset_run(seed_value: int = 0) -> void:
	run_seed = seed_value if seed_value != 0 else int(Time.get_unix_time_from_system()) % 1000000
	rng.seed = run_seed
	elapsed = 0.0
	level = 1
	xp = 0
	xp_to_next = xp_needed(1)
	kills = 0
	player_max_hp = 100.0
	player_hp = player_max_hp
	pending_level_ups = 0
	damage_mult = 1.0
	cooldown_mult = 1.0
	move_speed_mult = 1.0
	pickup_mult = 1.0
	set_state(State.PLAYING)


## XP needed to go from `for_level` to the next level.
static func xp_needed(for_level: int) -> int:
	return 5 + (for_level - 1) * 6


func set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(new_state)


func is_playing() -> bool:
	return state == State.PLAYING


func add_xp(amount: int) -> void:
	if state == State.GAME_OVER or state == State.WON:
		return
	xp += amount
	var gained := 0
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = xp_needed(level)
		gained += 1
	if gained == 0:
		return
	pending_level_ups += gained
	if state == State.PLAYING:
		set_state(State.LEVEL_UP)
		leveled_up.emit(level)


## Called by Main after a card is applied. Offers the next card if more level-ups are queued.
func finish_level_up() -> void:
	pending_level_ups = maxi(0, pending_level_ups - 1)
	if pending_level_ups > 0:
		leveled_up.emit(level)
	else:
		set_state(State.PLAYING)


func damage_player(amount: float) -> void:
	if state != State.PLAYING:
		return
	player_hp = maxf(0.0, player_hp - amount)
	player_hp_changed.emit(player_hp, player_max_hp)
	if player_hp <= 0.0:
		set_state(State.GAME_OVER)


func heal_player(amount: float) -> void:
	player_hp = minf(player_max_hp, player_hp + amount)
	player_hp_changed.emit(player_hp, player_max_hp)


func register_kill(enemy_id: StringName, at: Vector2, xp_value: int) -> void:
	kills += 1
	enemy_killed.emit(enemy_id, at, xp_value)
