extends Node3D

@export var world_environment: WorldEnvironment
@onready var sky_material: ShaderMaterial = world_environment.environment.sky.sky_material as ShaderMaterial
@export_file("*.tscn") var tut_level_path: String
@onready var title: Label = $CanvasLayer/Label
@onready var menu_play := $menu

var time: float = 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ThemePlayer.stop()
	menu_play.play()

func _process(delta: float) -> void:
	time += delta
	if sky_material != null:
		sky_material.set_shader_parameter("sky_phase", time)
	title.modulate.a -= sin(Time.get_ticks_msec() * 0.002)

func _on_button_pressed() -> void:
	ThemePlayer.play()
	Transition.transition_to(tut_level_path)


func _on_button_2_pressed() -> void:
	get_tree().quit()
