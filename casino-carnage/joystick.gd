extends Control
# VIRTUALNI JOYSTICK za telefon
# tukaj sem si pomagal z AI, ker dotikov na zaslonu še nisem poznal
# palec daš v krog in vlečeš: pritiska iste akcije kot WASD,
# zato player.gd ni bilo treba spreminjati (Input.get_vector bere oboje).

@export var radius = 80.0        # kako daleč se gumb lahko premakne od sredine (piksli)
var touch_index = -1             # kateri prst je na joysticku (-1 = noben)
var knob_offset = Vector2.ZERO   # kje je gumb glede na sredino

func _ready():
	# prikaže se samo na napravah z zaslonom na dotik (telefon, tablica)
	visible = DisplayServer.is_touchscreen_available()
	get_node("../SpinCorner/SpinButton").visible = visible   # gumb SPIN se prikaže skupaj z joystickom

func _input(event):
	if not visible:
		return

	# prst se dotakne zaslona ali ga spusti
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1 and get_global_rect().has_point(event.position):
			touch_index = event.index        # zapomni si TA prst
			move_knob(event.position)
		elif not event.pressed and event.index == touch_index:
			touch_index = -1                 # prst dvignjen
			knob_offset = Vector2.ZERO
			set_direction(Vector2.ZERO)
			queue_redraw()

	# prst se premika po zaslonu
	elif event is InputEventScreenDrag and event.index == touch_index:
		move_knob(event.position)

func move_knob(finger_position):
	var center = global_position + size / 2
	knob_offset = (finger_position - center).limit_length(radius)   # ostane znotraj kroga
	set_direction(knob_offset / radius)   # od -1 do 1 v vsako smer
	queue_redraw()                        # nariši gumb na novem mestu

# smer spremeni v 4 akcije premikanja z jakostjo (malo potisneš = hodi počasi)
func set_direction(dir):
	set_action("move_left", -dir.x)
	set_action("move_right", dir.x)
	set_action("move_up", -dir.y)
	set_action("move_down", dir.y)

func set_action(action_name, strength):
	if strength > 0.1:
		Input.action_press(action_name, strength)
	else:
		Input.action_release(action_name)

# nariši joystick: prozoren krog in zlat gumb
func _draw():
	draw_circle(size / 2, radius, Color(1, 1, 1, 0.15))
	draw_circle(size / 2 + knob_offset, radius * 0.4, Color(0.96, 0.78, 0.26, 0.7))
