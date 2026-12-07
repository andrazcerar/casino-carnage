extends Node2D
# Glavna skripta igre: žetoni, SPIN meter, kombinacije na avtomatu, težavnost in konec igre
# pojavljanje sovražnikov in game over sta iz tutoriala

var time_survived = 0.0   # koliko sekund že traja igra
var slot_machine_scene = preload("res://slot_machine.tscn")
var active_slot_machine = null
var chips = 0
const WIN_CHIPS = 200   # koliko žetonov rabiš za zmago
@onready var chips_label: Label = $HUD/ChipsLabel
@onready var spin_meter: ProgressBar = $Player/SpinMeter
@onready var spin_ready_label: Label = $Player/SpinReadyLabel
@onready var path_follow = $Player/Path2D/PathFollow2D   # pot okoli zaslona, kjer se pojavljajo sovražniki

func _ready() -> void:
	spin_ready_label.visible = false
	spin_meter.value = 0
	chips_label.text = "CHIPS: 0 / " + str(WIN_CHIPS)

# ta odsek je iz tutoriala: nov sovražnik na naključnem mestu na poti okoli zaslona
func spawn_mob():
	var new_mob = preload("res://mob.tscn").instantiate()
	# poskusi do 10 naključnih mest, dokler ne najde mesta, kjer ni objekta (mize, avtomata ...)
	for i in 10:
		path_follow.progress_ratio = randf()
		var cell = $Objects.local_to_map($Objects.to_local(path_follow.global_position))
		if $Objects.get_cell_source_id(cell) == -1:   # -1 = na tem mestu ni ploščice
			break
	new_mob.global_position = path_follow.global_position
	add_child(new_mob)

func _process(delta):
	time_survived += delta

	# tukaj sem si pomagal z AI, ta del kode naredi, da napis "SPIN! [F]" utripa, ko je meter poln
	if spin_ready_label.visible:
		spin_ready_label.modulate.a = 0.5 + 0.5 * sin(time_survived * 10.0)

func _on_timer_timeout() -> void:
	spawn_mob()
	# dlje kot igraš, hitreje prihajajo sovražniki
	$Timer.wait_time = max(1.0 - time_survived * 0.005, 0.2)

func _on_coin_collected() -> void:
	chips += 1
	Sfx.play("coin", -8)
	chips_label.text = "CHIPS: " + str(chips) + " / " + str(WIN_CHIPS)
	pop_chips_label()   # števec poskoči

	# napolni SPIN meter (samo enkrat na žeton)
	if spin_meter.value < spin_meter.max_value:
		spin_meter.value += 1

	if spin_meter.value >= spin_meter.max_value:
		spin_ready_label.visible = true

	# dovolj žetonov? Zmaga!
	if chips >= WIN_CHIPS:
		Sfx.play("win")
		%Victory.show_screen(chips, WIN_CHIPS, time_survived)
		get_tree().paused = true

# tukaj sem si pomagal z AI, ta del kode naredi, da se števec žetonov poveča in posveti, potem pa gre nazaj
func pop_chips_label():
	chips_label.pivot_offset = chips_label.size / 2   # poveča se iz sredine
	chips_label.scale = Vector2(1.3, 1.3)              # skoči na 130 %...
	chips_label.modulate = Color(2, 2, 2)              # ...in je bolj svetel
	var tween = create_tween()
	tween.set_parallel(true)   # obe animaciji hkrati
	tween.tween_property(chips_label, "scale", Vector2(1, 1), 0.15)
	tween.tween_property(chips_label, "modulate", Color.WHITE, 0.15)

# tukaj sem si pomagal z AI, ta del kode zažene igralni avtomat (sam avtomat je v slot_machine.gd)
func _unhandled_input(event):
	# če je meter poln in pritisnemo F
	if spin_meter.value >= spin_meter.max_value and event.is_action_pressed("spin"):

		# da se ne da spamati
		spin_meter.value = 0
		spin_ready_label.visible = false

		# avtomat je otrok igralca, zato se premika z njim
		active_slot_machine = slot_machine_scene.instantiate()
		$Player.add_child(active_slot_machine)
		active_slot_machine.position = Vector2(0, -190)   # nad glavo igralca

		# ko avtomat sporoči rezultat, se zažene _on_spin_finished
		active_slot_machine.spin_finished.connect(_on_spin_finished)

		# zaženi!
		active_slot_machine.start_spin()

# tukaj sem si pomagal z AI, ta del kode določi ojačitve in oslabitve
# symbol = "cherry", "bell", "seven" ali "skull" (ali "", če ni para)
# count = na koliko kolutih je simbol: 1, 2 ali 3
func _on_spin_finished(symbol, count):
	if count < 2:
		return   # vsi trije različni = nič se ne zgodi

	if symbol == "cherry":
		Sfx.play("jackpot")
		# ZDRAVLJENJE: 3 češnje = +40, 2 češnji = +15
		if count == 3:
			$Player.heal(40)
		else:
			$Player.heal(15)

	elif symbol == "bell":
		Sfx.play("jackpot")
		# ZAMRZNITEV vseh sovražnikov: 3 zvonci = 4 sekunde, 2 zvonca = 1,5 sekunde
		for mob in get_tree().get_nodes_in_group("mobs"):
			if count == 3:
				mob.stun(4.0)
			else:
				mob.stun(1.5)

	elif symbol == "seven":
		Sfx.play("jackpot")
		$Player.shake(25.0 if count == 3 else 10.0)   # jackpot = močno tresenje
		# 3 sedmice = JACKPOT: umrejo vsi sovražniki (in spustijo žeton)
		# 2 sedmici = umrejo samo sovražniki, ki so bližje kot 400 pikslov
		for mob in get_tree().get_nodes_in_group("mobs"):
			var distance = mob.global_position.distance_to($Player.global_position)
			if count == 3 or distance < 400:
				mob.die()

	elif symbol == "skull":
		Sfx.play("bust")
		$Player.shake(8.0)
		# BUST: igralec je upočasnjen, 3 lobanje = 5 sekund, 2 lobanji = 2,5 sekunde
		if count == 3:
			$Player.slow_down(5.0)
		else:
			$Player.slow_down(2.5)

# ta odsek je iz tutoriala: game over pokaže zaslon in ustavi igro
func _on_player_health_depleted() -> void:
	Sfx.play("game_over")
	%GameOver.show_screen(chips, WIN_CHIPS, time_survived)
	get_tree().paused = true
