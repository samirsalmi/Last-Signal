class_name Rafi
extends CharacterBody2D
## Rafi "Wrench", the playable junkyard mechanic, drawn as frame-by-frame sprites.
##
## Every frame is centred on Rafi with his feet (or belly, when prone) at the
## node's origin: upright poses on a 120x76 canvas, prone ones on 160x76, so
## animations can switch without the sprite jumping. Facing left is a
## horizontal flip.

const BULLET_SCENE := preload("res://scenes/combat/bullet.tscn")
## Each shooting animation: where the bullet leaves the gun (read off the flash
## in the art, relative to the feet, facing right), which way it flies, and the
## frame with the muzzle flash, when the bullet leaves.
const SHOTS := {
	&"shoot_forward": [Vector2(29.0, -47.0), Vector2(1.0, 0.0), 1],
	&"shoot_diag_up": [Vector2(25.0, -57.0), Vector2(1.0, -1.0), 0],
	&"shoot_up": [Vector2(13.0, -65.0), Vector2(0.0, -1.0), 1],
	&"air_shoot_diag_down": [Vector2(17.0, -21.0), Vector2(1.0, 0.7), 1],
	&"air_shoot_down": [Vector2(9.0, -6.0), Vector2(0.0, 1.0), 1],
	&"prone_shoot": [Vector2(35.0, -12.0), Vector2(1.0, 0.0), 1],
}
## Running while firing: these loop in step with the run (all rows share the
## same 12-frame legs, frame for frame), and fire on every other frame (the ones with a
## muzzle flash). Muzzle and direction as above.
const RUN_SHOTS := {
	&"run_shoot_forward": [Vector2(29.5, -47.0), Vector2(1.0, 0.0)],
	&"run_shoot_diag_up": [Vector2(25.0, -58.0), Vector2(1.0, -1.0)],
	&"run_shoot_up": [Vector2(20.0, -57.0), Vector2(0.25, -1.0)],
	&"run_shoot_diag_down": [Vector2(17.5, -24.0), Vector2(1.0, 0.55)],
}
## Actions that keep Rafi still while they play.
const PLANTED := [&"shoot_forward", &"shoot_diag_up", &"shoot_up", &"melee", &"hit",
	&"prone_shoot", &"go_prone", &"get_up"]

## Physics layers (bit values): world 1, enemies 4.
const SHOT_MASK := 1 | 4

@export var run_speed: float = 130.0
## Crawling speed while prone.
@export var crawl_speed: float = 45.0
@export var jump_velocity: float = -380.0
@export var gravity: float = 1150.0
## How long the landing frame shows after touching down.
@export var land_time: float = 0.14
## Vertical speed (px/s) under which the jump counts as at its peak.
@export var peak_band: float = 110.0
## The melee frame where the wrench connects (0-based).
@export var melee_impact_frame: int = 3
## A wrench hit counts as this many bullets.
@export var melee_damage: int = 3
@export var bullet_speed: float = 420.0
## Seconds a shot flies: just past the edge of the screen, so nothing off
## screen gets hit.
@export var bullet_lifetime: float = 0.8
## Seconds between shots while fire is held.
@export var fire_interval: float = 0.14
## After being hit, enemy shots pass through for this long.
@export var invulnerable_time: float = 0.8

var facing: int = 1

