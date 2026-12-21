extends Node2D
## Level 1, greybox: plain blocks to test the layout and the waves before any
## art is made. The pieces are separate nodes so they are easy to move:
##
## - Blocks (GreyBlock): ground, the building and the end wall.
## - Waves (WaveTrigger): each starts the first time Rafi walks into its zone
##   and sends the Crawlers of every SpawnPoint under it. The screen keeps
##   scrolling; Crawlers Rafi runs past chase him.
## - Barricades: checkpoints that hold Rafi until he shoots them down.
## - BackgroundLayer: far buildings that scroll slower, with Crawlers on them.
## - Exit: the end of the level.

@onready var message: Label = $Hud/Message


func _ready() -> void:
	message.visible = false
