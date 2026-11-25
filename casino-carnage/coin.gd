extends Area2D

signal coin_collected

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		emit_signal("coin_collected")
		queue_free()
