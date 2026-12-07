extends CanvasLayer
# To skripto uporabljata OBA zaslona, GameOver in Victory (enaka postavitev, ista skripta).
# Ta node ima Process Mode = Always, zato deluje tudi, ko je igra ustavljena.
func _ready():
	# gumbi za telefon (naredijo isto kot R in Esc)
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
# tukaj sem si pomagal z AI, ta del kode pokaže statistiko in animira naslov, ko se igra konča
func show_screen(chips, win_chips, seconds):
	Engine.time_scale = 1.0   # če se je igra končala med vrtenjem avtomata (upočasnitev)

	# sekunde pretvori v minute:sekunde, npr. 134 -> 2:14
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	$ColorRect/VBox/Stats.text = "Chips: %d / %d\nTime: %d:%02d" % [chips, win_chips, minutes, secs]

	visible = true

	# naslov pade noter velik in prozoren, potem se odbije na normalno velikost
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
		return   # zaslon ni prikazan -> ignoriraj tipke

	# R = nova igra
	if event.is_action_pressed("restart"):
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()

	# Esc = nazaj v glavni meni
	elif event.is_action_pressed("ui_cancel"):
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().change_scene_to_file("res://main_menu.tscn")
