extends Node2D
## Level 1, greybox: plain blocks to test the layout and the waves before any
## art is made. The pieces are separate nodes so they are easy to move:
##
## - Blocks (GreyBlock): ground, the building and the end wall.
## - Waves (WaveTrigger): each starts the first time Rafi walks into its zone,
##   sends the Crawlers of every SpawnPoint under it and locks the screen until
##   they are all dead.
## - BackgroundLayer: far buildings that scroll slower, with Crawlers on them.
## - Exit: the end of the level.

@onready var message: Label = $Hud/Message
@onready var go_sign: Label = $Hud/Go


func _ready() -> void:
	message.visible = false
	go_sign.visible = false
	for wave in $Waves.get_children():
		if wave is WaveTrigger:
			(wave as WaveTrigger).cleared.connect(_on_wave_cleared)


## The screen scrolls again: flash "GO" for a moment.
func _on_wave_cleared() -> void:
	var blink := create_tween()
	for i in 4:
		blink.tween_callback(go_sign.show)
		blink.tween_interval(0.3)
		blink.tween_callback(go_sign.hide)
		blink.tween_interval(0.2)
