extends Node2D
var slot_machine_scene = preload("res://slot_machine.tscn") # Make sure the path is correct!
var active_slot_machine = null
@onready var spin_meter: ProgressBar = $CanvasLayer2/SpinMeter
@onready var spin_ready_label: Label = $CanvasLayer2/SpinReadyLabel

func _ready() -> void:
	spin_ready_label.visible = false
	spin_meter.value = 0

func spawn_mob():
	var new_mob = preload("res://trees/mob.tscn").instantiate()
	%PathFollow2D.progress_ratio = randf()
	new_mob.global_position = %PathFollow2D.global_position
	add_child(new_mob)

func _on_timer_timeout() -> void:
	spawn_mob()

func _on_coin_collected() -> void:
	if spin_meter.value < spin_meter.max_value:
		spin_meter.value += 1
	
	if spin_meter.value >= spin_meter.max_value:
		spin_ready_label.visible = true

func _unhandled_input(event):
	# If the meter is full and we press F (using ui_accept for now)
	if spin_meter.value >= spin_meter.max_value and event.is_action_pressed("spin"):


		# Prevent spamming
		spin_meter.value = 0
		spin_ready_label.visible = false
		
		# Spawn the slot machine at the player's position
		active_slot_machine = slot_machine_scene.instantiate()
		add_child(active_slot_machine)
		active_slot_machine.global_position = $Player.global_position + Vector2(0, -50) # Spawns slightly above player
		
		# Start it!
		active_slot_machine.start_spin()

func _on_player_health_depleted() -> void:
	%GameOver.visible = true
	get_tree().paused = true
