extends Node2D

const SPIKE_SCENE := preload("res://Spike.tscn")
const BLOCK_SCENE := preload("res://Block.tscn")
const MUSIC_STREAM := preload("res://never_gonna_give_you_up.mp3")

const PLAYER_START_X := 100.0
const FINISH_PADDING := 360.0
const TRACK_END_PADDING := 800.0
const GROUND_SPIKE_Y := 468.0
const GROUND_BLOCK_Y := 468.0
const SPIKE_STEP := 72.0
const MIN_LEVEL_DURATION_SECONDS := 25.0
const FALLBACK_MUSIC_DURATION_SECONDS := 75.0

const EARLY_PATTERNS := [
	[{"step": 0.0, "type": "spike"}],
	[{"step": 0.0, "type": "spike"}, {"step": 2.0, "type": "spike"}],
	[{"step": 0.0, "type": "block"}],
	[{"step": 0.0, "type": "block"}, {"step": 0.8, "type": "block"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.6, "type": "block"}],
	[{"step": 0.0, "type": "block"}, {"step": 2.0, "type": "spike"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.2, "type": "spike"}, {"step": 3.0, "type": "block"}],
	[{"step": 0.0, "type": "block"}, {"step": 0.8, "type": "block"}, {"step": 2.1, "type": "spike"}],
]

const MID_PATTERNS := [
	[{"step": 0.0, "type": "spike"}, {"step": 1.5, "type": "block"}, {"step": 3.0, "type": "spike"}],
	[{"step": 0.0, "type": "block"}, {"step": 0.8, "type": "block"}, {"step": 2.4, "type": "spike"}, {"step": 3.6, "type": "spike"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.3, "type": "spike"}, {"step": 2.7, "type": "block"}, {"step": 3.5, "type": "block"}],
	[{"step": 0.0, "type": "block"}, {"step": 1.8, "type": "spike"}, {"step": 3.2, "type": "block"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.6, "type": "block"}, {"step": 2.4, "type": "block"}, {"step": 4.2, "type": "spike"}],
	[{"step": 0.0, "type": "block"}, {"step": 1.0, "type": "spike"}, {"step": 2.0, "type": "spike"}, {"step": 3.6, "type": "block"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.2, "type": "block"}, {"step": 2.0, "type": "block"}, {"step": 3.8, "type": "spike"}],
	[{"step": 0.0, "type": "block"}, {"step": 0.8, "type": "block"}, {"step": 1.6, "type": "block"}],
]

const LATE_PATTERNS := [
	[{"step": 0.0, "type": "spike"}, {"step": 1.4, "type": "block"}, {"step": 2.2, "type": "block"}, {"step": 4.0, "type": "spike"}, {"step": 5.2, "type": "spike"}],
	[{"step": 0.0, "type": "block"}, {"step": 0.8, "type": "block"}, {"step": 2.5, "type": "spike"}, {"step": 3.7, "type": "block"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.1, "type": "spike"}, {"step": 2.6, "type": "block"}, {"step": 3.4, "type": "block"}, {"step": 5.4, "type": "spike"}],
	[{"step": 0.0, "type": "block"}, {"step": 1.6, "type": "spike"}, {"step": 2.8, "type": "block"}, {"step": 3.6, "type": "block"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.5, "type": "block"}, {"step": 2.3, "type": "block"}, {"step": 4.0, "type": "spike"}, {"step": 5.2, "type": "block"}],
	[{"step": 0.0, "type": "block"}, {"step": 0.8, "type": "block"}, {"step": 1.6, "type": "block"}, {"step": 3.5, "type": "spike"}, {"step": 4.7, "type": "spike"}],
	[{"step": 0.0, "type": "spike"}, {"step": 1.2, "type": "block"}, {"step": 2.0, "type": "block"}, {"step": 2.8, "type": "block"}, {"step": 4.8, "type": "spike"}],
	[{"step": 0.0, "type": "block"}, {"step": 1.8, "type": "spike"}, {"step": 2.9, "type": "spike"}, {"step": 4.5, "type": "block"}],
]

@onready var player = $Player
@onready var finish_line = $FinishLine
@onready var obstacles = $Obstacles
@onready var background_music = $BackgroundMusic
@onready var floor_collision = $Floor/CollisionShape2D
@onready var floor_color = $Floor/ColorRect
@onready var camera = $Player/Camera2D
@onready var progress_label = $CanvasLayer/HUD/MarginContainer/InfoPanel/VBoxContainer/ProgressLabel
@onready var time_label = $CanvasLayer/HUD/MarginContainer/InfoPanel/VBoxContainer/TimeLabel
@onready var music_label = $CanvasLayer/HUD/MarginContainer/InfoPanel/VBoxContainer/MusicLabel
@onready var end_overlay = $CanvasLayer/EndOverlay
@onready var end_title_label = $CanvasLayer/EndOverlay/PanelContainer/VBoxContainer/TitleLabel
@onready var end_body_label = $CanvasLayer/EndOverlay/PanelContainer/VBoxContainer/BodyLabel
@onready var retry_button = $CanvasLayer/EndOverlay/PanelContainer/VBoxContainer/RetryButton
@onready var menu_button = $CanvasLayer/EndOverlay/PanelContainer/VBoxContainer/MenuButton

