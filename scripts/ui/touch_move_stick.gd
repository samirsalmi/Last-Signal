extends Control
## Floating thumb stick for walking and aiming, on the left half of the screen.
##
## Put a finger down anywhere on the left half and slide it left or right to
## run; push it up or down to aim while firing (up, diagonally up, and down in
## the air). The stick presses the move_left / move_right and aim_up / aim_down
## actions, so the character script reads touch and keyboard the same way. The
## right half is kept free for the jump and fire buttons.

## How far the knob can travel from where the finger first landed, in pixels.
@export var radius: float = 40.0
## Fraction of the radius the finger has to move before Rafi starts walking.
@export_range(0.0, 0.9) var dead_zone: float = 0.2
## Fraction of the radius the finger has to move up or down to aim.
@export_range(0.0, 0.9) var aim_zone: float = 0.45
## Where a faint resting stick is drawn as a hint while nobody touches it.
@export var hint_position: Vector2 = Vector2(80, 290)

var _touch_index: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO


func _ready() -> void:
	# Let touches pass through to anything else; this control only listens.
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1 and _is_left_half(touch.position):
			_touch_index = touch.index
			_origin = touch.position
			_knob = touch.position
			_apply_axis()
			get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == _touch_index:
			_touch_index = -1
			_release_actions()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			_knob = _origin + (drag.position - _origin).limit_length(radius)
			_apply_axis()
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# Don't leave Rafi walking if the app loses focus mid-touch.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _touch_index != -1:
			_touch_index = -1
			_release_actions()


func _is_left_half(screen_position: Vector2) -> bool:
	return screen_position.x < get_viewport_rect().size.x * 0.5


func _apply_axis() -> void:
	var vertical := (_knob.y - _origin.y) / radius
	if vertical < -aim_zone:
		Input.action_release("aim_down")
		Input.action_press("aim_up")
	elif vertical > aim_zone:
		Input.action_release("aim_up")
		Input.action_press("aim_down")
	else:
		Input.action_release("aim_up")
		Input.action_release("aim_down")
	var axis := (_knob.x - _origin.x) / radius
	if absf(axis) < dead_zone:
		Input.action_release("move_left")
		Input.action_release("move_right")
	elif axis > 0.0:
		Input.action_release("move_left")
		Input.action_press("move_right", absf(axis))
	else:
		Input.action_release("move_right")
		Input.action_press("move_left", absf(axis))
	queue_redraw()


func _release_actions() -> void:
	_knob = _origin
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("aim_up")
	Input.action_release("aim_down")
	queue_redraw()


func _draw() -> void:
	if _touch_index == -1:
		draw_circle(hint_position, radius, Color(1, 1, 1, 0.08))
		draw_circle(hint_position, radius * 0.4, Color(1, 1, 1, 0.15))
		return
	draw_circle(_origin, radius, Color(1, 1, 1, 0.15))
	draw_arc(_origin, radius, 0.0, TAU, 32, Color(1, 1, 1, 0.35), 2.0)
	draw_circle(_knob, radius * 0.4, Color(1, 1, 1, 0.45))
