extends CharacterBody3D


# mouse and camera
@export_group("mouse and camera")
# mouse look
@export var mouse_sensitivity: float = 0.003
@export var max_angle: float = 89.0
@onready var head: Node3D = $head
@onready var camera: Camera3D = $head/Camera3D
@onready var start_direction: float = $".".rotation.y
@onready var start_head_look: float  = head.rotation.x
# fov and tilt
@export var max_fov: float = 100.0
@export var fov_smooth_speed: float = 8.0
@onready var base_fov = camera.fov
@onready var base_camera_rotation: float = camera.rotation.z
@onready var camera_base_position: Vector3 = camera.position
@export var camera_tilt_amplification: float = 0.05
@export var camera_tilt_speed: float = 0.1
# camera shake
@export var camera_shake_offset: float = 0.2
@export var camera_shake_speed: float = 50.0
@export var camera_shake_time: float  = 0.2
var camera_shake_timer: float = 0.0
@onready var random_point := Vector2(camera.position.x, camera.position.y)

# horizontal movement
@export_group("horizontal movement")
@export var move_speed: float = 7.0
@export var acceleration: float = 10.0
@export var momentum_decay_ground: float = 6.0 
@export var momentum_decay_air: float = 2.5    
@export var overspeed_steering: float = 2.0 
@export var min_slam_speed: float = move_speed * 1.5

# vertical movement
@export_group("vertical movement")
@export var coyote_time: float = 0.3
var coyote_timer: float = 0.0

@export var gravity: float = 25.0
@export var jump_force: float = 10.0
@export var air_resistance: float = 0.6

# dash
@export_group("dash")
@export var dash_speed: float = 20.0
@export var dash_cooldown: float = 0.74
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO


# misc
@export_group("misc")
@onready var base_head_y = head.position.y
var head_bob_amplitude: float = 0.1
var bob_val: float = 0.0
var starting_position: Vector3 = position
@onready var dash_gain_effect_instance: ColorRect = $CanvasLayer/ColorRect
@onready var dash_gain_effect: ShaderMaterial = dash_gain_effect_instance.material as ShaderMaterial
var did_gain_dash: bool = false
#sky
@export var world_environment: WorldEnvironment
@onready var sky_material: ShaderMaterial = world_environment.environment.sky.sky_material as ShaderMaterial
var sky_speed: float = 0.0
var sky_target_speed: float = 3.0
var sky_phase: float = 0.0

# time
@export var level_timer: Label

#SFX
@export_group("sounds")
@onready var land_sound = $land_sound
@onready var jump_sound = $jump_sound
@onready var dash_sound = $dash_sound
@onready var dash_gain_sound = $dash_gain_sound
@onready var crash_sound = $crash_sound
@onready var run_sound = $run_sound
var jumped: bool = false
var was_on_ground: bool = false
var did_crash: bool = false
var did_dash: bool = false

func _ready() -> void:
	starting_position = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameEvents.time_up.connect(_on_game_time_up)
	was_on_ground = false
	jumped = false
	did_crash = false
	
	
func _unhandled_input(event: InputEvent) -> void:
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-max_angle), deg_to_rad(max_angle))
	
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		

func _physics_process(delta: float) -> void:
	var raw_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backwards")
	var move_dir: Vector3 = transform.basis * Vector3(raw_dir.x, 0, raw_dir.y)
	
	if dash_cooldown_timer <= 0 and not did_gain_dash:
		dash_gain()
		dash_gain_sound.play()
		did_gain_dash = true
	
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0: 
		dash_direction = move_dir if move_dir.length() != 0 else -transform.basis.z
		dash_cooldown_timer = dash_cooldown
		did_gain_dash = false
		dash_sound.play()
		
	
		dash(dash_direction.normalized())
	
	walk(move_dir, delta)
	dash_cooldown_timer -= delta
	
	var speed := Vector2(velocity.x, velocity.z).length()
	
	move_and_slide()
	
	if speed >= min_slam_speed and camera_shake_timer <= 0 and is_on_wall():
		camera_shake_timer = camera_shake_time
		if not did_crash:
			crash_sound.play()
			did_crash = true
	
	did_crash = is_on_wall()
	
	camera_shake(delta)
	
	
	
	var ratio = speed / dash_speed * 2
	ratio = clamp(ratio, 0.0, 2.0)
	var desired_fov = lerp(base_fov, max_fov, ratio)
	#clamp(fov_smooth_speed * delta, 0.0, 1.0)
	camera.fov = lerp(camera.fov, desired_fov, min(fov_smooth_speed * delta, 1))
	
	var camera_tilt := base_camera_rotation + raw_dir.x * -camera_tilt_amplification
	camera.rotation.z = lerp(camera.rotation.z, camera_tilt, delta + ratio/5)
	
	sky_speed = lerp(sky_speed, ratio * sky_target_speed, delta)
	sky_phase += sky_speed
	sky_material.set_shader_parameter("sky_phase", sky_phase * delta / 2)
	
	
	if Input.is_action_just_pressed("respawn"):
		respawn()
	
