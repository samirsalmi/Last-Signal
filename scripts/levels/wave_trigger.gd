@tool
class_name WaveTrigger
extends Area2D
## A stretch of the level that starts a wave the first time Rafi walks into
## it. The wave is every SpawnPoint under this node. Leave this node at the
## level's origin so its spawn points' positions are level positions; the
## zone is a full-height strip from zone_x, as wide as `width`.
##
## The screen keeps scrolling: if Rafi runs on, the Crawlers chase him. To hold
## him somewhere (a checkpoint, a boss), put a Barricade in the way instead.

signal triggered

@export var zone_x: float = 0.0:
	set(value):
		zone_x = value
		_rebuild()
@export var width: float = 40.0:
	set(value):
		width = value
		_rebuild()

var fired: bool = false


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


func _on_body_entered(body: Node) -> void:
	if fired or not body.is_in_group("player"):
		return
	fired = true
	triggered.emit()
	var level := get_tree().current_scene
	for child in get_children():
		if child is SpawnPoint:
			(child as SpawnPoint).send(level)


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(zone_x, 0.0, width, 600.0), Color(1, 1, 0, 0.12))
