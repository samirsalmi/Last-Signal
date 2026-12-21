@tool
extends Node2D
## Flat test ground for walking Rafi around.
##
## Draws a long strip of ground plus evenly spaced junk posts in the
## background, so you can see Rafi moving while the camera follows. The
## actual floor collision is the WorldBoundaryShape2D on the Ground node.

const GROUND_COLOR := Color(0.36, 0.29, 0.22)
const GROUND_EDGE_COLOR := Color(0.47, 0.39, 0.3)
const POST_COLOR := Color(0.27, 0.3, 0.35)

## Height of the floor surface, in world pixels. Keep it in step with Ground.
@export var ground_y: float = 300.0:
	set(value):
		ground_y = value
		queue_redraw()
@export var ground_left: float = -2000.0
@export var ground_right: float = 4000.0
@export var post_spacing: float = 96.0


func _draw() -> void:
	# Background posts, every few steps, with a taller one every fifth.
	var x := ground_left
	var i := 0
	while x <= ground_right:
		var height := 70.0 if i % 5 == 0 else 36.0
		draw_rect(Rect2(x - 3.0, ground_y - height, 6.0, height), POST_COLOR)
		x += post_spacing
		i += 1

	# The ground itself.
	var width := ground_right - ground_left
	draw_rect(Rect2(ground_left, ground_y, width, 400.0), GROUND_COLOR)
	draw_rect(Rect2(ground_left, ground_y, width, 4.0), GROUND_EDGE_COLOR)
