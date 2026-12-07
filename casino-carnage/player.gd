extends CharacterBody2D
# Igralec: premikanje, zdravje, udarci, upočasnitev (lobanje), zdravljenje (češnje) in tresenje zaslona
# osnova te skripte (premikanje, zdravje in izgubljanje zdravja) je iz tutoriala

signal health_depleted
var health = 100.0
var speed = 600.0        # hitrost hoje
var slow_timer = 0.0     # koliko sekund je igralec še upočasnjen (0 = ni upočasnjen)
var shake_strength = 0.0 # kako močno se zaslon trenutno trese (0 = se ne trese)
var hurt_flash = 0.0     # koliko sekund še utripa rdeče, ko ga zadene sovražnik

func _physics_process(delta):
	# vsak frame odštejem čas od timerjev
	slow_timer -= delta
	hurt_flash -= delta

	# izberem hitrost za ta frame
	var current_speed = speed
	if slow_timer > 0.0:
		current_speed = speed * 0.4   # 40 % hitrosti, ko je igralec upočasnjen

	# ta odsek je iz tutoriala: premikanje in animacija hoje / stanja
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * current_speed
	move_and_slide()

	if velocity.length() > 0.0:
		%PlayerSprite.play("walk")
	else:
		%PlayerSprite.play("idle")

	# ko gre levo, gleda v levo
	if direction.x != 0:
		%PlayerSprite.flip_h = direction.x < 0

	# ta odsek je iz tutoriala: igralec izgublja zdravje, dokler se ga dotikajo sovražniki
	const DAMAGE_RATE = 5.0
	var overlapping_mobs = %HurtBox.get_overlapping_bodies()
	if overlapping_mobs.size() > 0:
		health -= DAMAGE_RATE * overlapping_mobs.size() * delta
		%ProgressBar.value = health
		hurt_flash = 0.1   # utripne rdeče, ko ga zadene
		shake(3.0)         # malo strese zaslon, ko ga zadene
		if health <= 0.0:
			health_depleted.emit()

	# barvo določim na enem mestu: najprej rdeča (udarec), potem vijolična (upočasnjen), drugače normalna
	if hurt_flash > 0.0:
		%PlayerSprite.modulate = Color(1.0, 0.3, 0.3)   # rdeča
	elif slow_timer > 0.0:
		%PlayerSprite.modulate = Color(0.7, 0.5, 1.0)   # vijolična
	else:
		%PlayerSprite.modulate = Color.WHITE

# tukaj sem si pomagal z AI, ta del kode trese zaslon: kamera dobi naključen zamik, ki počasi pojenja
func _process(delta):
	if shake_strength > 0.0:
		# naključen zamik, največ shake_strength pikslov v vsako smer
		$Camera2D.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
		# tresenje pojenja: vsako sekundo za 40 manj
		shake_strength = move_toward(shake_strength, 0.0, 40.0 * delta)
	else:
		$Camera2D.offset = Vector2.ZERO   # nazaj na normalno

# to kličejo druge skripte, npr. $Player.shake(20) pri jackpotu
func shake(amount):
	shake_strength = max(shake_strength, amount)   # močnega tresenja ne zamenja šibkejše

# to kličejo češnje, npr. heal(40)
func heal(amount):
	health = min(health + amount, 100.0)   # nikoli več kot 100
	%ProgressBar.value = health

# to kličejo lobanje, npr. slow_down(3.0)
func slow_down(seconds):
	slow_timer = seconds
