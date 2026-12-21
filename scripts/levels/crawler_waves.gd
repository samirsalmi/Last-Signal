extends Node2D
## Sends Crawlers at Rafi in small groups. A new group comes once the last one
## is gone. They walk in from just off screen, usually ahead of Rafi and
## sometimes from behind. After the last wave it starts over, for testing.
##
## Place this node on the ground line: Crawlers spawn at its height.

const CRAWLER_SCENE := preload("res://scenes/enemies/crawler.tscn")

## Crawlers in each wave.
@export var waves: Array[int] = [2, 3, 2, 4]
## Every nth wave comes from behind Rafi (0 for never).
@export var behind_every: int = 3
## How far from Rafi a wave appears (just past the edge of the 640 px screen).
@export var spawn_distance: float = 420.0
## Gap between Crawlers in a group as they walk in.
@export var spacing: float = 90.0
## Each Crawler further back in a group stops this much further from Rafi,
## so a group lines up instead of piling into one spot.
@export var range_step: float = 60.0
@export var max_range: float = 290.0
## Pause before each wave.
@export var wave_delay: float = 1.2

var wave_index: int = 0
var _alive: int = 0
var _timer: float = 0.0


func _ready() -> void:
	_timer = 0.6


func _process(delta: float) -> void:
	if _alive > 0 or waves.is_empty():
		return
	_timer -= delta
	if _timer <= 0.0:
		_spawn_wave()
		_timer = wave_delay


func _spawn_wave() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var count := waves[wave_index % waves.size()]
	var from_behind := behind_every > 0 and (wave_index + 1) % behind_every == 0
	var side := -1.0 if from_behind else 1.0
	if player is Rafi:
		side *= (player as Rafi).facing
	for i in count:
		var crawler: Crawler = CRAWLER_SCENE.instantiate() as Crawler
		crawler.shoot_range = minf(crawler.shoot_range + i * range_step, max_range)
		var x := player.global_position.x + side * (spawn_distance + i * spacing)
		crawler.position = Vector2(x, global_position.y)
		crawler.tree_exited.connect(_on_crawler_gone)
		get_parent().add_child.call_deferred(crawler)
		_alive += 1
	wave_index += 1


func _on_crawler_gone() -> void:
	_alive -= 1
