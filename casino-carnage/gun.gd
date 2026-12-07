extends Area2D
# ta skripta je iz tutoriala: orožje meri v sovražnika v dosegu in strelja, ko se izteče Timer
# sam sem dodal samo zvok strela

func _physics_process(delta):
	var enemies_in_range = get_overlapping_bodies()
	if enemies_in_range.size() > 0:
		var target_enemy = enemies_in_range.front()
		look_at(target_enemy.global_position)

func shoot():
	const BULLET = preload("res://bullet.tscn")
	var new_bullet = BULLET.instantiate()
	new_bullet.global_position = %ShootingPoint.global_position
	new_bullet.global_rotation = %ShootingPoint.global_rotation
	%ShootingPoint.add_child(new_bullet)
	Sfx.play("shoot", -12)   # tiho, ker se predvaja zelo pogosto


func _on_timer_timeout() -> void:
	shoot()
