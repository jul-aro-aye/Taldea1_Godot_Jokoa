extends Area2D

signal player_reached_goal(body: Node2D)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_reached_goal.emit(body)
