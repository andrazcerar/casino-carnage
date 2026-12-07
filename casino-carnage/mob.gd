extends CharacterBody2D
# Sovražnik (jezen žeton)
# osnova (hoja proti igralcu, 3 zdravja, take_damage() in dim) je iz tutoriala

@export var coin_scene: PackedScene

var health = 3
var stun_timer = 0.0   
@onready var player = get_node("/root/Game/Player")

func _ready():
	add_to_group("mobs")  
	%EnemySprite.play("walk")
	%EnemySprite.animation_finished.connect(_on_animation_finished)
	
func _physics_process(delta):
	if stun_timer > 0.0:
		stun_timer -= delta
		%EnemySprite.modulate = Color(0.5, 0.8, 1.0)   # svetlo modra = zamrznjen
		return   
	%EnemySprite.modulate = Color.WHITE

	var direction = global_position.direction_to(player.global_position)
	velocity = direction * 300.0
	move_and_slide()
	%EnemySprite.flip_h = direction.x < 0

func _on_animation_finished():
	if %EnemySprite.animation == "hurt":
		%EnemySprite.play("walk")

func take_damage():
	health -= 1
	%EnemySprite.play("hurt")
	Sfx.play("hit", -8)

	if health <= 0:
		die()

# to kličejo zvonci, npr. stun(4.0)
func stun(seconds):
	stun_timer = seconds

func die():
	# tukaj sem si pomagal z AI, ta del kode prepreči, da bi sovražnik umrl dvakrat in spustil dva žetona (pri jackpotu)
	if is_queued_for_deletion():
		return
	Sfx.play("enemy_die", -6)
	# 1. spusti žeton
	# tukaj sem si pomagal z AI: call_deferred doda žeton šele po fiziki, ker dodajanje med trkom javi napako
	if coin_scene:
		var coin = coin_scene.instantiate()
		get_parent().add_child.call_deferred(coin)
		coin.global_position = global_position

		# povežem žeton z glavno skripto
		coin.coin_collected.connect(get_parent()._on_coin_collected)

	# 2. dim (ta del je iz tutoriala)
	const SMOKE_SCENE = preload("res://smoke_explosion/smoke_explosion.tscn")
	var smoke = SMOKE_SCENE.instantiate()
	get_parent().add_child(smoke)
	smoke.global_position = global_position

	# 3. izbriši sovražnika
	queue_free()
