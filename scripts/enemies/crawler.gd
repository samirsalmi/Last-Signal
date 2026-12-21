class_name Crawler
extends CharacterBody2D
## The Crawler: a walking gun turret, a little taller than Rafi. It walks toward
## Rafi, stops at shooting distance and fires on a slow, steady beat. When Rafi
## is in the air above and in front of it, it fires diagonally up instead.
##
## Besides walking up, a Crawler can arrive by climbing out of a hole in the
## ground, walking down a wall or crawling along a ceiling and dropping. On a
## wall or ceiling it uses the "top" animations (seen from above: top_walk,
## top_shoot, top_death) when the SpriteFrames has them, and otherwise the side
## view turned to stand on the surface. From there, and from a roof, it shoots
## straight at Rafi; seen from above it turns to face him first, so the shot
## leaves from the muzzle flash.
##
## The side art faces left; facing right is a horizontal flip. Every side frame
## shares a 170x94 canvas with the feet at the node's origin. Top frames are
## drawn centred on the node, front pointing up. Crawlers are slower shots than Rafi; they win by
## numbers.

## How it is moving: on its feet, or arriving by one of the special routes.
enum Mode { NORMAL, EMERGE, WALL, CEILING }

const BULLET_SCENE := preload("res://scenes/combat/bullet.tscn")

## Physics layers (bit values): world 1, player 2.
const SHOT_MASK := 1 | 2
## Where a side-view Crawler's gun is, relative to its feet, facing left.
const MUZZLE_FORWARD := Vector2(-56.0, -33.0)
const MUZZLE_DIAG_UP := Vector2(-50.0, -74.0)
## Where a top-view Crawler's gun ends, relative to its centre (front up).
const MUZZLE_TOP := Vector2(-4.0, -60.0)
## Rafi's torso, relative to his feet: where aimed shots go.
const TARGET_TORSO := Vector2(0.0, -35.0)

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
## The shot frame of the shooting animations (0-based).
@export var fire_frame: int = 1
## Rafi counts as "above" when his feet are at least this much higher.
@export var above_margin: float = 40.0
## It only stops to shoot when Rafi is about level with it. Higher up (on a
## roof, say), it keeps walking toward him, firing aimed shots on the way, and
## drops off the edge.
@export var level_margin: float = 60.0
## From a wall, ceiling or roof it only shoots when Rafi is this close.
@export var aimed_range: float = 340.0
## Speed on walls, ceilings and when climbing out of a hole.
@export var climb_speed: float = 60.0
## Crawlers closer than this on the same floor push apart.
@export var separation: float = 90.0
@export var separation_speed: float = 60.0
## With top-view art: how far onto the wall's face it is drawn (its hit area
## still reaches out past the face), and how far below a ceiling it hangs.
@export var top_inset: float = 10.0
@export var top_ceiling_inset: float = 40.0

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
## The next shot from shoot_forward goes at Rafi instead of straight ahead.
var _aimed: bool = false
## The SpriteFrames has the top-view animations.
var _top_view: bool = false
var _side_offset: Vector2 = Vector2.ZERO
var _flash: float = 0.0
## Which way it faces while walking a wall or ceiling (top view), and where a
## shot from there goes.
var _travel_rotation: float = 0.0
var _aim_dir: Vector2 = Vector2.UP
var _side_shape: Shape2D
var _side_shape_position: Vector2 = Vector2.ZERO
var _top_shape: RectangleShape2D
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
	_side_offset = sprite.offset
	_top_view = sprite.sprite_frames.has_animation(&"top_walk")
	_side_shape = body_shape.shape
	_side_shape_position = body_shape.position
	# Seen from above it is long and narrow, centred on the node.
	_top_shape = RectangleShape2D.new()
	_top_shape.size = Vector2(50.0, 90.0)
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
	if _top_view:
		# Seen from above, on the wall's face, head pointing down.
		position.x = wall_x + side * top_inset
		_travel_rotation = PI
		rotation = PI
		sprite.flip_h = false
		_use_top_shape()
	else:
		# Side view turned: feet against the wall, head pointing down.
		position.x = wall_x
		rotation = -PI / 2.0 * side
		sprite.flip_h = side < 0
	_play_route(&"walk")


## Hangs under a ceiling at ceiling_y, crawls toward Rafi and drops when it is
## over him or reaches the end of the ceiling.
func crawl_ceiling(ceiling_y: float, min_x: float, max_x: float) -> void:
	mode = Mode.CEILING
	position.y = ceiling_y + (top_ceiling_inset if _top_view else 0.0)
	_ceiling_min_x = min_x
	_ceiling_max_x = max_x
	rotation = PI
	_travel_rotation = -PI / 2.0
	if _top_view:
		rotation = _travel_rotation
		sprite.flip_h = false
		_use_top_shape()
	_play_route(&"walk")


