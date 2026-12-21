@tool
extends StaticBody2D
## A solid greybox block: ground, a building, a wall. The node's position is
## the block's top-left corner; set its size here and the collision follows.

@export var size: Vector2 = Vector2(100, 100):
	set(value):
		size = value
		_rebuild()
@export var color: Color = Color(0.36, 0.29, 0.22):
	set(value):
		color = value
		queue_redraw()
@export var edge_color: Color = Color(0.47, 0.39, 0.3):
	set(value):
		edge_color = value
		queue_redraw()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = CollisionShape2D.new()
		shape_node.name = "CollisionShape2D"
		add_child(shape_node)
	var rect := RectangleShape2D.new()
	rect.size = size
	shape_node.shape = rect
	shape_node.position = size * 0.5
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), color)
	draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, 3.0)), edge_color)
	draw_rect(Rect2(Vector2.ZERO, size), edge_color.darkened(0.4), false, 1.0)
