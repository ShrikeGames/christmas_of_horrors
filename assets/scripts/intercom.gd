extends RigidBody3D
class_name Intercom

@export var player: Player
@export var eye: Node3D
@export var voice_audio_player: AudioStreamPlayer3D
@export var wander_min: Vector2 = Vector2(-2.8, -2.6)
@export var wander_max: Vector2 = Vector2(2.8, 2.6)
@export var wander_radius: float = 1.5
@export var move_speed: float = 0.6
@export var arrive_gain: float = 1.5
@export var linger_time: Vector2 = Vector2(1.5, 4.0)
@export var bob_height: float = 0.1
@export var bob_speed: float = 2.5
@export var turn_speed: float = 4.0

var hover_height: float
var wander_target: Vector3
var linger_timer: float = 0.0
var bob_time: float = 0.0
var heard_dialogue:Array[String] = []
var queued_dialogue:Array[String] = []
var times_attacked:int = 0

func _ready() -> void:
	gravity_scale = 0.0
	lock_rotation = true
	hover_height = global_position.y
	wander_target = global_position
	bob_time = randf() * TAU
	Global.play_voice_line.connect(_play_voice_line)

func _play_voice_line(keys: Array, repeatable:bool = false):
	for key in keys:
		if (not repeatable and key in heard_dialogue) or key in heard_dialogue:
			continue
		
		heard_dialogue.append(key)
		if not voice_audio_player.playing:
			_start_voice_line(key)
		elif key not in queued_dialogue:
			queued_dialogue.append(key)
		
func _start_voice_line(key:String):
	voice_audio_player.stream = load(Global.dialogue[key]["voice_line"])
	voice_audio_player.play()
	Global.display_subtitle.emit(key, voice_audio_player.stream.get_length())

func _physics_process(delta: float) -> void:
	bob_time += delta
	var to_target: Vector3 = wander_target - global_position
	to_target.y = 0.0
	if to_target.length() < 0.1:
		linger_timer -= delta
		if linger_timer <= 0.0:
			pick_new_target()
	var new_velocity: Vector3 = (to_target * arrive_gain).limit_length(move_speed)
	var target_y: float = hover_height + sin(bob_time * bob_speed) * bob_height
	new_velocity.y = (target_y - global_position.y) * 4.0
	linear_velocity = new_velocity

func _process(delta: float) -> void:
	if player == null or eye == null:
		return
	var to_player: Vector3 = player.head.global_position - eye.global_position
	if to_player.length_squared() < 0.0001 or absf(to_player.normalized().dot(Vector3.UP)) > 0.999:
		return
	var target_rotation: Quaternion = Basis.looking_at(to_player, Vector3.UP, true).get_rotation_quaternion()
	var current_rotation: Quaternion = eye.global_basis.get_rotation_quaternion()
	var weight: float = 1.0 - exp(-turn_speed * delta)
	eye.global_basis = Basis(current_rotation.slerp(target_rotation, weight))

func pick_new_target() -> void:
	linger_timer = randf_range(linger_time.x, linger_time.y)
	var centre: Vector3 = player.global_position if player else global_position
	var offset: Vector2 = Vector2.from_angle(randf() * TAU) * randf() * wander_radius
	wander_target = Vector3(
		clampf(centre.x + offset.x, wander_min.x, wander_max.x),
		hover_height,
		clampf(centre.z + offset.y, wander_min.y, wander_max.y)
	)

func _completed(key):
	return key in heard_dialogue and not key in queued_dialogue

func _on_audio_stream_player_3d_finished() -> void:
	if "tut_step_2" in queued_dialogue and not _completed("tut_step_1"):
		if Global.save_data["settings"]["toggles"]["tutorial"]:
			queued_dialogue = []
			Global.play_voice_line.emit(["tut_skip"])
			Global.save_data["toys_delivered"] += 1
			Global.save_data["settings"]["toggles"]["tutorial"] = 0
		return
	
	if len(queued_dialogue) > 0:
		_start_voice_line(queued_dialogue.pop_front())
	else:
		voice_audio_player.stop()



func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is ToyPart:
		times_attacked += 1
		if times_attacked == 1:
			Global.play_voice_line.emit(["intercom_hit_1"])
		elif times_attacked == 2:
			Global.play_voice_line.emit(["intercom_hit_2"])
		elif times_attacked == 3:
			Global.play_voice_line.emit(["intercom_hit_3"])
	
