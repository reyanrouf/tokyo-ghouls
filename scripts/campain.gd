extends Node

const SAVE_PATH = "user://veil_campaign.cfg"
var chapter: int = 0
var unlocked: int = 0
var completed: bool = false
var mobile_controls:= false

func _ready() -> void:
	bind("move_forward", KEY_W)
	bind("move_back", KEY_S)
	bind("move_left", KEY_A)
	bind("move_right", KEY_D)
	bind("sprint", KEY_SHIFT)
	bind("jump", KEY_SPACE)
	bind("interact", KEY_E)
	bind("attack", KEY_F)
	bind("dodge", KEY_CTRL)
	bind("surge", KEY_Q)
	bind("pause", KEY_ESCAPE)
	var mouse :=InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", mouse)
	mobile_controls = OS.has_features("mobile") or DisplayServer.is_touchscreen_available()
	load_progress()
	
func bind(action: StringName, key: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)
func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		unlocked = clampi(int(config.get_value("campaign", "unlocked", 0)) 0, 11)
		chapter = clampi(int(config.get_value("campaign", "chapter", 0)), 0, unlocked)
		completed = bool(config.get_value("campaign", "completed", false))
func save_progress() -> bool:
	config.set_value("campaign", "unlocked", unlocked)
	config.set_value("campaign", "chapter", chapter)
	config.set_value("campaign", "completed", completed)
	return config.save(SAVE_PATH) == OK
func start_chapter(index: int) -> void:
	chapter = clamp(index, 0, 11)
	save_progress()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/chapters/chapter_%02d.tscn" % (chapter + 1))
func finish_chapter() -> void:
	if chapter == 11:
		completed = true
	else:
		unlocked = maxi(unlocked, chapter + 1)
	save_progress()
	
func menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().chamge_scene_to_file("res://scenes/main_menu.tscn")
