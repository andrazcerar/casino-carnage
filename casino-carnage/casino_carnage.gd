extends Node2D

var slot_machine_scene = preload("res://slot_machine.tscn")
var active_slot_machine = null
@onready var spin_meter: ProgressBar = $CanvasLayer2/SpinMeter
@onready var spin_ready_label: Label = $CanvasLayer2/SpinReadyLabel
@onready var path_follow = $Player/Path2D/PathFollow2D   # the spawn path around the screen

func _ready() -> void:
	spin_ready_label.visible = false
	spin_meter.value = 0

func spawn_mob():
	var new_mob = preload("res://trees/mob.tscn").instantiate()
	path_follow.progress_ratio = randf()
	new_mob.global_position = path_follow.global_position
	add_child(new_mob)

func _on_timer_timeout() -> void:
	spawn_mob()

func _on_coin_collected() -> void:
	if spin_meter.value < spin_meter.max_value:
		spin_meter.value += 1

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

		# Start it!
		active_slot_machine.start_spin()

func _on_player_health_depleted() -> void:
	%GameOver.visible = true
	get_tree().paused = true
