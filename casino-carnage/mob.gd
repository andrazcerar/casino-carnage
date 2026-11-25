extends CharacterBody2D

@export var coin_scene: PackedScene

var health = 3
@onready var player = get_node("/root/Game/Player")

func _ready():
	%EnemySprite.play("walk")
	%EnemySprite.animation_finished.connect(_on_animation_finished)

func _physics_process(delta):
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
	
	if health <= 0:
		die()

func die():
	# 1. Drop the coin
	if coin_scene:
		var coin = coin_scene.instantiate()
		get_parent().add_child.call_deferred(coin)
		coin.global_position = global_position
		
		# Connect to the main script
		coin.coin_collected.connect(get_parent()._on_coin_collected)

	# 2. Spawn smoke
	const SMOKE_SCENE = preload("res://smoke_explosion/smoke_explosion.tscn")
	var smoke = SMOKE_SCENE.instantiate()
	get_parent().add_child(smoke)
	smoke.global_position = global_position
	
	# 3. Remove the enemy
	queue_free()
