extends CanvasLayer
# Used by BOTH the GameOver and the Victory screen (same layout, same script).
# This node has Process Mode = Always, so it still works while the game is paused.
func _ready():
	# tap buttons for phones (do the same as R and Esc)
	$ColorRect/VBox/AgainButton.pressed.connect(_play_again)
	$ColorRect/VBox/MenuButton.pressed.connect(_to_menu)

func _play_again():
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func _to_menu():
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://main_menu.tscn")
# NEW: the main game calls this when the run ends
func show_screen(chips, win_chips, seconds):
	Engine.time_scale = 1.0   # in case the run ended during a slot spin (slow motion)

	# turn seconds into minutes:seconds, e.g. 134 -> 2:14
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	$ColorRect/VBox/Stats.text = "Chips: %d / %d\nTime: %d:%02d" % [chips, win_chips, minutes, secs]

	visible = true

	# JUICE: the title drops in big and see-through, then bounces to normal size
	var title = $ColorRect/VBox/Title
	title.pivot_offset = title.size / 2
	title.scale = Vector2(3, 3)
	title.modulate.a = 0.0
	var tween = create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(title, "scale", Vector2(1, 1), 0.5)
	tween.tween_property(title, "modulate:a", 1.0, 0.3)

func _unhandled_input(event):
	if not visible:
		return   # screen not showing -> ignore all keys

	# R = play again
	if event.is_action_pressed("restart"):
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()

	# Esc = back to the main menu
	elif event.is_action_pressed("ui_cancel"):
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().change_scene_to_file("res://main_menu.tscn")
