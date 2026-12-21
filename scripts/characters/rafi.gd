class_name Rafi
extends CharacterBody2D
## Rafi "Wrench", the playable junkyard mechanic, drawn as frame-by-frame sprites.
##
## Every frame shares one 120x76 canvas with Rafi's feet at the node's origin,
## so animations can switch without the sprite jumping. Facing left is a
## horizontal flip.

@export var run_speed: float = 100.0
@export var jump_velocity: float = -340.0
@export var gravity: float = 980.0
## How long the landing frame shows after touching down.
@export var land_time: float = 0.1
## Vertical speed (px/s) under which the jump counts as at its peak.
@export var peak_band: float = 110.0

var facing: int = 1

## A one-shot animation that has the stage until it finishes ("" when none).
var _action: StringName = &""
var _land_timer: float = 0.0
var _was_on_floor: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	if not on_floor:
		velocity.y += gravity * delta

	var direction := Input.get_axis("move_left", "move_right")
	if not is_zero_approx(direction):
		facing = 1 if direction > 0.0 else -1
		sprite.flip_h = facing < 0

	if Input.is_action_just_pressed("jump") and on_floor and _action == &"":
		velocity.y = jump_velocity
		_play(&"jump_rise", true)

	if Input.is_action_just_pressed("shoot"):
		_start_action(&"shoot_forward" if on_floor else &"air_shoot_diag_down")

	# Plant the feet while firing on the ground (there's no separate upper body yet).
	var firing_on_ground := on_floor and _action == &"shoot_forward"
	velocity.x = 0.0 if firing_on_ground else direction * run_speed

	move_and_slide()
	on_floor = is_on_floor()

	if on_floor and not _was_on_floor:
		_land_timer = land_time
		if String(_action).begins_with("air_"):
			_action = &""
	_was_on_floor = on_floor
	_land_timer = maxf(_land_timer - delta, 0.0)

	_update_animation(on_floor, direction)


func _update_animation(on_floor: bool, direction: float) -> void:
	if _action != &"":
		return
	if not on_floor:
		if velocity.y < -peak_band:
			_play(&"jump_rise")
		elif velocity.y <= peak_band:
			_play(&"jump_peak")
		else:
			_play(&"jump_fall")
	elif _land_timer > 0.0:
		_play(&"jump_land")
	elif not is_zero_approx(direction):
		_play(&"run")
	else:
		_play(&"idle")


func _start_action(anim: StringName) -> void:
	_action = anim
	_play(anim, true)


func _play(anim: StringName, restart: bool = false) -> void:
	if sprite.animation != anim or restart:
		sprite.play(anim)
		if restart:
			sprite.set_frame_and_progress(0, 0.0)


func _on_animation_finished() -> void:
	if sprite.animation == _action:
		_action = &""
