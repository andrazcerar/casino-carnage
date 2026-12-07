extends Control

var title_start_y = 0.0   # where the title starts, so it bobs around that spot
var time = 0.0

func _ready():
	$Buttons/Button.pressed.connect(_on_play_pressed)
	$Buttons/CreditsButton.pressed.connect(_on_credits_pressed)   # NEW
	$Buttons/Button2.pressed.connect(_on_quit_pressed)
	$CreditsPanel/VBoxContainer/BackButton.pressed.connect(_on_back_pressed)   # NEW

	# button juice - grow on hover/focus, shrink back when leaving
	for button in [$Buttons/Button, $Buttons/CreditsButton, $Buttons/Button2]:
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
	$Title.pivot_offset = $Title.size / 2
	$Title.scale = Vector2.ONE * (1.0 + sin(time * 3.0) * 0.03)   # breathes between 97% and 103%
	# THE CHASE: player moves along the path, the enemy follows 150 pixels behind
	%PlayerFollow.progress += 250 * delta
	%EnemyFollow.progress = %PlayerFollow.progress - 150

	# face the direction they are running
	%PlayerSprite.flip_h = %PlayerFollow.position.x < %EnemyFollow.position.x
	%EnemySprite.flip_h = %PlayerSprite.flip_h

	# TITLE BOB
	$Title.position.y = title_start_y + sin(time * 2.0) * 8.0

# NEW: Esc closes the credits
func _unhandled_input(event):
	if $CreditsPanel.visible and event.is_action_pressed("ui_cancel"):
		_on_back_pressed()

func _grow(button):
	button.pivot_offset = button.size / 2
	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(1.15, 1.15), 0.1)

func _shrink(button):
	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)

func _on_play_pressed():
	Sfx.play("click")
	get_tree().change_scene_to_file("res://CasinoCarnage.tscn")

# NEW: show the credits panel
func _on_credits_pressed():
	Sfx.play("click")
	$CreditsPanel.visible = true
	$CreditsPanel/VBoxContainer/BackButton.grab_focus()   # Enter / Space = back

# NEW: hide it again
func _on_back_pressed():
	Sfx.play("click")
	$CreditsPanel.visible = false
	$Buttons/CreditsButton.grab_focus()   # keyboard focus goes back to the menu

func _on_quit_pressed():
	Sfx.play("click")
	get_tree().quit()
