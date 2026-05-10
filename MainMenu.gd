extends Control

@onready var play_button: Button = $PanelContainer/MarginContainer/VBoxContainer/PlayButton
@onready var exit_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ExitButton

func _ready() -> void:
	InputConfig.configure_arcade_controls()
	play_button.focus_neighbor_bottom = play_button.get_path_to(exit_button)
	exit_button.focus_neighbor_top = exit_button.get_path_to(play_button)
	play_button.grab_focus()

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Level.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()
