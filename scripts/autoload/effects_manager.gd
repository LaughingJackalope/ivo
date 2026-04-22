extends Node

## Manages global feedback effects like hit-stop and screenshake.

func _ready() -> void:
	GameEvents.hitstop_requested.connect(trigger_hitstop)

func trigger_hitstop(duration: float) -> void:
	if duration <= 0: return

	get_tree().paused = true
	await get_tree().create_timer(duration, true, false, true).timeout
	get_tree().paused = false

# Screenshake is usually handled by the Camera,
# but this could emit a signal that the Camera2D listens to.
