class_name Player
extends CharacterBody2D

## Main player controller for Nikita Boar.

const SPEED = 480.0
const JUMP_VELOCITY = -600.0
const GRAVITY = 1800.0
const DASH_SPEED = 800.0
const MELEE_RANGE = 32.0

@onready var state_machine: StateMachine = $StateMachine
@onready var sprite: Sprite2D = $Sprite2D
@onready var melee_zone: Area2D = $MeleeZone
# @onready var muzzle_marker: Marker2D = $MuzzleMarker

var can_melee: bool = false
var aim_direction: Vector2 = Vector2.RIGHT
var facing_direction: float = 1.0 # 1.0 for Right, -1.0 for Left

func _ready() -> void:
	if has_node("MeleeZone"):
		$MeleeZone.body_entered.connect(_on_melee_zone_body_entered)
		$MeleeZone.body_exited.connect(_on_melee_zone_body_exited)

func _physics_process(_delta: float) -> void:
	update_aim_direction()
	move_and_slide()

func update_aim_direction() -> void:
	var input_dir = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	if input_dir != Vector2.ZERO:
		# Snap to 8 directions
		aim_direction = input_dir.sign()
		if input_dir.x != 0:
			facing_direction = sign(input_dir.x)
	else:
		# Default aim is horizontal based on facing direction
		aim_direction = Vector2(facing_direction, 0)

	# Update sprite flip (optional, usually handled in animation tree but for now:)
	if facing_direction < 0:
		sprite.flip_h = true
	else:
		sprite.flip_h = false

func _on_melee_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		can_melee = true

func _on_melee_zone_body_exited(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		var enemies = $MeleeZone.get_overlapping_bodies()
		can_melee = false
		for e in enemies:
			if e.is_in_group("enemies"):
				can_melee = true
				break
