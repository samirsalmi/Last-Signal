extends Node2D
## Level 1, greybox: plain blocks to test the layout and the waves before any
## art is made. The pieces are separate nodes so they are easy to move:
##
## - Blocks (GreyBlock): ground, the building and the end wall.
## - Waves (WaveTrigger): each starts the first time Rafi walks into its zone
##   and sends the Crawlers of every SpawnPoint under it.
## - BackgroundLayer: far buildings that scroll slower, with Crawlers on them.
## - Exit: the end of the level.

@onready var message: Label = $Hud/Message


func _ready() -> void:
	message.visible = false
	for wave in $Waves.get_children():
		if wave is WaveTrigger:
			(wave as WaveTrigger).triggered.connect(_on_wave.bind(wave.name))


func _on_wave(wave_name: StringName) -> void:
	print("Wave started: ", wave_name)
