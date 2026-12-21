extends Area2D
## The end of the level. Shows a message when Rafi reaches it.

@export var message: String = "End of the greybox level"
@export var label_path: NodePath

var reached: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if reached or not body.is_in_group("player"):
		return
	reached = true
	var label := get_node_or_null(label_path) as Label
	if label != null:
		label.text = message
		label.visible = true
