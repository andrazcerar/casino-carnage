extends Node2D

# the announcement. "symbol" = which one, "count" = how many reels showed it
signal spin_finished(symbol, count)

@onready var reels = [$ReelLeft, $ReelMiddle, $ReelRight]
@onready var spin_timer = $SpinTimer
@onready var result_label = $ResultLabel   # the text above the reels

var is_spinning = false
var current_reel_to_stop = 0

# Pictures and names in the SAME order: number 0 = cherry, 1 = bell, 2 = seven, 3 = skull
var symbol_textures = [
	preload("res://assests/symbol_cherry.png"),
	preload("res://assests/symbol_bell.png"),
	preload("res://assests/symbol_seven.png"),
	preload("res://assests/symbol_skull.png"),
]
var symbol_names = ["cherry", "bell", "seven", "skull"]

# which symbol NUMBER each reel shows right now. [2, 2, 0] = seven, seven, cherry
var reel_results = [0, 0, 0]

func _ready():
	visible = false
	result_label.text = ""   # empty until the spin is done

	# Timers normally slow down with Engine.time_scale.
	# ignore_time_scale = true keeps this one at real speed during slow motion.
	spin_timer.ignore_time_scale = true
	spin_timer.wait_time = 0.15   # CHANGED: ~7 symbols a second -> fast, but you can aim with practice
	spin_timer.timeout.connect(_on_spin_timer_timeout)   # every tick -> next symbol

func start_spin():
	visible = true
	is_spinning = true
	current_reel_to_stop = 0

	# NEW: every reel starts on a random symbol, so they don't spin in sync
	reel_results = [randi() % 4, randi() % 4, randi() % 4]
	for i in range(3):
		reels[i].texture = symbol_textures[reel_results[i]]

	# Slow down the game
	Engine.time_scale = 0.2
	spin_timer.start()

func _on_spin_timer_timeout():
	# Move every reel that hasn't been stopped yet to its NEXT symbol
	for i in range(current_reel_to_stop, 3):
		# CHANGED: in order instead of random: cherry -> bell -> seven -> skull -> cherry ...
		# % 4 wraps around: (3 + 1) % 4 = 0, so after skull comes cherry again
		var next_number = (reel_results[i] + 1) % symbol_textures.size()
		reel_results[i] = next_number
		reels[i].texture = symbol_textures[next_number]

func _unhandled_input(event):
	if is_spinning and event.is_action_pressed("spin"):
		# Lock in the current image of the active reel
		current_reel_to_stop += 1
		Sfx.play("spin_tick")   # click for every locked reel

		# If all 3 are locked in, finish the spin
		if current_reel_to_stop >= 3:
			finish_spin()

		get_viewport().set_input_as_handled()

func finish_spin():
	is_spinning = false
	spin_timer.stop()

	# Return time to normal
	Engine.time_scale = 1.0

	# what did we roll?
	var result = find_best_match()   # for example ["seven", 3]
	var symbol = result[0]
	var count = result[1]
	show_result_text(symbol, count)
	spin_finished.emit(symbol, count)   # announce it

	# Wait a moment so the player can see the result, then delete the machine
	await get_tree().create_timer(1.5).timeout
	queue_free()

# which symbol is on the most reels?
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

# the text above the reels
func show_result_text(symbol, count):
	var big_scale = 1.0
	if count == 1:
		result_label.text = "No luck..."
	elif symbol == "skull":
		result_label.text = "BUST!"
		result_label.modulate = Color(0.8, 0.4, 1.0)   # NEW: purple for bad news
	elif symbol == "seven" and count == 3:
		result_label.text = "JACKPOT!"
		big_scale = 1.6                                # NEW: jackpot pops extra big
	else:
		result_label.text = str(count) + "x " + symbol.to_upper() + "!"

	# NEW: JUICE - the text pops in: starts tiny, overshoots, settles
	result_label.pivot_offset = result_label.size / 2   # grow from the middle
	result_label.scale = Vector2(0.2, 0.2)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)    # "back" = goes a bit too far, then springs back
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(result_label, "scale", Vector2(big_scale, big_scale), 0.35)
