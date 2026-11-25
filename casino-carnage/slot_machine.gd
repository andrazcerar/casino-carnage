extends Node2D

@onready var reels = [$ReelLeft, $ReelMiddle, $ReelRight]
@onready var spin_timer = $SpinTimer

var is_spinning = false
var current_reel_to_stop = 0

var symbol_textures = [
	preload("res://assests/symbol_cherry.png"),
	preload("res://assests/symbol_bell.png"),
	preload("res://assests/symbol_seven.png"),
	preload("res://assests/symbol_skull.png"),
]

func _ready():
	visible = false

	# Timers normally slow down with Engine.time_scale.
	# ignore_time_scale = true keeps this one at real speed during slow motion.
	spin_timer.ignore_time_scale = true
	spin_timer.wait_time = 0.08   # change symbol ~12 times a second
	spin_timer.timeout.connect(_on_spin_timer_timeout)   # every tick -> change the symbols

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

	# Wait a moment so the player can see the result, then delete the machine
	await get_tree().create_timer(1.5).timeout
	queue_free()
