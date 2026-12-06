extends Control

var title_start_y = 0.0   # where the title starts, so it bobs around that spot
var time = 0.0

func _ready():
	$Buttons/Button.pressed.connect(_on_play_pressed)
	$Buttons/Button2.pressed.connect(_on_quit_pressed)

	# NEW: button juice - grow on hover/focus, shrink back when leaving.
	# bind(button) passes "which button" to the function.
	for button in [$Buttons/Button, $Buttons/Button2]:
		button.mouse_entered.connect(_grow.bind(button))
		button.mouse_exited.connect(_shrink.bind(button))
		button.focus_entered.connect(_grow.bind(button))
		button.focus_exited.connect(_shrink.bind(button))

	$Buttons/Button.grab_focus()   # focus on PLAY

	%PlayerFollow.rotates = false   # keep the sprites upright on the curve
	%EnemyFollow.rotates = false

	title_start_y = $Title.position.y

func _process(delta):
	time += delta

	# THE CHASE: player moves along the path, the enemy follows 150 pixels behind
	%PlayerFollow.progress += 250 * delta
	%EnemyFollow.progress = %PlayerFollow.progress - 150

	# face the direction they are running
	%PlayerSprite.flip_h = %PlayerFollow.position.x < %EnemyFollow.position.x
	%EnemySprite.flip_h = %PlayerSprite.flip_h

	# TITLE BOB: sin() goes smoothly up and down between -1 and 1
	$Title.position.y = title_start_y + sin(time * 2.0) * 8.0

# NEW: make the button 15% bigger over 0.1 seconds
func _grow(button):
	button.pivot_offset = button.size / 2   # grow from the middle, not from the top-left corner
	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(1.15, 1.15), 0.1)

# NEW: back to normal size
func _shrink(button):
	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)

func _on_play_pressed():
	get_tree().change_scene_to_file("res://CasinoCarnage.tscn")

func _on_quit_pressed():
	get_tree().quit()
