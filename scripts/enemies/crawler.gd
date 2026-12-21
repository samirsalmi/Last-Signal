class_name Crawler
extends CharacterBody2D
## The Crawler: a walking gun turret, a little taller than Rafi. It walks toward
## Rafi, stops at shooting distance and fires on a steady beat. When Rafi is in the air above
## and in front of it, it tilts its gun up and fires diagonally instead.
##
## Besides walking up, a Crawler can arrive by climbing out of a hole in the
## ground, walking down a wall or crawling along a ceiling and dropping. Those
## reuse the walk frames, turned to stand on the wall or ceiling.
##
## The art faces left; facing right is a horizontal flip. Every frame shares a
## 170x94 canvas with the feet at the node's origin. Its gun fires at the height
## of Rafi's torso. Crawlers are slower shots than Rafi; they win by numbers.

## How it is moving: on its feet, or arriving by one of the special routes.
enum Mode { NORMAL, EMERGE, WALL, CEILING }

const BULLET_SCENE := preload("res://scenes/combat/bullet.tscn")

## Physics layers (bit values): world 1, player 2.
const SHOT_MASK := 1 | 2

@export var walk_speed: float = 46.0
@export var gravity: float = 980.0
## It stops walking once Rafi is this close (px, horizontally). Each Crawler
## adds a random amount (range_spread) so a group spreads out.
@export var shoot_range: float = 160.0
@export var range_spread: float = 40.0
## Seconds between shots, plus up to fire_jitter so a group doesn't fire as one.
@export var fire_interval: float = 1.6
@export var fire_jitter: float = 0.5
@export var max_health: int = 6
@export var bullet_speed: float = 170.0
## How long the wreck stays after the death animation, then it fades.
@export var wreck_time: float = 1.0
## The shot frame of shoot_forward and shoot_diag_up (0-based).
@export var fire_frame: int = 1
## Rafi counts as "above" when his feet are at least this much higher.
@export var above_margin: float = 40.0
## It only stops to shoot when Rafi is about level with it. Higher or lower
## (on a roof, say), it keeps walking toward him and drops off edges.
@export var level_margin: float = 60.0
## Speed on walls, ceilings and when climbing out of a hole.
@export var climb_speed: float = 60.0

## -1 left, 1 right.
var facing: int = -1
var health: int = 6
var mode: Mode = Mode.NORMAL

## A one-shot animation that has the stage until it finishes ("" when none).
var _action: StringName = &""
var _fire_timer: float = 0.6
var _dead: bool = false
var _chasing: bool = true
## It only starts walking again when Rafi gets this far, so it doesn't jitter at the edge.
var _chase_range: float = 150.0

## Where the special route ends: the ground line for EMERGE, the bottom of the
## wall for WALL.
var _route_end_y: float = 0.0
## Which side the wall is on (1 = to the right of the Crawler).
var _wall_side: int = 1
## The stretch of ceiling it may crawl along.
var _ceiling_min_x: float = -INF
var _ceiling_max_x: float = INF

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	health = max_health
	shoot_range += randf() * range_spread
	_chase_range = shoot_range + 20.0
	_fire_timer = randf_range(0.3, 0.8 + fire_jitter)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	_face(facing)


## Starts below ground_y, hidden behind the street, and climbs up out of the hole.
func emerge_from(ground_y: float, depth: float = 90.0) -> void:
	mode = Mode.EMERGE
	_route_end_y = ground_y
	position.y = ground_y + depth
	z_index = -1
	body_shape.set_deferred("disabled", true)
	_play(&"walk")


## Walks head first down a wall whose face is at wall_x, until bottom_y.
## side is 1 when the wall is to the right of the Crawler, -1 when to the left.
func climb_down_wall(wall_x: float, side: int, bottom_y: float) -> void:
	mode = Mode.WALL
	_wall_side = side
	_route_end_y = bottom_y
	position.x = wall_x
	# Feet against the wall, head pointing down.
	rotation = -PI / 2.0 * side
	sprite.flip_h = side < 0
	_play(&"walk")


