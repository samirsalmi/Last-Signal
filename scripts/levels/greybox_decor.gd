@tool
extends Node2D
## Simple shapes that mark places in the greybox level. They have no collision.

enum Kind { SEWER_HOLE, SIGN, PILLAR }

@export var kind: Kind = Kind.SIGN:
	set(value):
		kind = value
		queue_redraw()
## Text on a sign.
@export var text: String = "":
	set(value):
		text = value
		queue_redraw()
@export var width: float = 60.0:
	set(value):
		width = value
		queue_redraw()
## PILLAR: how tall, up from the node's position.
@export var height: float = 80.0:
	set(value):
		height = value
		queue_redraw()


func _draw() -> void:
	match kind:
		Kind.SEWER_HOLE:
			# A dark opening in the street with a grate edge.
			draw_rect(Rect2(-width * 0.5, 0.0, width, 14.0), Color(0.08, 0.07, 0.06))
			draw_rect(Rect2(-width * 0.5 - 4.0, -2.0, width + 8.0, 3.0), Color(0.3, 0.32, 0.35))
		Kind.PILLAR:
			draw_rect(Rect2(-width * 0.5, -height, width, height), Color(0.3, 0.33, 0.4))
		Kind.SIGN:
			draw_rect(Rect2(-2.0, -60.0, 4.0, 60.0), Color(0.25, 0.25, 0.28))
			draw_rect(Rect2(-width * 0.5, -78.0, width, 20.0), Color(0.85, 0.75, 0.3))
			var font := ThemeDB.fallback_font
			var at := Vector2(-width * 0.5 + 4.0, -63.0)
			draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, width - 8.0, 12, Color.BLACK)
