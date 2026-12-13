extends CanvasLayer

@onready var Screen: ColorRect = $ColorRect
@onready var screen_shader_material: ShaderMaterial = Screen.material as ShaderMaterial
@onready var iris_sound := $iris_sound


func circle_close() -> void:
	iris_sound.play()
	get_tree().paused = true
	screen_shader_material.set_shader_parameter("radius", 1.5)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(screen_shader_material, "shader_parameter/radius", 0.0, 0.25)
	await tween.finished
	
func circle_open() -> void:
	
	screen_shader_material.set_shader_parameter("radius", 0.0)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(screen_shader_material, "shader_parameter/radius", 1.5, 0.25)
	await tween.finished
	get_tree().paused = false
	
func transition_to(next_level_path: String) -> void:
	if next_level_path == "":
		return
		
	await circle_close()
	get_tree().change_scene_to_file(next_level_path)
	await circle_open()
	
func reset_level(player: CharacterBody3D) -> void:
	await circle_close()
	player.respawn()
	await circle_open()
