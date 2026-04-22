extends State

func enter(_msg := {}) -> void:
	player.velocity.x = 0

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

	if Input.get_axis("move_left", "move_right") != 0:
		state_machine.transition_to("RunState")
