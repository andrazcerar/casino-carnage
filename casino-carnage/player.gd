extends CharacterBody2D

signal health_depleted
var health = 100.0
var speed = 600.0        # walking speed
var slow_timer = 0.0     # seconds left of the skull debuff (0 = not slowed)
var shake_strength = 0.0 # NEW: how strong the screen shakes right now (0 = still)
var hurt_flash = 0.0     # NEW: seconds left of the red "I got hit" flash

func _physics_process(delta):
	# count down the timers every frame
	slow_timer -= delta
	hurt_flash -= delta   # NEW

	# choose the speed for this frame
	var current_speed = speed
	if slow_timer > 0.0:
		current_speed = speed * 0.4   # 40% speed while cursed

	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * current_speed
	move_and_slide()

	if velocity.length() > 0.0:
		%PlayerSprite.play("walk")
	else:
		%PlayerSprite.play("idle")

	# look left when walking left
	if direction.x != 0:
		%PlayerSprite.flip_h = direction.x < 0

	const DAMAGE_RATE = 5.0
	var overlapping_mobs = %HurtBox.get_overlapping_bodies()
	if overlapping_mobs.size() > 0:
		health -= DAMAGE_RATE * overlapping_mobs.size() * delta
		%ProgressBar.value = health
		hurt_flash = 0.1   # NEW: flash red while being hurt
		shake(3.0)         # NEW: small shake while being hurt
		if health <= 0.0:
			health_depleted.emit()

	# NEW: one place decides the color. Priority: red (hit) > purple (cursed) > normal
	if hurt_flash > 0.0:
		%PlayerSprite.modulate = Color(1.0, 0.3, 0.3)   # red
	elif slow_timer > 0.0:
		%PlayerSprite.modulate = Color(0.7, 0.5, 1.0)   # purple
	else:
		%PlayerSprite.modulate = Color.WHITE

# NEW: screen shake runs every frame
func _process(delta):
	if shake_strength > 0.0:
		# a random offset, up to shake_strength pixels in each direction
		$Camera2D.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
		# fade out: lose 40 strength per second
		shake_strength = move_toward(shake_strength, 0.0, 40.0 * delta)
	else:
		$Camera2D.offset = Vector2.ZERO   # back to normal

# NEW: other scripts can call this, e.g. $Player.shake(20) for a jackpot
func shake(amount):
	shake_strength = max(shake_strength, amount)   # a big shake is not replaced by a small one

# cherries will call this.  Example: heal(40)
func heal(amount):
	health = min(health + amount, 100.0)   # never above 100
	%ProgressBar.value = health

# skulls will call this.  Example: slow_down(3.0)
func slow_down(seconds):
	slow_timer = seconds
