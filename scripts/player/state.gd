class_name State
extends Node

## Base class for all player states.

signal transitioned(state_name: StringName)

var player: CharacterBody2D
var state_machine: Node

func enter(_msg := {}) -> void:
	pass

func exit() -> void:
	pass

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass
