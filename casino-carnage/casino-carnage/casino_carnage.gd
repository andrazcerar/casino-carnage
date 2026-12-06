extends Node2D

var time_survived = 0.0   # NEW: seconds since the game started
var slot_machine_scene = preload("res://slot_machine.tscn")
var active_slot_machine = null
var chips = 199   
const WIN_CHIPS = 200   # NEW: chips needed to win
@onready var chips_label: Label = $HUD/ChipsLabel   
@onready var spin_meter: ProgressBar = $Player/SpinMeter
@onready var spin_ready_label: Label = $Player/SpinReadyLabel
@onready var path_follow = $Player/Path2D/PathFollow2D   # the spawn path around the screen

func _ready() -> void:
	spin_ready_label.visible = false
	spin_meter.value = 0
	chips_label.text = "CHIPS: 0 / " + str(WIN_CHIPS)

func spawn_mob():
	var new_mob = preload("res://trees/mob.tscn").instantiate()
	path_follow.progress_ratio = randf()
	new_mob.global_position = path_follow.global_position
	add_child(new_mob)


func _process(delta):
	time_survived += delta

func _on_timer_timeout() -> void:
	spawn_mob()
	$Timer.wait_time = max(1.0 - time_survived * 0.005, 0.2)
func _on_coin_collected() -> void:
	chips += 1
	chips_label.text = "CHIPS: " + str(chips) + " / " + str(WIN_CHIPS)   # CHANGED: shows the goal

	if spin_meter.value < spin_meter.max_value:
		spin_meter.value += 1

	if spin_meter.value >= spin_meter.max_value:
		spin_ready_label.visible = true

	# NEW: enough chips? You win!
	if chips >= WIN_CHIPS:
		%Victory.visible = true
		get_tree().paused = true

	if spin_meter.value < spin_meter.max_value:
		spin_meter.value += 1

	if spin_meter.value >= spin_meter.max_value:
		spin_ready_label.visible = true

	if spin_meter.value >= spin_meter.max_value:
		spin_ready_label.visible = true

func _unhandled_input(event):
	# If the meter is full and we press F
	if spin_meter.value >= spin_meter.max_value and event.is_action_pressed("spin"):

		# Prevent spamming
		spin_meter.value = 0
		spin_ready_label.visible = false

		# The machine becomes a child of the Player, so it moves with him
		active_slot_machine = slot_machine_scene.instantiate()
		$Player.add_child(active_slot_machine)
		active_slot_machine.position = Vector2(0, -190)   # above the player's head

		# NEW: listen to the slot machine - when it announces the result, run _on_spin_finished
		active_slot_machine.spin_finished.connect(_on_spin_finished)

		# Start it!
		active_slot_machine.start_spin()

# NEW: the buffs and debuffs
# symbol = "cherry", "bell", "seven" or "skull"  (or "" if no match)
# count  = how many reels showed it: 1, 2 or 3
func _on_spin_finished(symbol, count):
	if count < 2:
		return   # all 3 different = nothing happens

	if symbol == "cherry":
		# HEAL: 3 cherries = +40 HP, 2 cherries = +15 HP
		if count == 3:
			$Player.heal(40)
		else:
			$Player.heal(15)

	elif symbol == "bell":
		# FREEZE every enemy: 3 bells = 4 seconds, 2 bells = 1.5 seconds
		for mob in get_tree().get_nodes_in_group("mobs"):
			if count == 3:
				mob.stun(4.0)
			else:
				mob.stun(1.5)

	elif symbol == "seven":
		# 3 sevens = JACKPOT: every enemy dies (and drops a coin!)
		# 2 sevens = only enemies closer than 400 pixels die
		for mob in get_tree().get_nodes_in_group("mobs"):
			var distance = mob.global_position.distance_to($Player.global_position)
			if count == 3 or distance < 400:
				mob.die()

	elif symbol == "skull":
		# BUST: you get slowed. 3 skulls = 5 seconds, 2 skulls = 2.5 seconds
		if count == 3:
			$Player.slow_down(5.0)
		else:
			$Player.slow_down(2.5)

func _on_player_health_depleted() -> void:
	%GameOver.visible = true
	get_tree().paused = true
