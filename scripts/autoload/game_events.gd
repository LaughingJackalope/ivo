extends Node

## Global signal bus for decoupled communication.

signal player_hit(damage: int)
signal enemy_died(score: int)
signal screenshake_requested(intensity: float, duration: float)
signal hitstop_requested(duration: float)
