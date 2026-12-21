@tool
extends Node2D
## A far background layer: it scrolls slower than the street (factor below 1),
## so it feels further away. Draws a row of dark buildings; Background
## Crawlers are added as its children and move with it.

## 1 moves with the street, 0 stays fixed on screen.
@export var factor: float = 0.6
## Camera x where the layer sits exactly as placed in the editor.
@export var origin_x: float = 320.0
## Buildings as rectangles in this layer's space.
@export var buildings: Array[Rect2] = []:
	set(value):
		buildings = value
		queue_redraw()
@export var color: Color = Color(0.2, 0.23, 0.29)
@export var window_color: Color = Color(0.27, 0.31, 0.38)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		position.x = (camera.get_screen_center_position().x - origin_x) * (1.0 - factor)


func _draw() -> void:
	for rect in buildings:
		draw_rect(rect, color)
		# A grid of windows so the wall reads as a wall.
		var y := rect.position.y + 10.0
		while y < rect.end.y - 20.0:
			var x := rect.position.x + 8.0
			while x < rect.end.x - 12.0:
				draw_rect(Rect2(x, y, 6.0, 9.0), window_color)
				x += 16.0
			y += 22.0
