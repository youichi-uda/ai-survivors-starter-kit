class_name Hud
extends CanvasLayer
## On-screen UI. Every Control has a fixed name (HUD/TopBarBg/TopBar/HpBar, HUD/LevelUpPanel/VBox/Choice1 ...)
## so MCP tools such as find_ui_elements and click_button_by_text can find them.

signal choice_picked(index: int)
signal restart_requested

@onready var hp_bar: ProgressBar = %HpBar
@onready var xp_bar: ProgressBar = %XpBar
@onready var status_label: Label = %StatusLabel
@onready var level_up_panel: PanelContainer = %LevelUpPanel
@onready var end_panel: PanelContainer = %EndPanel
@onready var end_label: Label = %EndLabel
@onready var choice_buttons: Array[Button] = [%Choice1, %Choice2, %Choice3]


func _ready() -> void:
	for i in choice_buttons.size():
		choice_buttons[i].pressed.connect(func() -> void: choice_picked.emit(i))
	%RestartButton.pressed.connect(func() -> void: restart_requested.emit())
	GameState.state_changed.connect(_on_state_changed)
	level_up_panel.hide()
	end_panel.hide()


func _process(_delta: float) -> void:
	hp_bar.max_value = GameState.player_max_hp
	hp_bar.value = GameState.player_hp
	xp_bar.max_value = GameState.xp_to_next
	xp_bar.value = GameState.xp
	var t := int(GameState.elapsed)
	status_label.text = "Lv %d   %02d:%02d   Kills %d   Seed %d" % [GameState.level, floori(t / 60.0), t % 60, GameState.kills, GameState.run_seed]


func show_choices(choices: Array[UpgradeData]) -> void:
	for i in choice_buttons.size():
		var b := choice_buttons[i]
		b.visible = i < choices.size()
		if b.visible:
			b.text = "%d. %s\n%s" % [i + 1, choices[i].title, choices[i].description]
	level_up_panel.show()


func hide_choices() -> void:
	level_up_panel.hide()


func _on_state_changed(new_state: int) -> void:
	match new_state:
		GameState.State.GAME_OVER:
			end_label.text = "Game over\nKills %d - Level %d\nPress R to retry" % [GameState.kills, GameState.level]
			end_panel.show()
		GameState.State.WON:
			end_label.text = "You survived!\nKills %d - Level %d\nPress R to play again" % [GameState.kills, GameState.level]
			end_panel.show()
		_:
			end_panel.hide()
