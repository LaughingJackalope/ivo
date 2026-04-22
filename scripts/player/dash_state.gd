extends State

@export var dash_duration := 0.2
var dash_timer := 0.0
var dash_direction := Vector2.ZERO

func enter(_msg := {}) -> void:
	dash_timer = dash_duration
	# Dash in the direction of input, or current facing direction
	var input_x = Input.get_axis("move_left", "move_right")
	if input_x != 0:
		dash_direction = Vector2(sign(input_x), 0)
	else:
		dash_direction = Vector2(player.facing_direction, 0)

	player.velocity = dash_direction * player.DASH_SPEED
	# Optional: Disable player collision with certain layers here for i-frames

func physics_update(delta: float) -> void:
	dash_timer -= delta

	# Maintain dash velocity
	player.velocity = dash_direction * player.DASH_SPEED

	if dash_timer <= 0:
		if player.is_on_floor():
			state_machine.transition_to("IdleState")
		else:
			state_machine.transition_to("FallState")
