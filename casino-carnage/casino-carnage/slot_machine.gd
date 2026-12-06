extends Node2D

# NEW: the announcement. "symbol" = which one, "count" = how many reels showed it
signal spin_finished(symbol, count)

@onready var reels = [$ReelLeft, $ReelMiddle, $ReelRight]
@onready var spin_timer = $SpinTimer
@onready var result_label = $ResultLabel   # NEW: the text above the reels

var is_spinning = false
var current_reel_to_stop = 0

# Pictures and names in the SAME order: number 0 = cherry, 1 = bell, 2 = seven, 3 = skull
var symbol_textures = [
	preload("res://assests/symbol_cherry.png"),
	preload("res://assests/symbol_bell.png"),
	preload("res://assests/symbol_seven.png"),
	preload("res://assests/symbol_skull.png"),
]
var symbol_names = ["cherry", "bell", "seven", "skull"]   # NEW

# NEW: which symbol NUMBER each reel shows right now. [2, 2, 0] = seven, seven, cherry
var reel_results = [0, 0, 0]

func _ready():
	visible = false
	result_label.text = ""   # NEW: empty until the spin is done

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
		# CHANGED: pick a NUMBER, remember it, then show its picture
		var random_number = randi() % symbol_textures.size()   # 0, 1, 2 or 3
		reel_results[i] = random_number
		reels[i].texture = symbol_textures[random_number]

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

	# NEW: what did we roll?
	var result = find_best_match()   # for example ["seven", 3]
	var symbol = result[0]
	var count = result[1]
	print("Rolled: ", reel_results, " -> ", symbol, " x", count)   # NEW: shows in Output (for testing)
	show_result_text(symbol, count)
	spin_finished.emit(symbol, count)   # NEW: announce it

	# Wait a moment so the player can see the result, then delete the machine
	await get_tree().create_timer(1.5).timeout
	queue_free()

# NEW: which symbol is on the most reels?
# Returns [name, count].  All 3 different -> ["", 1]
func find_best_match():
	var best_symbol = ""
	var best_count = 1
	for number in range(symbol_names.size()):    # number = 0, 1, 2, 3
		var count = reel_results.count(number)   # how many reels show this symbol?
		if count > best_count:
			best_count = count
			best_symbol = symbol_names[number]
	return [best_symbol, best_count]

# NEW: the text above the reels
func show_result_text(symbol, count):
	if count == 1:
		result_label.text = "No luck..."
	elif symbol == "skull":
		result_label.text = "BUST!"
	elif symbol == "seven" and count == 3:
		result_label.text = "JACKPOT!"
	else:
		result_label.text = str(count) + "x " + symbol.to_upper() + "!"
