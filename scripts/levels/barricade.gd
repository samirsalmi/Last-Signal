@tool
class_name Barricade
extends StaticBody2D
## A barricade across the street: sandbags with scrap plates on top. It holds
## Rafi back (at a checkpoint, before a boss) until he breaks it. His bullets
## and his wrench wear it down; enemy shots don't. Placeholder drawing for now.
##
## The node's position is the middle of its base, on the ground.

signal destroyed

const DEBRIS_SCRIPT := preload("res://scripts/levels/debris_burst.gd")

@export var size: Vector2 = Vector2(36, 84):
	set(value):
		size = value
		_rebuild()
@export var max_health: int = 20
@export var bag_color: Color = Color(0.62, 0.55, 0.4)
@export var plate_color: Color = Color(0.4, 0.42, 0.45)

var health: int = 20
var _flash: float = 0.0
var _shake: float = 0.0


func _ready() -> void:
	health = max_health
	# World (blocks Rafi, Crawlers and shots) and enemies (so the wrench reaches it).
	collision_layer = 1 | 4
	collision_mask = 0
	add_to_group("breakable")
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
	shape_node.position = Vector2(0.0, -size.y * 0.5)
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _flash > 0.0 or _shake > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		_shake = maxf(_shake - delta, 0.0)
		queue_redraw()


## Only Rafi's bullets and wrench count.
func take_hit(from: Node = null, damage: int = 1) -> void:
	if health <= 0 or from == null or not from.is_in_group("player"):
		return
	health -= damage
	_flash = 0.06
	_shake = 0.12
	queue_redraw()
	if health <= 0:
		_break()


func _break() -> void:
	var burst := Node2D.new()
	burst.set_script(DEBRIS_SCRIPT)
	burst.set("area", size)
	burst.set("colors", [bag_color, bag_color.darkened(0.3), plate_color])
	burst.position = position
	get_parent().add_child(burst)
	destroyed.emit()
	queue_free()


func _draw() -> void:
	var jitter := 0.0
	if _shake > 0.0:
		jitter = 1.5 if int(_shake * 60.0) % 2 == 0 else -1.5
	var damage := 1.0 - float(health) / float(max_health)
	var left := -size.x * 0.5 + jitter
	# Rows of sandbags, offset like brickwork; the top rows go first as it takes damage.
	var rows := int(size.y / 14.0)
	var rows_left := rows - int(damage * rows * 0.5)
	for r in rows_left:
		var y := -14.0 * (r + 1)
		var offset := 0.0 if r % 2 == 0 else 6.0
		var x := left - offset
		while x < left + size.x:
			var bag := Rect2(maxf(x, left), y, minf(14.0, left + size.x - maxf(x, left)), 13.0)
			draw_rect(bag, bag_color.darkened(0.15 * float(r % 2)))
			draw_rect(bag, bag_color.darkened(0.5), false, 1.0)
			x += 14.0
	# Scrap plates propped on the front.
	var plate_top := -14.0 * rows_left + 4.0
	draw_rect(Rect2(left + 3.0, plate_top, size.x * 0.45, 30.0), plate_color)
	var plate := Rect2(left + size.x * 0.5, plate_top + 10.0, size.x * 0.4, 24.0)
	draw_rect(plate, plate_color.darkened(0.2))
	# Cracks spread as it wears down.
	var cracks := int(damage * 6.0)
	for i in cracks:
		var cx := left + 6.0 + fmod(i * 11.0, maxf(size.x - 12.0, 1.0))
		var cy := -10.0 - fmod(i * 23.0, maxf(14.0 * rows_left - 14.0, 1.0))
		draw_line(Vector2(cx, cy), Vector2(cx + 5.0, cy - 7.0), Color(0.15, 0.12, 0.1), 1.0)
		draw_line(Vector2(cx + 5.0, cy - 7.0), Vector2(cx + 2.0, cy - 12.0), Color(0.15, 0.12, 0.1), 1.0)
	if _flash > 0.0:
		draw_rect(Rect2(left, -14.0 * rows_left, size.x, 14.0 * rows_left), Color(1, 1, 1, 0.6))