## Hangs upside down under a ceiling at ceiling_y, crawls toward Rafi and drops
## when it is over him or reaches the end of the ceiling.
func crawl_ceiling(ceiling_y: float, min_x: float, max_x: float) -> void:
	mode = Mode.CEILING
	position.y = ceiling_y
	_ceiling_min_x = min_x
	_ceiling_max_x = max_x
	rotation = PI
	_play(&"walk")


func _move_on_route(delta: float) -> void:
	match mode:
		Mode.EMERGE:
			position.y -= climb_speed * delta
			if position.y <= _route_end_y:
				position.y = _route_end_y
				z_index = 0
				body_shape.set_deferred("disabled", false)
				velocity = Vector2(0.0, -160.0)
				mode = Mode.NORMAL
		Mode.WALL:
			position.y += climb_speed * delta
			if position.y >= _route_end_y:
				_leave_route()
		Mode.CEILING:
			var target := _target()
			var dir := -1.0
			if target != null:
				var dx := target.global_position.x - global_position.x
				if absf(dx) < 24.0:
					_leave_route()
					return
				dir = signf(dx)
			# Upside down, the art faces right unless flipped.
			sprite.flip_h = dir < 0.0
			position.x += dir * climb_speed * delta
			if position.x <= _ceiling_min_x or position.x >= _ceiling_max_x:
				_leave_route()


## Back on its feet, falling from wherever the route ended.
func _leave_route() -> void:
	if mode == Mode.WALL:
		# Step off the wall so the body clears it.
		position.x -= _wall_side * 40.0
	elif mode == Mode.CEILING:
		# The body hung below the ceiling; stand it up in the same space.
		position.y += 78.0
	rotation = 0.0
	z_index = 0
	body_shape.set_deferred("disabled", false)
	velocity = Vector2.ZERO
	mode = Mode.NORMAL
	_face(facing)


func _physics_process(delta: float) -> void:
	if mode != Mode.NORMAL:
		if not _dead:
			_move_on_route(delta)
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = 0.0

	var target := _target()
	if not _dead and target != null:
		var dx := target.global_position.x - global_position.x
		if _action == &"" and absf(dx) > 2.0:
			_face(1 if dx > 0.0 else -1)

		var distance := absf(dx)
		var level := absf(target.global_position.y - global_position.y) < level_margin
		if distance > _chase_range or not level:
			_chasing = true
		elif distance <= shoot_range:
			_chasing = false

		if _chasing and _action == &"":
			velocity.x = facing * walk_speed
		elif not _chasing:
			_fire_timer -= delta
			if _fire_timer <= 0.0 and _action == &"":
				_fire_timer = fire_interval + randf() * fire_jitter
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
	var moving := not is_zero_approx(velocity.x) or not is_on_floor()
	_play(&"walk" if moving else &"idle")


func _face(dir: int) -> void:
	facing = dir
	sprite.flip_h = facing > 0


func _on_frame_changed() -> void:
	if sprite.frame != fire_frame:
		return
	if sprite.animation == &"shoot_forward":
		_shoot(Vector2(56.0 * facing, -33.0), Vector2(facing, 0.0))
	elif sprite.animation == &"shoot_diag_up":
		_shoot(Vector2(50.0 * facing, -74.0), Vector2(facing, -1.0).normalized())


func _shoot(muzzle: Vector2, dir: Vector2) -> void:
	var shot: Bullet = BULLET_SCENE.instantiate() as Bullet
	shot.shooter = self
	shot.direction = dir
	shot.speed = bullet_speed
	shot.collision_mask = SHOT_MASK
	shot.color = Color(1.0, 0.45, 0.2)
	shot.length = 8.0
	shot.thickness = 4.0
	shot.position = global_position + muzzle
	get_parent().add_child(shot)


## Rafi's bullets (1 each) and wrench (3) both land here.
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
	if mode != Mode.NORMAL:
		_leave_route()
	_action = &"death"
	remove_from_group("enemies")
	body_shape.set_deferred("disabled", true)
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