## A one-shot animation that has the stage until it finishes ("" when none).
var _action: StringName = &""
var _land_timer: float = 0.0
var _was_on_floor: bool = true
var _invulnerable: float = 0.0
var _fire_cooldown: float = 0.0
## Lying flat: holding the left stick down (or the down key) on the ground.
var _prone: bool = false
var _switching_rows: bool = false
var _stand_size: Vector2
var _stand_position: Vector2

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
## Reach of the wrench, in front of Rafi. Mirrors with the facing.
@onready var melee_range: Area2D = $MeleeRange
@onready var body_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	# Own copy of the shape, so lying down doesn't change other Rafis.
	body_shape.shape = body_shape.shape.duplicate()
	_stand_size = (body_shape.shape as RectangleShape2D).size
	_stand_position = body_shape.position


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	_invulnerable = maxf(_invulnerable - delta, 0.0)
	_fire_cooldown = maxf(_fire_cooldown - delta, 0.0)
	# Blink while enemy shots can't land.
	sprite.visible = _invulnerable <= 0.0 or int(_invulnerable * 20.0) % 2 == 0
	if not on_floor:
		velocity.y += gravity * delta

	var direction := Input.get_axis("move_left", "move_right")
	# The right stick (aim_stick) turns Rafi the way it aims, even against the
	# way he runs; otherwise he faces where he runs.
	var aim_side := Input.get_axis("aim_left", "aim_right")
	if Input.is_action_pressed("aim_stick") and not is_zero_approx(aim_side):
		_set_facing(1 if aim_side > 0.0 else -1)
	elif not is_zero_approx(direction):
		_set_facing(1 if direction > 0.0 else -1)

	_update_prone(on_floor)

	# Running cuts a standing shot short, so he can run and gun.
	if on_floor and not _prone and not is_zero_approx(direction) and _action in SHOTS:
		_action = &""

	# A jump can cut a ground shot short, so holding fire never pins Rafi down.
	var can_jump := _action == &"" or (_action in SHOTS and on_floor)
	if _prone and _action in [&"", &"prone_shoot"]:
		can_jump = true
	if Input.is_action_just_pressed("jump") and on_floor and can_jump:
		_set_prone(false)
		velocity.y = jump_velocity
		_action = &""
		_play(&"jump_rise", true)

	# Holding fire (or the right stick) keeps shooting.
	if Input.is_action_pressed("shoot") and _fire_cooldown <= 0.0:
		_fire(on_floor, not is_zero_approx(direction))

	# Plant the feet while firing, swinging or reeling on the ground (no separate upper body yet).
	var busy_on_ground := on_floor and _action in PLANTED
	var speed := crawl_speed if _prone else run_speed
	velocity.x = 0.0 if busy_on_ground else direction * speed

	move_and_slide()
	on_floor = is_on_floor()

	if on_floor and not _was_on_floor:
		_land_timer = land_time
		if String(_action).begins_with("air_"):
			_action = &""
	_was_on_floor = on_floor
	_land_timer = maxf(_land_timer - delta, 0.0)

	_update_animation(on_floor, direction)


## Holding down on the ground drops Rafi flat; letting go stands him up.
## Getting down and up play their own short animations.
func _update_prone(on_floor: bool) -> void:
	var want := on_floor and Input.is_action_pressed("prone")
	if want and not _prone and _action in [&"", &"shoot_forward", &"shoot_diag_up", &"shoot_up"]:
		_set_prone(true)
		_start_action(&"go_prone")
	elif not want and _prone and _action in [&"", &"prone_shoot"]:
		_set_prone(false)
		if on_floor:
			_start_action(&"get_up")


## Lying flat makes Rafi a low target: his body box shrinks to a strip along
## the ground.
func _set_prone(value: bool) -> void:
	if _prone == value:
		return
	_prone = value
	var rect := body_shape.shape as RectangleShape2D
	if _prone:
		rect.size = Vector2(_stand_size.y * 0.7, 16.0)
		body_shape.position = Vector2(0.0, -8.0)
	else:
		rect.size = _stand_size
		body_shape.position = _stand_position


func _update_animation(on_floor: bool, direction: float) -> void:
	if _action != &"":
		return
	if _prone:
		# Crawl while moving; otherwise hold still on the crawl's first frame.
		_play(&"prone_crawl")
		if is_zero_approx(direction):
			sprite.pause()
			sprite.frame = 0
		elif not sprite.is_playing():
			sprite.play()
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
		_play_run(_run_shot() if Input.is_action_pressed("shoot") else &"run")
	else:
		_play(&"idle")


## Which run-and-shoot row matches the aim: diagonally up, up (the stick
## pointing straight up), diagonally down, or ahead. With keys, up while
## running aims diagonally up.
func _run_shot() -> StringName:
	var aim := Input.get_axis("aim_up", "aim_down")
	if aim < -0.5:
		var stick := Input.is_action_pressed("aim_stick")
		if stick and is_zero_approx(Input.get_axis("aim_left", "aim_right")):
			return &"run_shoot_up"
		return &"run_shoot_diag_up"
	if aim > 0.5:
		return &"run_shoot_diag_down"
	return &"run_shoot_forward"


## Switches between the run and the run-and-shoot rows without the legs
## skipping: every row is drawn with the same legs on the same frames, so the
## new row carries on from the same frame.
func _play_run(anim: StringName) -> void:
	if sprite.animation == anim:
		return
	var in_stride := sprite.animation == &"run" or sprite.animation in RUN_SHOTS
	var frame := sprite.frame
	var progress := sprite.frame_progress
	# Switching rows isn't a new muzzle flash: don't fire on the way.
	_switching_rows = true
	sprite.play(anim)
	if in_stride:
		sprite.set_frame_and_progress(frame, progress)
	_switching_rows = false
	if not in_stride and anim in RUN_SHOTS:
		# Starting to run while already firing: the first shot goes at once.
		_on_frame_changed()


