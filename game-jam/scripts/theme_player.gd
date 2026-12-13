extends Node2D

@onready var main_theme := $AudioStreamPlayer2

func play() -> void:
	main_theme.play()
	
func stop() -> void:
	main_theme.stop()
