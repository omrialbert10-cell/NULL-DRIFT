extends Area3D

@export var boost_velocity: float = 15.0
@onready var boost_sound: AudioStreamPlayer = $AudioStreamPlayer

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		boost_sound.play()
		body.velocity += boost_velocity * -global_transform.basis.z.normalized()
