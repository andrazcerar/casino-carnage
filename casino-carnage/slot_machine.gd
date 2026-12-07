extends Node2D
# IGRALNI AVTOMAT, najbolj zahteven del igre
# pri tej skripti sem si pomagal z AI (Claude), vsak del sem sam preizkusil

# signal z rezultatom: "symbol" = kateri simbol, "count" = na koliko kolutih je
signal spin_finished(symbol, count)

@onready var reels = [$ReelLeft, $ReelMiddle, $ReelRight]
@onready var spin_timer = $SpinTimer
@onready var result_label = $ResultLabel   # napis nad koluti

var is_spinning = false
var current_reel_to_stop = 0

# slike in imena so v ISTEM vrstnem redu: 0 = češnje, 1 = zvonec, 2 = sedmica, 3 = lobanja
var symbol_textures = [
	preload("res://assests/symbol_cherry.png"),
	preload("res://assests/symbol_bell.png"),
	preload("res://assests/symbol_seven.png"),
	preload("res://assests/symbol_skull.png"),
]
var symbol_names = ["cherry", "bell", "seven", "skull"]

# katero ŠTEVILKO simbola kaže vsak kolut, npr. [2, 2, 0] = sedmica, sedmica, češnje
var reel_results = [0, 0, 0]

func _ready():
	visible = false
	result_label.text = ""   # prazno, dokler se vrtenje ne konča

	# Timerji se normalno upočasnijo z Engine.time_scale.
	# ignore_time_scale = true pomeni, da ta Timer med upočasnitvijo teče normalno hitro.
	spin_timer.ignore_time_scale = true
	spin_timer.wait_time = 0.15   # približno 7 simbolov na sekundo, hitro, ampak z vajo lahko ciljaš
	spin_timer.timeout.connect(_on_spin_timer_timeout)   # vsak tik -> naslednji simbol

func start_spin():
	visible = true
	is_spinning = true
	current_reel_to_stop = 0

	# vsak kolut začne na naključnem simbolu, da se ne vrtijo enako
	reel_results = [randi() % 4, randi() % 4, randi() % 4]
	for i in range(3):
		reels[i].texture = symbol_textures[reel_results[i]]

	# upočasni igro
	Engine.time_scale = 0.2
	spin_timer.start()

func _on_spin_timer_timeout():
	# vsak kolut, ki še ni ustavljen, premakni na NASLEDNJI simbol
	for i in range(current_reel_to_stop, 3):
		# po vrsti: češnje -> zvonec -> sedmica -> lobanja -> češnje ...
		# % 4 začne spet od začetka: (3 + 1) % 4 = 0, zato po lobanji spet pridejo češnje
		var next_number = (reel_results[i] + 1) % symbol_textures.size()
		reel_results[i] = next_number
		reels[i].texture = symbol_textures[next_number]

func _unhandled_input(event):
	if is_spinning and event.is_action_pressed("spin"):
		# ustavi trenutni kolut
		current_reel_to_stop += 1
		Sfx.play("spin_tick")   # klik za vsak ustavljen kolut

		# ko so ustavljeni vsi 3, končaj vrtenje
		if current_reel_to_stop >= 3:
			finish_spin()

		get_viewport().set_input_as_handled()

func finish_spin():
	is_spinning = false
	spin_timer.stop()

	# čas nazaj na normalno
	Engine.time_scale = 1.0

	# kaj smo dobili?
	var result = find_best_match()   # npr. ["seven", 3]
	var symbol = result[0]
	var count = result[1]
	show_result_text(symbol, count)
	spin_finished.emit(symbol, count)   # sporoči rezultat

	# počakaj malo, da igralec vidi rezultat, potem izbriši avtomat
	await get_tree().create_timer(1.5).timeout
	queue_free()

# kateri simbol je na največ kolutih?
# vrne [ime, število], če so vsi različni -> ["", 1]
func find_best_match():
	var best_symbol = ""
	var best_count = 1
	for number in range(symbol_names.size()):    # number = 0, 1, 2, 3
		var count = reel_results.count(number)   # na koliko kolutih je ta simbol?
		if count > best_count:
			best_count = count
			best_symbol = symbol_names[number]
	return [best_symbol, best_count]

# napis nad koluti
func show_result_text(symbol, count):
	var big_scale = 1.0
	if count == 1:
		result_label.text = "No luck..."
	elif symbol == "skull":
		result_label.text = "BUST!"
		result_label.modulate = Color(0.8, 0.4, 1.0)   # vijolično za slabo novico
	elif symbol == "seven" and count == 3:
		result_label.text = "JACKPOT!"
		big_scale = 1.6                                # jackpot je še večji
	else:
		result_label.text = str(count) + "x " + symbol.to_upper() + "!"

	# napis poskoči: začne majhen, gre malo čez, potem se umiri
	result_label.pivot_offset = result_label.size / 2   # poveča se iz sredine
	result_label.scale = Vector2(0.2, 0.2)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)    # "back" = gre malo predaleč in se vrne nazaj
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(result_label, "scale", Vector2(big_scale, big_scale), 0.35)
