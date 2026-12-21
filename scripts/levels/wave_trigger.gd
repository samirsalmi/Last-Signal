@tool
class_name WaveTrigger
extends Area2D
## A stretch of the level that starts a wave the first time Rafi walks into
## it. The wave is every SpawnPoint under this node. Leave this node at the
## level's origin so its spawn points' positions are level positions; the
## zone is a full-height strip from zone_x, as wide as `width`.
##
## While the wave lasts the screen is locked: the camera stops scrolling and
## invisible walls at the screen's edges keep Rafi in. Crawlers pass through
## those walls. When every Crawler of the wave is dead it unlocks again.

signal triggered
signal cleared

## Physics layer (bit value) of the invisible walls; only Rafi collides with it.
const BOUNDS_LAYER := 16

@export var zone_x: float = 0.0:
	set(value):
		zone_x = value
		_rebuild()
@export var width: float = 40.0:
	set(value):
		width = value
		_rebuild()
@export var lock_screen: bool = true
## How far inside the screen's edges the invisible walls stand.
@export var bounds_margin: float = 10.0

var fired: bool = false
var locked: bool = false

var _group: StringName = &""
## Crawlers not sent yet.
var _unsent: int = 0
var _walls: Array[Node] = []
var _saved_limits: Vector2i = Vector2i.ZERO


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	_rebuild()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	var shape_node := get_node_or_null("Zone") as CollisionShape2D
	if shape_node == null:
		shape_node = CollisionShape2D.new()
		shape_node.name = "Zone"
		add_child(shape_node)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, 600.0)
	shape_node.shape = rect
	shape_node.position = Vector2(zone_x + width * 0.5, 300.0)
	queue_redraw()


## Counts a Crawler (or a far one that will become a Crawler) as part of this wave.
func add_member(node: Node) -> void:
	node.add_to_group(_group)
	_unsent -= 1


func _process(_delta: float) -> void:
	if Engine.is_editor_hint() or not locked:
		return
	if _unsent <= 0 and get_tree().get_nodes_in_group(_group).is_empty():
		_unlock()


func _on_body_entered(body: Node) -> void:
	if fired or not body.is_in_group("player"):
		return
	fired = true
	_group = StringName("wave_%d" % get_instance_id())
	var points: Array[SpawnPoint] = []
	for child in get_children():
		if child is SpawnPoint:
			points.append(child as SpawnPoint)
			_unsent += (child as SpawnPoint).count
	if lock_screen and _unsent > 0:
		_lock()
	triggered.emit()
	var level := get_tree().current_scene
	for point in points:
		point.send(level, self)


func _lock() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	locked = true
	var half := get_viewport_rect().size.x * 0.5
	var center := camera.get_screen_center_position().x
	_saved_limits = Vector2i(camera.limit_left, camera.limit_right)
	var left := maxf(center - half, camera.limit_left)
	var right := minf(center + half, camera.limit_right)
	camera.limit_left = int(left)
	camera.limit_right = int(right)
	_add_wall(left + bounds_margin, Vector2.RIGHT)
	_add_wall(right - bounds_margin, Vector2.LEFT)


func _unlock() -> void:
	locked = false
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		camera.limit_left = _saved_limits.x
		camera.limit_right = _saved_limits.y
	for wall in _walls:
		wall.queue_free()
	_walls.clear()
	cleared.emit()


## An invisible wall at x; `normal` points to the open side.
func _add_wall(x: float, normal: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.collision_layer = BOUNDS_LAYER
	wall.collision_mask = 0
	wall.position = Vector2(x, 0.0)
	var shape := CollisionShape2D.new()
	var boundary := WorldBoundaryShape2D.new()
	boundary.normal = normal
	shape.shape = boundary
	wall.add_child(shape)
	add_child.call_deferred(wall)
	_walls.append(wall)


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(zone_x, 0.0, width, 600.0), Color(1, 1, 0, 0.12))
