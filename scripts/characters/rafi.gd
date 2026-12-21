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
## The melee frame where the wrench connects (0-based).
@export var melee_impact_frame: int = 2

var facing: int = 1

## A one-shot animation that has the stage until it finishes ("" when none).
var _action: StringName = &""
var _land_timer: float = 0.0
var _was_on_floor: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
## Reach of the wrench, in front of Rafi. Mirrors with the facing.
@onready var melee_range: Area2D = $MeleeRange


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	if not on_floor:
		velocity.y += gravity * delta

	var direction := Input.get_axis("move_left", "move_right")
	if not is_zero_approx(direction):
		facing = 1 if direction > 0.0 else -1
		sprite.flip_h = facing < 0
		melee_range.scale.x = facing

	if Input.is_action_just_pressed("jump") and on_floor and _action == &"":
		velocity.y = jump_velocity
		_play(&"jump_rise", true)

	if Input.is_action_just_pressed("shoot"):
		_fire(on_floor)

	# Plant the feet while firing or swinging on the ground (no separate upper body yet).
	var busy_on_ground := on_floor and (_action == &"shoot_forward" or _action == &"melee")
	velocity.x = 0.0 if busy_on_ground else direction * run_speed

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


## Fire button: a quick wrench hit when an enemy is within reach in front,
## otherwise a shot. Melee never has its own button.
func _fire(on_floor: bool) -> void:
	if _action == &"melee":
		return
	if on_floor and not _enemies_in_reach().is_empty():
		_start_action(&"melee")
	elif on_floor:
		_start_action(&"shoot_forward")
	else:
		_start_action(&"air_shoot_diag_down")


func _enemies_in_reach() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for body in melee_range.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			found.append(body)
	for area in melee_range.get_overlapping_areas():
		if area.is_in_group("enemies"):
			found.append(area)
	return found


func _on_frame_changed() -> void:
	if sprite.animation == &"melee" and sprite.frame == melee_impact_frame:
		for enemy in _enemies_in_reach():
			if enemy.has_method("take_hit"):
				enemy.take_hit(self)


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
