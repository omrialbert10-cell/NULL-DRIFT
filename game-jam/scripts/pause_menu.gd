extends Label

@onready var pause_text: Label = $"."
@onready var pause_rect: ColorRect = $"../ColorRect"

@onready var pause_sound := $"../AudioStreamPlayer2"
var is_paused: bool = false

func _ready() -> void:
	pause_text.visible = false
	pause_rect.visible = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if not is_paused:
			pause()
			pause_sound.play()
		else:
			pause_sound.play()
			unpause()
func pause() -> void:
	pause_text.visible = true
	pause_rect.visible = true
	is_paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	
func unpause() -> void:
	pause_text.visible = false
	pause_rect.visible = false
	is_paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
