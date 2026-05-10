extends CharacterBody2D

signal died

const SPEED := 400.0
const JUMP_VELOCITY := -680.0
const GRAVITY := 2600.0
const FALL_LIMIT_Y := 1100.0

var is_active := true

func _physics_process(delta: float) -> void:
	if not is_active:
		velocity = Vector2.ZERO
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
		$Sprite2D.rotation += 5.0 * delta
	else:
		$Sprite2D.rotation = round($Sprite2D.rotation / (PI / 2.0)) * (PI / 2.0)

	if is_on_floor() and Input.is_action_pressed("jump"):
		velocity.y = JUMP_VELOCITY

	velocity.x = SPEED
	move_and_slide()

	if global_position.y > FALL_LIMIT_Y:
		die()

func die() -> void:
	if not is_active:
		return
	is_active = false
	velocity = Vector2.ZERO
	died.emit()

func set_active(active: bool) -> void:
	is_active = active
	if not is_active:
		velocity = Vector2.ZERO

func get_speed() -> float:
	return SPEED
