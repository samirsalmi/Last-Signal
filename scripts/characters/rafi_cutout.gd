# Old cutout-rig controller, kept with its scene for reference; not used by the game.
extends CharacterBody2D
## Rafi "Wrench", the playable junkyard mechanic.
##
## First milestone: walks left and right on flat ground. Input comes from the
## move_left / move_right actions, which the keyboard (arrows, A/D) and the
## on-screen touch stick both drive.

@export var walk_speed: float = 100.0
@export var acceleration: float = 900.0
@export var friction: float = 1400.0
## Below this horizontal speed Rafi plays the idle animation.
@export var idle_speed_threshold: float = 8.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)

## Holds the skeleton. Its scale is the art scale (parts are drawn at 4x),
## and its x sign is the facing direction.
@onready var visual: Node2D = $Visual
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var direction := Input.get_axis("move_left", "move_right")
	var target_speed := direction * walk_speed
	var rate := acceleration if not is_zero_approx(direction) else friction
	velocity.x = move_toward(velocity.x, target_speed, rate * delta)

	move_and_slide()

	if not is_zero_approx(direction):
		# Flip the whole rig so Rafi faces the walking direction.
		visual.scale.x = signf(direction) * absf(visual.scale.x)

	_update_animation()


func _update_animation() -> void:
	var speed := absf(velocity.x)
	if speed > idle_speed_threshold:
		if animation_player.current_animation != "walk":
			animation_player.play("walk")
		# Match leg speed to ground speed so the feet don't slide.
		animation_player.speed_scale = clampf(speed / walk_speed, 0.4, 1.5)
	else:
		if animation_player.current_animation != "idle":
			animation_player.play("idle", 0.15)
		animation_player.speed_scale = 1.0
