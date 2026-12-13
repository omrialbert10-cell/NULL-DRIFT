extends Label

@export var time_left: float
@onready var time_up_label: Label = $"../Label2"

var start_time: float
var flag: bool = false

var time_out_time: float = 0.2
var time_out_timer: float

@onready var time_up_sound: AudioStreamPlayer = $"../AudioStreamPlayer"

signal time_up

func _ready() -> void:
	start_time = time_left
	time_up_label.visible = false
	time_out_timer = time_out_time

func _process(delta: float) -> void:
	if time_left > 0:
		time_left -= delta
		time_left = max(time_left, 0.0)
	else:
		if not flag:
			time_out_timer = time_out_time
			time_up_label.visible = true
			GameEvents.time_up.emit()
			time_up_sound.play()
			flag = true
	text = "Time: " + str(int(time_left)) + "." + str(int(fmod(time_left, 1.0) * 100))
	
	if time_out_timer > 0 and time_up_label.visible:
		time_out_timer -= delta
	else:
		time_up_label.visible = false
		
	
func timer_reset() -> void:
	time_left = start_time
	flag = false
	
	
	
	