var music_duration_seconds := FALLBACK_MUSIC_DURATION_SECONDS
var finish_x := 0.0
var run_finished := false
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	InputConfig.configure_arcade_controls()
	rng.seed = 20260506
	retry_button.focus_neighbor_bottom = retry_button.get_path_to(menu_button)
	menu_button.focus_neighbor_top = menu_button.get_path_to(retry_button)
	_connect_signals()
	_setup_music()
	_build_level()
	_update_hud()

func _process(_delta: float) -> void:
	_update_hud()

func _connect_signals() -> void:
	player.died.connect(_on_player_died)
	finish_line.player_reached_goal.connect(_on_player_reached_goal)
	retry_button.pressed.connect(_on_retry_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

func _setup_music() -> void:
	music_duration_seconds = FALLBACK_MUSIC_DURATION_SECONDS
	var stream = MUSIC_STREAM
	if stream == null:
		music_label.text = "Musika: kargatu ezinda"
		return

	background_music.stream = stream
	music_duration_seconds = max(stream.get_length(), MIN_LEVEL_DURATION_SECONDS)
	music_label.text = "Musika: prest"
	background_music.play()

func _build_level() -> void:
	var level_distance: float = player.get_speed() * music_duration_seconds
	finish_x = PLAYER_START_X + level_distance + FINISH_PADDING
	_configure_floor()
	_generate_obstacles()
	finish_line.position = Vector2(finish_x, 200.0)

func _configure_floor() -> void:
	var track_width := finish_x + TRACK_END_PADDING
	var floor_shape = floor_collision.shape as RectangleShape2D
	floor_shape.size.x = track_width
	floor_collision.position.x = track_width / 2.0
	floor_color.offset_right = track_width
	camera.limit_right = int(track_width)

func _generate_obstacles() -> void:
	for child in obstacles.get_children():
		child.queue_free()

	var cursor_x := 760.0
	var end_limit := finish_x - 900.0
	while cursor_x < end_limit:
		var progress: float = clampf(cursor_x / maxf(end_limit, 1.0), 0.0, 1.0)
		var pattern = _pick_pattern(progress)
		cursor_x = _spawn_pattern(cursor_x, pattern)
		var gap := lerpf(280.0, 150.0, progress) + rng.randf_range(0.0, 80.0)
		if rng.randf() < lerpf(0.22, 0.08, progress):
			gap += 120.0
		cursor_x += gap

func _pick_pattern(progress: float) -> Array:
	var pattern_pool = EARLY_PATTERNS
	if progress > 0.66:
		pattern_pool = LATE_PATTERNS
	elif progress > 0.33:
		pattern_pool = MID_PATTERNS
	return pattern_pool[rng.randi_range(0, pattern_pool.size() - 1)]

func _spawn_pattern(start_x: float, pattern: Array) -> float:
	var furthest_step := 0.0
	for hazard_data in pattern:
		var step := float(hazard_data["step"])
		furthest_step = max(furthest_step, step)
		_spawn_hazard(start_x + (step * SPIKE_STEP), hazard_data)
	return start_x + ((furthest_step + 1.0) * SPIKE_STEP)

func _spawn_hazard(x_position: float, hazard_data: Dictionary) -> void:
	var hazard_type := String(hazard_data.get("type", "spike"))
	var hazard = SPIKE_SCENE.instantiate()
	if hazard_type == "block":
		hazard = BLOCK_SCENE.instantiate()
		hazard.position = Vector2(x_position, GROUND_BLOCK_Y)
	else:
		hazard.position = Vector2(x_position, GROUND_SPIKE_Y)
	obstacles.add_child(hazard)

func _update_hud() -> void:
	var distance_total: float = maxf(finish_x - PLAYER_START_X, 1.0)
	var progress: float = clampf((player.global_position.x - PLAYER_START_X) / distance_total, 0.0, 1.0)
	var remaining_seconds: float = maxf((finish_x - player.global_position.x) / player.get_speed(), 0.0)
	progress_label.text = "Aurrerapena: %d%%" % int(round(progress * 100.0))
	time_label.text = "Geratzen den denbora: %ds" % int(ceil(remaining_seconds))

func _on_player_died() -> void:
	_finish_run(false)

func _on_player_reached_goal(_body: Node2D) -> void:
	_finish_run(true)

func _finish_run(victory: bool) -> void:
	if run_finished:
		return

	run_finished = true
	player.set_active(false)
	background_music.stop()
	end_overlay.visible = true

	if victory:
		end_title_label.text = "Irabazi duzu!"
		end_body_label.text = "Helmugara garaiz iritsi zara.\nBerriro saiatu nahi duzu?"
	else:
		end_title_label.text = "Galdu egin duzu"
		end_body_label.text = "Oztopo batekin talka egin duzu.\nPrest beste saiakera baterako?"

	retry_button.grab_focus()

func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")
