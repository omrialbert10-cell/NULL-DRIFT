extends Area3D

@export_file("*.tscn") var next_level_path: String

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		Transition.transition_to(next_level_path)
