extends State

func enter(_msg := {}) -> void:
	player.velocity.y = player.JUMP_VELOCITY

func physics_update(delta: float) -> void:
	var input_direction_x := Input.get_axis("move_left", "move_right")
	player.velocity.x = input_direction_x * player.SPEED
	player.velocity.y += player.GRAVITY * delta

	if player.velocity.y > 0:
		state_machine.transition_to("FallState")
		return

	if player.is_on_floor():
		if is_equal_approx(input_direction_x, 0.0):
			state_machine.transition_to("IdleState")
		else:
			state_machine.transition_to("RunState")
