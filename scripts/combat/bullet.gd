class_name Bullet
extends Area2D
## A straight-flying shot. Whoever fires it sets direction, speed and what it may hit
## (collision_mask). The first thing it touches takes the hit, then it is gone.

@export var speed: float = 320.0
@export var damage: int = 1
## Seconds before an unspent shot removes itself.
@export var lifetime: float = 1.6
@export var color: Color = Color(1.0, 0.86, 0.35)
@export var length: float = 7.0
@export var thickness: float = 2.0

var direction: Vector2 = Vector2.RIGHT
## The node that fired it, so the shot never hurts its owner.
var shooter: Node = null

var _spent: bool = false


func _ready() -> void:
	rotation = direction.angle()
	body_entered.connect(_on_touch)
	area_entered.connect(_on_area_touch)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_area_touch(area: Area2D) -> void:
	# Hurtboxes are child areas of the thing that can be hit.
	_on_touch(area.get_parent())


func _on_touch(target: Node) -> void:
	if _spent or target == shooter:
		return
	_spent = true
	if target.has_method("take_hit"):
		target.take_hit(shooter, damage)
	queue_free()


func _draw() -> void:
	var half := length * 0.5
	draw_rect(Rect2(-half, -thickness * 0.5, length, thickness), color)
	draw_rect(Rect2(half - 2.0, -thickness * 0.5, 2.0, thickness), Color.WHITE)
