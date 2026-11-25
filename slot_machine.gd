extends Node2D

@onready var reels = [$Sprite2D, $Sprite2D2, $Sprite2D3] 
@onready var spin_timer = $SpinTimer

var is_spinning = false
var current_reel_to_stop = 0

var symbol_textures = [
	preload("res://assests/art/card.png"), 
	preload("res://assests/art/enemy_chip.png"), 
	preload("res://assests/art/player.png"), 

]

func _ready():
	visible = false
	
	# THE MAGIC FIX: Make the timer ignore the slow motion!
	spin_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	spin_timer.wait_time = 0.05 # Make it change images 20 times a second
	spin_timer.timeout.connect(_on_spin_timer_timeout)

func start_spin():
	visible = true
	is_spinning = true
	current_reel_to_stop = 0
	
	# Slow down the game
	Engine.time_scale = 0.2 
	spin_timer.start()

func _on_spin_timer_timeout():
	# Change the image of every reel that hasn't been stopped yet
	for i in range(current_reel_to_stop, 3):
		reels[i].texture = symbol_textures.pick_random()

func _unhandled_input(event):
	if is_spinning and event.is_action_pressed("spin"):
		# Lock in the current image of the active reel
		current_reel_to_stop += 1
		
		# If all 3 are locked in, finish the spin
		if current_reel_to_stop >= 3:
			finish_spin()
		
		get_viewport().set_input_as_handled()

func finish_spin():
	is_spinning = false
	spin_timer.stop()
	
	# Return time to normal
	Engine.time_scale = 1.0 
	
	# Wait a moment so the player can see the result, then hide
	await get_tree().create_timer(1.5).timeout
	visible = false
