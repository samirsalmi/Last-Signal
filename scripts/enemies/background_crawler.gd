class_name BackgroundCrawler
extends Node2D
## A Crawler far away on a background building: smaller, darker, and moving
## with the background layer. It climbs down the wall for a while, then leaps
## toward the camera and lands in the street, where it becomes a real Crawler.
## It can't be hit until it lands. Uses the top-view walk (top_walk) when the
## SpriteFrames has it, otherwise the side view turned head down.

const CRAWLER_SCENE := preload("res://scenes/enemies/crawler.tscn")

## How small and dark it looks while far away.
@export var far_scale: float = 0.5
@export var far_tint: Color = Color(0.45, 0.5, 0.6)
## Seconds on the wall before it leaps.
@export var climb_time: float = 1.6
@export var climb_speed: float = 30.0
@export var leap_time: float = 0.7
@export var leap_height: float = 90.0
## How far in front of Rafi it lands.
@export var land_offset: float = 150.0
## The street's height, where it lands.
@export var ground_y: float = 300.0

var _climbing: float = 0.0
var _leaping: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	scale = Vector2.ONE * far_scale
	modulate = far_tint
	# Head down on the far wall, which faces the camera.
	if sprite.sprite_frames.has_animation(&"top_walk"):
		sprite.offset = Vector2.ZERO
		rotation = PI
		sprite.play(&"top_walk")
	else:
		rotation = PI / 2.0
		sprite.flip_h = true
		sprite.play(&"walk")
	_climbing = climb_time


func _process(delta: float) -> void:
	if _leaping:
		return
	position.y += climb_speed * delta
	_climbing -= delta
	if _climbing <= 0.0:
		_leap()


func _leap() -> void:
	_leaping = true
	# Jumping toward the camera it turns to the side view it lands in.
	sprite.play(&"walk")
	var street := get_tree().current_scene
	# Same spot on screen, now in the play layer.
	reparent(street)
	z_index = 1
	var start := global_position
	var end := Vector2(start.x, ground_y)
	var target := get_tree().get_first_node_in_group("player") as Node2D
	if target != null:
		var side := signf(start.x - target.global_position.x)
		if side == 0.0:
			side = 1.0
		end.x = target.global_position.x + side * land_offset
	var tween := create_tween().set_parallel()
	tween.tween_method(_leap_step.bind(start, end), 0.0, 1.0, leap_time)
	tween.tween_property(self, "scale", Vector2.ONE, leap_time)
	tween.tween_property(self, "modulate", Color.WHITE, leap_time)
	tween.tween_property(self, "rotation", 0.0, leap_time * 0.5)
	tween.tween_property(sprite, "offset", Vector2(0.0, -44.0), leap_time * 0.5)
	tween.chain().tween_callback(_land.bind(end))


func _leap_step(t: float, start: Vector2, end: Vector2) -> void:
	global_position = start.lerp(end, t) + Vector2(0.0, -sin(PI * t) * leap_height)


func _land(spot: Vector2) -> void:
	var crawler := CRAWLER_SCENE.instantiate() as Crawler
	crawler.position = spot
	# It still belongs to the wave that sent it.
	for group in get_groups():
		if String(group).begins_with("wave_"):
			crawler.add_to_group(group)
	get_parent().add_child(crawler)
	queue_free()
