@tool
class_name SpawnPoint
extends Marker2D
## Where Crawlers come from, and how. Put spawn points under a WaveTrigger:
## when Rafi reaches the trigger, each of its spawn points sends its Crawlers.
## Drag the marker to move it; the kind sets how they arrive.

enum Kind {
	WALK,  ## Appears here on its feet and walks toward Rafi (a street, a roof).
	FALL,  ## Appears here in the air and drops.
	SEWER,  ## Climbs up out of the ground here; the marker sits on the street.
	WALL,  ## Walks head first down a wall whose face is at the marker's x.
	CEILING,  ## Hangs under a ceiling at the marker's y, crawls toward Rafi, drops.
	BACKGROUND,  ## Climbs a far background wall, then leaps into the street.
}

const CRAWLER_SCENE := preload("res://scenes/enemies/crawler.tscn")
const BACKGROUND_SCENE := preload("res://scenes/enemies/background_crawler.tscn")

@export var kind: Kind = Kind.WALK:
	set(value):
		kind = value
		queue_redraw()
## Crawlers sent from here, one after another.
@export var count: int = 1
## Seconds after the trigger before the first one.
@export var delay: float = 0.0
## Seconds between one and the next.
@export var interval: float = 1.2
## WALL: 1 when the wall is to the right of the Crawler, -1 to the left.
@export var wall_side: int = 1
## WALL: where the wall ends and it steps off. CEILING: unused.
@export var end_y: float = 300.0
## Each Crawler after the first appears this much further along x, so a group
## doesn't arrive on one spot (negative to go left).
@export var spread: float = 0.0
## CEILING: the stretch of ceiling it may crawl along.
@export var ceiling_min_x: float = 0.0
@export var ceiling_max_x: float = 0.0


## Sends this point's Crawlers. Each one is handed to `wave` (its WaveTrigger),
## which keeps the screen locked until they are all dead.
func send(level: Node, wave: WaveTrigger = null) -> void:
	for i in count:
		var wait := delay if i == 0 else interval
		if wait > 0.0:
			await get_tree().create_timer(wait).timeout
		if not is_inside_tree():
			return
		var node := _spawn_one(level, global_position + Vector2(i * spread, 0.0))
		if wave != null:
			wave.add_member(node)


func _spawn_one(level: Node, at: Vector2) -> Node:
	if kind == Kind.BACKGROUND:
		var layer := get_tree().get_first_node_in_group("background_layer") as Node2D
		var far := BACKGROUND_SCENE.instantiate() as Node2D
		if layer != null:
			layer.add_child(far)
		else:
			level.add_child(far)
		far.global_position = at
		return far
	var crawler := CRAWLER_SCENE.instantiate() as Crawler
	level.add_child(crawler)
	crawler.global_position = at
	match kind:
		Kind.SEWER:
			crawler.emerge_from(at.y)
		Kind.WALL:
			crawler.climb_down_wall(at.x, wall_side, end_y)
		Kind.CEILING:
			crawler.crawl_ceiling(at.y, ceiling_min_x, ceiling_max_x)
	return crawler


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var colors := [
		Color.ORANGE, Color.SKY_BLUE, Color.SADDLE_BROWN, Color.VIOLET, Color.TOMATO, Color.SLATE_GRAY
	]
	draw_circle(Vector2.ZERO, 8.0, colors[kind])
	draw_string(ThemeDB.fallback_font, Vector2(10, -6), Kind.keys()[kind] + " x%d" % count)
