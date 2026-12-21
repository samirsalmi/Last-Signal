extends Control
## Right thumb stick: aims and fires. Put a finger down anywhere on the right
## half (outside the jump button) and Rafi fires full auto for as long as it
## stays down. Slide it to aim: the direction snaps to 8 ways (ahead, diagonal
## up, up, diagonal down, down and back again), which also turns Rafi around.
## A finger that hasn't moved fires the way Rafi already faces.
##
## It presses the shoot, aim_stick and aim_left / aim_right / aim_up /
## aim_down actions, so the character script reads it like a keyboard.

const AIM_ACTIONS := [&"aim_left", &"aim_right", &"aim_up", &"aim_down"]

@export var radius: float = 40.0
## Fraction of the radius the finger has to move before it aims.
@export_range(0.0, 0.9) var dead_zone: float = 0.3
## Where a faint resting stick is drawn as a hint, from the bottom-right corner.
@export var hint_from_corner: Vector2 = Vector2(150, 100)
## A circle (centre from the bottom-right corner, and radius) left to the jump button.
@export var keep_clear_from_corner: Vector2 = Vector2(56, 56)
@export var keep_clear_radius: float = 44.0

var _touch_index: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(queue_redraw)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1 and _can_start(touch.position):
			_touch_index = touch.index
			_origin = touch.position
			_knob = touch.position
			Input.action_press(&"aim_stick")
			Input.action_press(&"shoot")
			_apply_aim()
			get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _touch_index:
			_release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			_knob = _origin + (drag.position - _origin).limit_length(radius)
			_apply_aim()
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _touch_index != -1:
			_release()


func _can_start(at: Vector2) -> bool:
	var size := get_viewport_rect().size
	var clear_center := size - keep_clear_from_corner
	return at.x >= size.x * 0.5 and at.distance_to(clear_center) > keep_clear_radius


## Snaps the stick to one of 8 directions and holds the matching aim actions.
func _apply_aim() -> void:
	for action in AIM_ACTIONS:
		Input.action_release(action)
	var offset := _knob - _origin
	if offset.length() >= radius * dead_zone:
		var sector := wrapi(roundi(offset.angle() / (PI / 4.0)), 0, 8)
		var dir: Vector2i = [
			Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1),
			Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
		][sector]
		if dir.x > 0:
			Input.action_press(&"aim_right")
		elif dir.x < 0:
			Input.action_press(&"aim_left")
		if dir.y < 0:
			Input.action_press(&"aim_up")
		elif dir.y > 0:
			Input.action_press(&"aim_down")
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	for action in AIM_ACTIONS:
		Input.action_release(action)
	Input.action_release(&"aim_stick")
	Input.action_release(&"shoot")
	queue_redraw()


func _draw() -> void:
	if _touch_index == -1:
		var hint := get_viewport_rect().size - hint_from_corner
		draw_circle(hint, radius, Color(1, 0.6, 0.4, 0.08))
		draw_circle(hint, radius * 0.4, Color(1, 0.6, 0.4, 0.18))
		return
	draw_circle(_origin, radius, Color(1, 0.6, 0.4, 0.15))
	draw_arc(_origin, radius, 0.0, TAU, 32, Color(1, 0.6, 0.4, 0.4), 2.0)
	draw_circle(_knob, radius * 0.4, Color(1, 0.6, 0.4, 0.5))
