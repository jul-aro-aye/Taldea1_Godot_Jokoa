class_name InputConfig
extends RefCounted

static func configure_arcade_controls() -> void:
	_replace_action_keys("jump", [KEY_T])
	_replace_action_keys("ui_accept", [KEY_G])
	_replace_action_keys("ui_up", [KEY_UP])
	_replace_action_keys("ui_down", [KEY_DOWN])
	_replace_action_keys("ui_left", [KEY_LEFT])
	_replace_action_keys("ui_right", [KEY_RIGHT])

static func _replace_action_keys(action_name: StringName, keycodes: Array[int]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	InputMap.action_erase_events(action_name)

	for keycode in keycodes:
		var event := InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		InputMap.action_add_event(action_name, event)
