extends CanvasLayer

# This node has Process Mode = Always, so it still works while the game is paused.
func _unhandled_input(event):
	if visible and event.is_action_pressed("restart"):
		get_tree().paused = false          # unpause first
		Engine.time_scale = 1.0            # in case you died during a slot spin (slow motion)
		get_tree().reload_current_scene()  # load the game fresh
