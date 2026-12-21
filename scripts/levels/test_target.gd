extends StaticBody2D
## Placeholder enemy for testing melee: a crate that flashes and shakes when hit.
##
## Anything in the "enemies" group that Rafi's MeleeRange touches makes the
## fire button swing the wrench instead of shooting.

@export var size: Vector2 = Vector2(28, 40)
@export var color: Color = Color(0.55, 0.36, 0.22)

var hits: int = 0
var _flash: float = 0.0


func take_hit(_from: Node) -> void:
	hits += 1
	_flash = 0.15
	queue_redraw()


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	var shake := Vector2.ZERO
	if _flash > 0.0:
		shake.x = 2.0 if int(_flash * 60.0) % 2 == 0 else -2.0
	var rect := Rect2(Vector2(-size.x / 2.0, -size.y) + shake, size)
	draw_rect(rect, color.lerp(Color.WHITE, 0.75) if _flash > 0.0 else color)
	draw_rect(rect, Color(0.12, 0.08, 0.05), false, 2.0)
	draw_line(rect.position, rect.end, Color(0.12, 0.08, 0.05), 2.0)
