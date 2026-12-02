extends CharacterBody2D

signal health_depleted
var health = 100.0
var speed = 600.0        # NEW: walking speed (was the number 600 in the code)
var slow_timer = 0.0     # NEW: seconds left of the skull debuff (0 = not slowed)

func _physics_process(delta):
	# NEW: count down the slow timer every frame
	slow_timer -= delta

	# NEW: choose the speed for this frame
	var current_speed = speed
	if slow_timer > 0.0:
		current_speed = speed * 0.4                     # 40% speed while cursed
		%PlayerSprite.modulate = Color(0.7, 0.5, 1.0)   # tint him purple
	else:
		%PlayerSprite.modulate = Color.WHITE            # normal colors

	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * current_speed   # CHANGED: was direction * 600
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
		if health <= 0.0:
			health_depleted.emit()

# NEW: cherries will call this.  Example: heal(40)
func heal(amount):
	health = min(health + amount, 100.0)   # min() picks the smaller number -> never above 100
	%ProgressBar.value = health            # update the health bar

# NEW: skulls will call this.  Example: slow_down(3.0)
func slow_down(seconds):
	slow_timer = seconds
	
