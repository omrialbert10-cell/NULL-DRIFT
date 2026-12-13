extends Area3D

@export var level_timer: Label

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.respawn()
		if level_timer != null:
			level_timer.timer_reset()