func _physics_process(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			sprite.modulate = Color.WHITE
	if mode != Mode.NORMAL:
		if not _dead:
			_move_on_route(delta)
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = 0.0

	var target := _target()
	if not _dead and target != null:
		_think(target, delta)

	move_and_slide()
	_update_animation()


func _think(target: Node2D, delta: float) -> void:
	var dx := target.global_position.x - global_position.x
	if _action == &"" and absf(dx) > 2.0:
		_face(1 if dx > 0.0 else -1)

	var distance := absf(dx)
	var level := absf(target.global_position.y - global_position.y) < level_margin
	var elevated := is_on_floor() and target.global_position.y > global_position.y + level_margin
	# Off screen (while the screen is locked, say) it always walks in.
	if distance > _chase_range or not level or not _on_screen():
		_chasing = true
	elif distance <= shoot_range:
		_chasing = false

	if _chasing:
		if _action == &"":
			velocity.x = facing * walk_speed + _separation_push()
		# Up on a roof it fires down at Rafi as it comes.
		if elevated and global_position.distance_to(target.global_position) < aimed_range:
			_fire_timer -= delta
			if _fire_timer <= 0.0 and _action == &"":
				_fire_timer = fire_interval + randf() * fire_jitter
				_aimed = true
				_start_action(&"shoot_forward")
	else:
		if _action == &"":
			velocity.x = _separation_push()
		_fire_timer -= delta
		if _fire_timer <= 0.0 and _action == &"":
			_fire_timer = fire_interval + randf() * fire_jitter
			_aimed = false
			_start_action(&"shoot_diag_up" if _target_above(target) else &"shoot_forward")


func _move_on_route(delta: float) -> void:
	if mode == Mode.EMERGE:
		position.y -= climb_speed * delta
		if position.y <= _route_end_y:
			position.y = _route_end_y
			z_index = 0
			body_shape.set_deferred("disabled", false)
			velocity = Vector2(0.0, -160.0)
			mode = Mode.NORMAL
		return

	# Holds still while a shot plays.
	if _action != &"":
		return
	_play_route(&"walk")
	if _top_view:
		rotation = _travel_rotation
	var target := _target()
	if target != null:
		_fire_timer -= delta
		var close := global_position.distance_to(target.global_position) < aimed_range
		if _fire_timer <= 0.0 and close:
			_fire_timer = fire_interval + randf() * fire_jitter
			_aim_dir = (target.global_position + TARGET_TORSO - _route_center()).normalized()
			if _top_view:
				# Turn to face Rafi, so the shot leaves from the muzzle flash.
				rotation = _aim_dir.angle() + PI / 2.0
			_play_route(&"shoot", true)
			_action = sprite.animation
			return

	if mode == Mode.WALL:
		# Waits rather than climbing over another Crawler lower on the same wall.
		if not _wall_blocked():
			position.y += climb_speed * delta
		if position.y >= _route_end_y:
			_leave_route()
	elif mode == Mode.CEILING:
		var dir := -1.0
		if target != null:
			var dx := target.global_position.x - global_position.x
			if absf(dx) < 24.0:
				_leave_route()
				return
			dir = signf(dx)
		if _top_view:
			# Head first along the ceiling.
			_travel_rotation = dir * PI / 2.0
			rotation = _travel_rotation
		else:
			# Upside down, the side art faces right unless flipped.
			sprite.flip_h = dir < 0.0
		position.x += dir * climb_speed * delta
		if position.x <= _ceiling_min_x or position.x >= _ceiling_max_x:
			_leave_route()


func _use_top_shape() -> void:
	body_shape.set_deferred("shape", _top_shape)
	body_shape.position = Vector2.ZERO


## The middle of its body, where aimed shots are measured from.
func _route_center() -> Vector2:
	return global_position if _top_view else to_global(Vector2(0.0, -38.0))


func _wall_blocked() -> bool:
	for other in get_tree().get_nodes_in_group("enemies"):
		var crawler := other as Crawler
		if crawler == null or crawler == self or crawler.mode != Mode.WALL:
			continue
		var below := crawler.global_position.y - global_position.y
		if absf(crawler.global_position.x - global_position.x) < 10.0 and below > 0.0 and below < 130.0:
			return true
	return false


## Back on its feet, falling from wherever the route ended.
func _leave_route() -> void:
	if mode == Mode.WALL:
		# Step off the wall so the body clears it.
		position.x -= _wall_side * (40.0 + (top_inset if _top_view else 0.0))
	elif mode == Mode.CEILING:
		# Stand it up in the space it hung in.
		position.y += 78.0 - (top_ceiling_inset if _top_view else 0.0)
	rotation = 0.0
	body_shape.set_deferred("shape", _side_shape)
	body_shape.position = _side_shape_position
	z_index = 0
	sprite.offset = _side_offset
	body_shape.set_deferred("disabled", false)
	velocity = Vector2.ZERO
	mode = Mode.NORMAL
	_action = &""
	_face(facing)


## Plays a wall or ceiling animation: walk, shoot or death, from the top-view
## set when there is one, otherwise the side view.
func _play_route(base: StringName, restart: bool = false) -> void:
	if _top_view:
		sprite.offset = Vector2.ZERO
		_play(StringName("top_" + base), restart)
	else:
		sprite.offset = _side_offset
		var side_anim := {&"walk": &"walk", &"shoot": &"shoot_forward", &"death": &"death"}
		_play(side_anim[base], restart)


func _target() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


## In the air, higher than the Crawler and on the side it faces.
func _target_above(target: Node2D) -> bool:
	var airborne := target is CharacterBody2D and not (target as CharacterBody2D).is_on_floor()
	var higher := target.global_position.y < global_position.y - above_margin
	var in_front := signf(target.global_position.x - global_position.x) == facing
	return airborne and higher and in_front


func _on_screen() -> bool:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return true
	var half := get_viewport_rect().size.x * 0.5 - 30.0
	return absf(global_position.x - camera.get_screen_center_position().x) < half


## Sideways speed that moves it away from Crawlers standing too close.
func _separation_push() -> float:
	var push := 0.0
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self or not other is Crawler:
			continue
		var crawler := other as Crawler
		if crawler.mode != Mode.NORMAL:
			continue
		var d := global_position.x - crawler.global_position.x
		if absf(d) < separation and absf(global_position.y - crawler.global_position.y) < 40.0:
			var away := signf(d)
			if d == 0.0:
				away = 1.0 if get_instance_id() > other.get_instance_id() else -1.0
			push += away * (separation - absf(d)) / separation
	return clampf(push, -1.0, 1.0) * separation_speed


func _update_animation() -> void:
	if _action != &"" or _dead:
		return
	var moving := absf(velocity.x) > 5.0 or not is_on_floor()
	_play(&"walk" if moving else &"idle")


func _face(dir: int) -> void:
	facing = dir
	sprite.flip_h = facing > 0


func _on_frame_changed() -> void:
	if sprite.frame != fire_frame or _dead:
		return
	var target := _target()
	if mode == Mode.WALL or mode == Mode.CEILING:
		if sprite.animation == _action and target != null:
			if _top_view:
				# It already faces Rafi: the shot leaves from the muzzle.
				_shoot(to_global(MUZZLE_TOP), _aim_dir)
			else:
				_shoot(_route_center() + _aim_dir * 30.0, _aim_dir)
		return
	var flip := Vector2(-facing, 1.0)
	if sprite.animation == &"shoot_forward":
		var muzzle := global_position + MUZZLE_FORWARD * flip
		if _aimed and target != null:
			_shoot(muzzle, (target.global_position + TARGET_TORSO - muzzle).normalized())
		else:
			_shoot(muzzle, Vector2(facing, 0.0))
	elif sprite.animation == &"shoot_diag_up":
		_shoot(global_position + MUZZLE_DIAG_UP * flip, Vector2(facing, -1.0).normalized())


func _shoot(at: Vector2, dir: Vector2) -> void:
	var shot: Bullet = BULLET_SCENE.instantiate() as Bullet
	shot.shooter = self
	shot.direction = dir
	shot.speed = bullet_speed
	shot.collision_mask = SHOT_MASK
	shot.color = Color(1.0, 0.45, 0.2)
	shot.length = 8.0
	shot.thickness = 4.0
	shot.position = at
	get_parent().add_child(shot)


## Rafi's bullets (1 each) and wrench (3) both land here.
func take_hit(_from: Node = null, damage: int = 1) -> void:
	if _dead:
		return
	health -= damage
	if health <= 0:
		_die()
	elif mode != Mode.NORMAL:
		# On a wall or ceiling it flashes and keeps going.
		_flash = 0.12
		sprite.modulate = Color(1.0, 0.55, 0.5)
	else:
		_start_action(&"hit")


func _die() -> void:
	_dead = true
	remove_from_group("enemies")
	# A wave waits only for living Crawlers.
	for group in get_groups():
		if String(group).begins_with("wave_"):
			remove_from_group(group)
	if mode != Mode.NORMAL and _top_view:
		# Dies where it is, seen from above.
		body_shape.set_deferred("disabled", true)
		_action = &"top_death"
		_play_route(&"death", true)
		return
	if mode != Mode.NORMAL:
		_leave_route()
	body_shape.set_deferred("disabled", true)
	_action = &"death"
	_play(&"death", true)


func _on_animation_finished() -> void:
	if sprite.animation == &"death" or sprite.animation == &"top_death":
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
