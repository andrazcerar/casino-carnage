extends CanvasLayer

# This node has Process Mode = Always, so it still works while the game is paused.
# It is used by BOTH the GameOver and the Victory screen.
func _unhandled_input(event):
	if not visible:
		return   # screen not showing -> ignore all keys

	# R = play again
	if event.is_action_pressed("restart"):
		get_tree().paused = false          # unpause first
		Engine.time_scale = 1.0            # in case you died during a slot spin (slow motion)
		get_tree().reload_current_scene()  # load the game fresh

	# Esc = back to the main menu
	elif event.is_action_pressed("ui_cancel"):   # ui_cancel = Esc, built into Godot
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().change_scene_to_file("res://main_menu.tscn")