## Fire button: a quick wrench hit when an enemy is within reach in front,
## otherwise a shot aimed with up/down (the left thumb stick on a phone).
## Melee never has its own button.
##
## With the right stick the shot goes the way it points: ahead, diagonally up,
## up, and in the air diagonally down or down. With keys, up aims up (diagonally
## while running) and down aims down in the air; otherwise the shot goes ahead
## on the ground and diagonally down in the air.
##
## Standing still, Rafi plays the matching shooting frames. Running on the
## ground, the run-and-shoot frames take over and fire on their muzzle-flash
## frames (see _update_animation), so here only the wrench can cut in.
func _fire(on_floor: bool, moving: bool) -> void:
	if _action in [&"melee", &"hit", &"go_prone", &"get_up"]:
		return
	_fire_cooldown = fire_interval
	if _prone:
		# Lying flat, Rafi can only fire ahead, whichever way the stick points.
		_start_action(&"prone_shoot")
		return
	var shot := _pick_shot(on_floor, moving)
	if shot == &"melee":
		_start_action(&"melee")
	elif on_floor and moving:
		return
	else:
		# Every shot shows the gun firing. In the air there are only downward
		# shooting frames, so ahead and upward shots borrow the standing ones.
		# _start_action fires at once when the flash is on the first frame.
		_start_action(shot)


func _pick_shot(on_floor: bool, moving: bool) -> StringName:
	var aim := Input.get_axis("aim_up", "aim_down")
	var stick := Input.is_action_pressed("aim_stick")
	var aim_side := not is_zero_approx(Input.get_axis("aim_left", "aim_right"))
	# A diagonal: the stick points to the side, or (keys) Rafi runs while aiming.
	var diagonal := aim_side if stick else moving
	if aim < -0.5:
		return &"shoot_diag_up" if diagonal else &"shoot_up"
	if on_floor:
		return &"melee" if not _enemies_in_reach().is_empty() else &"shoot_forward"
	if aim > 0.5:
		return &"air_shoot_diag_down" if diagonal else &"air_shoot_down"
	# Straight ahead in the air when the stick says so; keys default to diagonal down.
	return &"shoot_forward" if stick and aim_side else &"air_shoot_diag_down"


func _set_facing(side: int) -> void:
	facing = side
	sprite.flip_h = facing < 0
	melee_range.scale.x = facing


func _enemies_in_reach() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for body in melee_range.get_overlapping_bodies():
		# Barricades and the like take the wrench too.
		if body.is_in_group("enemies") or body.is_in_group("breakable"):
			found.append(body)
	for area in melee_range.get_overlapping_areas():
		if area.is_in_group("enemies"):
			found.append(area)
	return found


func _on_frame_changed() -> void:
	if sprite.animation == &"melee" and sprite.frame == melee_impact_frame:
		for enemy in _enemies_in_reach():
			if enemy.has_method("take_hit"):
				enemy.take_hit(self, melee_damage)
	elif sprite.animation in SHOTS and sprite.frame == SHOTS[sprite.animation][2] and sprite.frame > 0:
		_shoot_now(sprite.animation)
	elif sprite.animation in RUN_SHOTS and sprite.frame % 2 == 0 and not _switching_rows:
		if Input.is_action_pressed("shoot"):
			var run_shot: Array = RUN_SHOTS[sprite.animation]
			var side := Vector2(facing, 1.0)
			_shoot(run_shot[0] * side, (run_shot[1] * side).normalized())


## Sends one shot of the given kind from the gun, the way Rafi faces.
func _shoot_now(kind: StringName) -> void:
	var shot: Array = SHOTS[kind]
	var side := Vector2(facing, 1.0)
	_shoot(shot[0] * side, (shot[1] * side).normalized())


func _shoot(muzzle: Vector2, dir: Vector2) -> void:
	var shot: Bullet = BULLET_SCENE.instantiate() as Bullet
	shot.shooter = self
	shot.direction = dir
	shot.speed = bullet_speed
	shot.lifetime = bullet_lifetime
	shot.collision_mask = SHOT_MASK
	shot.position = global_position + muzzle
	get_parent().add_child(shot)


## Enemy shots land here. Rafi reels for a moment; there are no lives yet.
func take_hit(_from: Node = null, _damage: int = 1) -> void:
	if _invulnerable > 0.0:
		return
	_invulnerable = invulnerable_time
	# Flat on the ground he only blinks; standing, he reels.
	if not _prone:
		_start_action(&"hit")


func _start_action(anim: StringName) -> void:
	_action = anim
	_play(anim, true)
	if anim in SHOTS and SHOTS[anim][2] == 0:
		_shoot_now(anim)


func _play(anim: StringName, restart: bool = false) -> void:
	if sprite.animation != anim or restart:
		sprite.play(anim)
		if restart:
			sprite.set_frame_and_progress(0, 0.0)


func _on_animation_finished() -> void:
	if sprite.animation == _action:
		_action = &""
