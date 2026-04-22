class_name StateMachine
extends Node

## Generic state machine that handles state transitions.

@export var initial_state: State

@onready var state: State = initial_state

func _ready() -> void:
	await owner.ready
	for child in get_children():
		if child is State:
			child.player = owner
			child.state_machine = self
			child.transitioned.connect(_on_state_transitioned)

	if state:
		state.enter()

func _unhandled_input(event: InputEvent) -> void:
	state.handle_input(event)

func _process(delta: float) -> void:
	state.update(delta)

func _physics_process(delta: float) -> void:
	state.physics_update(delta)

func transition_to(target_state_name: StringName, msg := {}) -> void:
	if not has_node(target_state_name):
		return

	var target_state: State = get_node(target_state_name)

	state.exit()
	state = target_state
	state.enter(msg)

func _on_state_transitioned(target_state_name: StringName) -> void:
	transition_to(target_state_name)
