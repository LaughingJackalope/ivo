extends State

func physics_update(_delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to("FallState")
		return

	if Input.is_action_just_pressed("jump"):
		state_machine.transition_to("JumpState")
		return

	if Input.is_action_just_pressed("dash"):
		state_machine.transition_to("DashState")
		return

	var input_direction_x := Input.get_axis("move_left", "move_right")
	player.velocity.x = input_direction_x * player.SPEED

	if is_equal_approx(input_direction_x, 0.0):
		state_machine.transition_to("IdleState")