func walk(move_dir: Vector3, delta: float) -> void:
	var input_vel := Vector2(move_dir.x, move_dir.z) * move_speed
	var horizontal := Vector2(velocity.x, velocity.z)
	var speed := horizontal.length()

	if speed > move_speed + 0.1:
		var decay := momentum_decay_ground if is_on_floor() else momentum_decay_air
		speed = move_toward(speed, move_speed, decay * delta)

		var dir := horizontal.normalized()
		if input_vel != Vector2.ZERO:
			dir = dir.lerp(input_vel.normalized(), overspeed_steering * delta).normalized()
		horizontal = dir * speed
	else:
		var weight: float = acceleration * delta
		if not is_on_floor():
			weight *= air_resistance
		horizontal = horizontal.lerp(input_vel, weight)
	
	if speed > min_slam_speed * 2 and is_on_floor():
		if not run_sound.playing:
			run_sound.play()
			
	else:
		run_sound.stop()
	
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	
	if is_on_floor():
		coyote_timer = coyote_time
		if not was_on_ground:
			land_sound.play()
		
		if Vector2(velocity.x, velocity.z).length() >= 0.3:
			head.position.y = base_head_y + sin(bob_val) * head_bob_amplitude 
			bob_val += delta * 12
		else:
			bob_val = 0.0
			head.position.y = lerp(head.position.y, base_head_y, 0.1)
	else:
		velocity.y -= gravity * delta
		coyote_timer -= delta

	if coyote_timer > 0.0 and Input.is_action_just_pressed("jump"):
		velocity.y = jump_force
		coyote_timer = 0.0
		jump_sound.play()

	if Input.is_action_just_released("jump") and velocity.y > 0:
		velocity.y /= 1.68

	was_on_ground = is_on_floor()

func dash(move_dir: Vector3) -> void:
	velocity.x += move_dir.x * dash_speed
	coyote_timer = 0
	velocity.z += move_dir.z * dash_speed
	
	
func camera_shake(delta: float) -> void:
	var camera_pos := Vector2(camera.position.x, camera.position.y)
	if camera_shake_timer > 0:
		if camera_pos.distance_to(random_point) > 0.2:
			camera.position.x = move_toward(camera.position.x, random_point.x, delta * camera_shake_speed)
			camera.position.y = move_toward(camera.position.y, random_point.y, delta * camera_shake_speed)
		else:
			random_point = Vector2(randf_range(camera_base_position.x - camera_shake_offset, camera_base_position.x + camera_shake_offset), randf_range(camera_base_position.y - camera_shake_offset, camera_base_position.y + camera_shake_offset))
		camera_shake_timer -= delta
	else:
		camera.position.x = move_toward(camera.position.x, camera_base_position.x, delta * camera_shake_speed)
		camera.position.y = move_toward(camera.position.y, camera_base_position.y, delta * camera_shake_speed) 
	
func respawn() -> void:
	global_position = starting_position
	dash_cooldown_timer = 0
	coyote_timer = 0
	camera_shake_timer = 0
	velocity = Vector3.ZERO
	sky_phase = 0.0
	sky_speed = 0.0
	camera.fov = max_fov + 10
	$".".rotation.y = start_direction
	head.rotation.x = start_head_look
	bob_val = 0.0
	camera_shake_timer = 0.0
	if level_timer != null:
		level_timer.timer_reset()

func _on_game_time_up() -> void:
	Transition.reset_level(self)
	if level_timer != null:
		level_timer.timer_reset()



func dash_gain() -> void:
	dash_gain_effect.set_shader_parameter("alpha", 0.7)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(dash_gain_effect, "shader_parameter/alpha", 0.0, 0.15)
