extends Control
# VIRTUAL JOYSTICK for phones.
# Put your thumb inside the circle and drag: it presses the same move actions as WASD,
# so player.gd doesn't need any changes (Input.get_vector reads both).

@export var radius = 80.0        # how far the knob can move from the middle (pixels)
var touch_index = -1             # which finger is on the joystick (-1 = none)
var knob_offset = Vector2.ZERO   # where the knob is, relative to the middle

func _ready():
	# only show it on devices with a touchscreen (phones, tablets)
	# Show the touch controls on phones/tablets, AND when testing from the editor (F5).
	# OS.is_debug_build() is true when you run from Godot, false in a normal exported game,
	# so on a PC the exported game has no joystick - and you never have to switch anything back.
	visible = DisplayServer.is_touchscreen_available() or OS.is_debug_build()
	get_node("../SpinCorner/SpinButton").visible = visible   # the SPIN button follows the joystick

func _input(event):
	if not visible:
		return

	# a finger touches or leaves the screen
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1 and get_global_rect().has_point(event.position):
			touch_index = event.index        # remember THIS finger
			move_knob(event.position)
		elif not event.pressed and event.index == touch_index:
			touch_index = -1                 # finger lifted
			knob_offset = Vector2.ZERO
			set_direction(Vector2.ZERO)
			queue_redraw()

	# the finger moves while touching
	elif event is InputEventScreenDrag and event.index == touch_index:
		move_knob(event.position)

func move_knob(finger_position):
	var center = global_position + size / 2
	knob_offset = (finger_position - center).limit_length(radius)   # stay inside the circle
	set_direction(knob_offset / radius)   # -1 .. 1 in each direction
	queue_redraw()                        # draw the knob at its new place

# turn the direction into the 4 move actions, with strength (a little push = walk slowly)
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

# draw the joystick: a see-through circle and a gold knob
func _draw():
	draw_circle(size / 2, radius, Color(1, 1, 1, 0.15))
	draw_circle(size / 2 + knob_offset, radius * 0.4, Color(0.96, 0.78, 0.26, 0.7))
