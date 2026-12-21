extends Node2D
## Chunks that fly out when something breaks, fall and fade. Set `area`
## (the size of what broke, its base at this node) and `colors` before adding.

@export var area: Vector2 = Vector2(36, 90)
@export var colors: Array = [Color(0.6, 0.5, 0.4)]
@export var count: int = 18
@export var lifetime: float = 0.9
@export var gravity: float = 700.0

var _chunks: Array[Dictionary] = []
var _age: float = 0.0


func _ready() -> void:
	for i in count:
		_chunks.append({
			"pos": Vector2(randf_range(-0.5, 0.5) * area.x, -randf() * area.y),
			"vel": Vector2(randf_range(-160.0, 160.0), randf_range(-260.0, -60.0)),
			"size": randf_range(3.0, 7.0),
			"color": colors[i % colors.size()],
		})


func _process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	for chunk in _chunks:
		chunk.vel.y += gravity * delta
		chunk.pos += chunk.vel * delta
		# Rest on the ground (this node's height).
		if chunk.pos.y > 0.0:
			chunk.pos.y = 0.0
			chunk.vel = Vector2(chunk.vel.x * 0.4, 0.0)
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 - _age / lifetime
	for chunk in _chunks:
		var c: Color = chunk.color
		c.a = fade
		var s: float = chunk.size
		draw_rect(Rect2(chunk.pos - Vector2(s, s) * 0.5, Vector2(s, s)), c)
	# A puff of dust at the base for the first moment.
	if _age < 0.3:
		var dust := Color(0.7, 0.65, 0.55, 0.4 * (1.0 - _age / 0.3))
		draw_circle(Vector2(0.0, -area.y * 0.3), area.x * (0.6 + _age * 3.0), dust)
