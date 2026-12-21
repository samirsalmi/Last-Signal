class_name Crawler
extends CharacterBody2D
## The Crawler: a small walking gun turret. It walks toward Rafi, stops at
## shooting distance and fires on a steady beat. When Rafi is in the air above
## and in front of it, it tilts its gun up and fires diagonally instead.
##
## The art faces left; facing right is a horizontal flip. Every frame shares a
## 70x40 canvas with the feet at the node's origin.

const BULLET_SCENE := preload("res://scenes/combat/bullet.tscn")

## Physics layers (bit values): world 1, player 2.
const SHOT_MASK := 1 | 2

@export var walk_speed: float = 34.0
@export var gravity: float = 980.0
## It stops walking once Rafi is this close (px, horizontally).
@export var shoot_range: float = 140.0
## It only starts walking when Rafi is this far, so it doesn't jitter at the edge.
@export var chase_range: float = 160.0
## Seconds between shots.
@export var fire_interval: float = 1.2
@export var max_health: int = 4
@export var bullet_speed: float = 150.0
## How long the wreck stays after the death animation, then it fades.
@export var wreck_time: float = 1.0
## The shot frame of shoot_forward and shoot_diag_up (0-based).
@export var fire_frame: int = 1
## Rafi counts as "above" when his feet are at least this much higher.
@export var above_margin: float = 24.0

## -1 left, 1 right.
var facing: int = -1
var health: int = 4

## A one-shot animation that has the stage until it finishes ("" when none).
var _action: StringName = &""
var _fire_timer: float = 0.6
var _dead: bool = false
var _chasing: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var hurtbox: Area2D = $Hurtbox


func _ready() -> void:
	health = max_health
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	_face(facing)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = 0.0

	var target := _target()
	if not _dead and target != null:
		var dx := target.global_position.x - global_position.x
		if _action == &"" and absf(dx) > 2.0:
			_face(1 if dx > 0.0 else -1)

		var distance := absf(dx)
		if distance > chase_range:
			_chasing = true
		elif distance <= shoot_range:
			_chasing = false

		if _chasing and _action == &"":
			velocity.x = facing * walk_speed
		elif not _chasing:
			_fire_timer -= delta
			if _fire_timer <= 0.0 and _action == &"":
				_fire_timer = fire_interval
				_start_action(&"shoot_diag_up" if _target_above(target) else &"shoot_forward")

	move_and_slide()
	_update_animation()


func _target() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


## In the air, higher than the Crawler and on the side it faces.
func _target_above(target: Node2D) -> bool:
	var airborne := target is CharacterBody2D and not (target as CharacterBody2D).is_on_floor()
	var higher := target.global_position.y < global_position.y - above_margin
	var in_front := signf(target.global_position.x - global_position.x) == facing
	return airborne and higher and in_front


func _update_animation() -> void:
	if _action != &"" or _dead:
		return
	_play(&"walk" if not is_zero_approx(velocity.x) else &"idle")


func _face(dir: int) -> void:
	facing = dir
	sprite.flip_h = facing > 0


func _on_frame_changed() -> void:
	if sprite.frame != fire_frame:
		return
	if sprite.animation == &"shoot_forward":
		_shoot(Vector2(26.0 * facing, -14.0), Vector2(facing, 0.0))
	elif sprite.animation == &"shoot_diag_up":
		_shoot(Vector2(24.0 * facing, -33.0), Vector2(facing, -1.0).normalized())


func _shoot(muzzle: Vector2, dir: Vector2) -> void:
	var shot: Bullet = BULLET_SCENE.instantiate() as Bullet
	shot.shooter = self
	shot.direction = dir
	shot.speed = bullet_speed
	shot.collision_mask = SHOT_MASK
	shot.color = Color(1.0, 0.45, 0.2)
	shot.length = 5.0
	shot.thickness = 3.0
	shot.position = global_position + muzzle
	get_parent().add_child(shot)


## Rafi's bullets (1) and wrench (2) both land here.
func take_hit(_from: Node = null, damage: int = 1) -> void:
	if _dead:
		return
	health -= damage
	if health <= 0:
		_die()
	else:
		_start_action(&"hit")


func _die() -> void:
	_dead = true
	_action = &"death"
	remove_from_group("enemies")
	body_shape.set_deferred("disabled", true)
	hurtbox.set_deferred("monitorable", false)
	_play(&"death", true)


func _on_animation_finished() -> void:
	if sprite.animation == &"death":
		var fade := create_tween()
		fade.tween_interval(wreck_time)
		fade.tween_property(sprite, "modulate:a", 0.0, 0.4)
		fade.tween_callback(queue_free)
	elif sprite.animation == _action:
		_action = &""


func _start_action(anim: StringName) -> void:
	_action = anim
	_play(anim, true)


func _play(anim: StringName, restart: bool = false) -> void:
	if sprite.animation != anim or restart:
		sprite.play(anim)
		if restart:
			sprite.set_frame_and_progress(0, 0.0)
