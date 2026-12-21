extends Control
## A round on-screen button that holds an input action while a finger is on
## it, so Rafi's script reads touch and keyboard the same way. Several can be
## pressed at once (fire while jumping).

@export var action: StringName = &"shoot"
@export var label: String = "FIRE"
## Centre and size, in screen pixels (the game draws at 640x360).
@export var center: Vector2 = Vector2(575, 290)
@export var radius: float = 36.0
## Touches a little outside the drawn circle still count.
@export var slack: float = 10.0

var _touch_index: int = -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1 and _inside(touch.position):
			_touch_index = touch.index
			Input.action_press(action)
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _touch_index:
			_release()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		# Sliding off the button lets go of it.
		if drag.index == _touch_index and not _inside(drag.position):
			_release()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _touch_index != -1:
			_release()


func _inside(screen_position: Vector2) -> bool:
	return screen_position.distance_to(center) <= radius + slack


func _release() -> void:
	_touch_index = -1
	Input.action_release(action)
	queue_redraw()


func _draw() -> void:
	var pressed := _touch_index != -1
	draw_circle(center, radius, Color(1, 1, 1, 0.3 if pressed else 0.14))
	draw_arc(center, radius, 0.0, TAU, 40, Color(1, 1, 1, 0.45), 2.0)
	var font := ThemeDB.fallback_font
	var size := 12
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := center + Vector2(-width * 0.5, size * 0.35)
	draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 1, 1, 0.8))
