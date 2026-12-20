extends Node3D


var delivered_toys: Array[ToyPart] = []

@export var next_part_id: int = 0
@export var tv: TV
@export var player: Player
@export var ceiling_light: OmniLight3D
@export var sun_light: DirectionalLight3D
@export var shelf: Node3D
@export var final_spawn_spot:Node3D
@export var knife_scale: float = 3.4
@export var knife_rotation: Vector3 = Vector3(-90, 0, 0)
@export var end_scene:String = "res://assets/scenes/end.tscn"

var idle_time:float = -30.0
var times_caught_idle:int = 1

var simple_colours: Array[Color] = [
	Color.RED,
	Color.BLUE,
	Color.GREEN
]
var complex_colours: Array[Color] = [
	Color(1.0, 0.5, 0.0), # Orange
	Color(0.5, 0.0, 1.0), # Purple
	Color(1.0, 1.0, 0.0), # Yellow
	Color(0.0, 1.0, 1.0), # Cyan
	Color(1.0, 0.75, 0.8) # Pink
]
var wheel_colours: Array[Color] = [
	Color.BLUE,
	complex_colours.pick_random(),
	complex_colours.pick_random(),
]
@export var request_parts: Array = [
{
	"base": {
		"part": Global.toy_part_0_0,
		"colour": Color.RED,
	},
	"secondary": [
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[0],
		},
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[0],
		},
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[0],
		},
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[0],
		}
	],
	"position": Vector3(0, 0, -0.228)
},
{
	"base": {
		"part": Global.toy_part_0_0,
		"colour": simple_colours.pick_random(),
	},
	"secondary": [ {
		"part": Global.toy_part_0_1,
		"colour": wheel_colours[1],
	},
	{
		"part": Global.toy_part_0_1,
		"colour": wheel_colours[1],
	},
	{
		"part": Global.toy_part_0_1,
		"colour": wheel_colours[1],
	},
	{
		"part": Global.toy_part_0_1,
		"colour": wheel_colours[1],
	}],
	"position": Vector3(0, 0, -0.228)
},
{
	"base": {
		"part": Global.toy_part_1_0,
		"colour": Color.WHITE,
	},
	"secondary": [ {
		"part": Global.toy_part_1_1,
		"colour": simple_colours.pick_random(),
	},
	{
		"part": Global.toy_part_1_2,
		"colour": simple_colours.pick_random(),
	},
	],
	"position": Vector3(0, -0.05, -0.4)
},
{
	"base": {
		"part": Global.toy_part_2_0,
		"colour": Color.WHITE,
	},
	"secondary": [ {
		"part": Global.toy_part_2_1,
		"colour": simple_colours.pick_random(),
	}],
	"position": Vector3(0, -0.15, -0.92)
},
{
	"base": {
		"part": Global.toy_part_0_0,
		"colour": complex_colours.pick_random(),
	},
	"secondary": [
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[2],
		},
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[2],
		},
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[2],
		},
		{
			"part": Global.toy_part_0_1,
			"colour": wheel_colours[2],
		}
	],
	"position": Vector3(0, 0, -0.228)
},
{
	"base": {
		"part": Global.toy_part_1_0,
		"colour": Color.WHITE,
	},
	"secondary": [ {
		"part": Global.toy_part_1_1,
		"colour": complex_colours.pick_random(),
	},
	{
		"part": Global.toy_part_1_2,
		"colour": simple_colours.pick_random(),
	},
	],
	"position": Vector3(0, -0.05, -0.4)
}
]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.coloured_toy_part.connect(_coloured_toy_part)
	Global.attached_toy_part.connect(_attached_toy_part)
	Global.picked_up_toy_part.connect(_picked_up_toy_part)
	Global.dropped_toy_part.connect(_dropped_toy_part)
	Global.delivered_toy_part.connect(_delivered_toy_part)
	Global.trigger_event.connect(_trigger_event)
	Global.object_collided.connect(_object_collided)
	_update_tv(next_part_id)
	print(Global.save_data["settings"]["toggles"]["tutorial"])
	if Global.save_data["settings"]["toggles"]["tutorial"] == 1:
		Global.play_voice_line.emit(["shift_start", "shift_start_2", "tut_step_1"])
	else:
		Global.play_voice_line.emit(["shift_start", "tut_skip"])
	
func _trigger_event(event_id: int):
	if event_id == 3:
		var far_away: Vector3 = Vector3(6.0, 2.0, -20.0)
		_play_sfx("scream", far_away)
		await get_tree().create_timer(1.2).timeout
		_play_sfx("explosion", far_away, 0.0, 0.6)
		await get_tree().create_timer(3.0).timeout
		Global.play_voice_line.emit(["event_1"])
	elif event_id == 2:
		# whispering from the shelf of toys
		_play_sfx("whispers", shelf.global_position, -8.0, 1.0, 6.0)
		await get_tree().create_timer(7.0).timeout
		Global.play_voice_line.emit(["event_2"])
	elif event_id == 1:
		_play_sfx("flicker", ceiling_light.global_position, 0.0, 1.0, 3.0)
		await _flicker_lights(3.0)
	elif event_id == 4:
		var elf: ToyPart = _spawn_knife_elf()
		_play_sfx("sting", elf.global_position, -6.0, 1.4, 2.0)
		_play_sfx("flicker", ceiling_light.global_position, 0.0, 1.0, 3.0)
		await _flicker_lights(10.0)

func _play_sfx(key: String, at: Vector3, volume_db: float = 0.0, pitch: float = 1.0, duration: float = 0.0) -> void:
	var sfx: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	sfx.stream = load(Global.sfx[key])
	sfx.bus = &"SFX"
	sfx.volume_db = volume_db
	sfx.pitch_scale = pitch
	add_child(sfx)
	sfx.global_position = at
	sfx.finished.connect(sfx.queue_free)
	if duration > 0.0:
		# cut long recordings short
		get_tree().create_timer(duration).timeout.connect(sfx.queue_free)
	sfx.play()

func _flicker_lights(duration: float) -> void:
	var lights: Array[Light3D] = [ceiling_light, sun_light]
	var elapsed: float = 0.0
	while elapsed < duration:
		for light in lights:
			light.visible = not light.visible
		var wait: float = randf_range(0.03, 0.25)
		await get_tree().create_timer(wait).timeout
		elapsed += wait
	for light in lights:
		light.visible = true

func _spawn_knife_elf() -> ToyPart:
	var elf: ToyPart = (Global.toy_part_1_0 as PackedScene).instantiate()
	elf.end_trigger = true
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	hand.bone_name = "mixamorig_RightHand"
	elf.get_node("elf/elf2/Armature/Skeleton3D").add_child(hand)
	var knife: Node3D = (Global.knife as PackedScene).instantiate()
	knife.scale = Vector3.ONE * knife_scale
	knife.rotation_degrees = knife_rotation
	knife.position.y+=0.4
	hand.add_child(knife)
	add_child(elf)
	var behind: Vector3 = player.global_basis.z
	behind.y = 0.0
	var spawn: Vector3 = final_spawn_spot.global_position
	elf.global_position = spawn + Vector3.UP * 0.3
	elf.look_at(Vector3(player.global_position.x, elf.global_position.y, player.global_position.z), Vector3.UP, true)
	return elf

	
func _coloured_toy_part(toy_part: ToyPart, colour: Color):
	if toy_part.auto_attach:
		return
	idle_time = 0.0
	print("_coloured_toy_part ", toy_part, colour)
	_play_sfx("splash_%d"%[randi_range(1,6)], toy_part.global_position)
	if Global.save_data["settings"]["toggles"]["tutorial"]:
		Global.play_voice_line.emit(["tut_step_2", "tut_step_3"])
	
	if Global.save_data["toys_delivered"] >= 5 and not Global.save_data["events"]["4"]:
		Global.trigger_event.emit(4)
		Global.save_data["events"]["4"] = true
	elif Global.save_data["toys_delivered"] >= 1 and not Global.save_data["events"]["c1"]:
		Global.play_voice_line.emit(["colour_1"])
		Global.save_data["events"]["c1"] = true
	elif Global.save_data["toys_delivered"] >= 2 and Global.save_data["events"]["c1"] and not Global.save_data["events"]["c2"]:
		Global.play_voice_line.emit(["colour_2"])
		Global.save_data["events"]["c2"] = true
	elif Global.save_data["toys_delivered"] >= 3 and Global.save_data["events"]["c2"] and not Global.save_data["events"]["c3"]:
		Global.play_voice_line.emit(["colour_3"])
		Global.save_data["events"]["c3"] = true
	

func _attached_toy_part(toy_part: ToyPart):
	if toy_part.auto_attach:
		return
	idle_time = 0.0
	print("_attached_toy_part ", toy_part)
	pass
	
func _picked_up_toy_part(toy_part: ToyPart):
	print("_picked_up_toy_part ", toy_part)
	idle_time = 0.0
	if Global.save_data["toys_delivered"] >= 3 and not Global.save_data["events"]["3"]:
		Global.trigger_event.emit(3)
		Global.save_data["events"]["3"] = true
	if toy_part.end_trigger:
		get_tree().change_scene_to_file(end_scene)
	pass
	
func _dropped_toy_part(toy_part: ToyPart):
	print("_dropped_toy_part ", toy_part)
	idle_time = 0.0
	pass
	
func _delivered_toy_part(toy_part: ToyPart):
	print("_delivered_toy_part ", toy_part)
	idle_time = 0.0
	next_part_id = wrapi(next_part_id + 1, 0, len(request_parts))
	_update_tv(next_part_id)
	if Global.save_data["settings"]["toggles"]["tutorial"]:
		Global.play_voice_line.emit(["tut_step_4", "tut_step_5"])
	
	Global.save_data["toys_delivered"] += 1
	if Global.save_data["toys_delivered"] >= 2 and not Global.save_data["events"]["1"]:
		Global.trigger_event.emit(1)
		Global.save_data["events"]["1"] = true
	elif Global.save_data["toys_delivered"] >= 4 and not Global.save_data["events"]["2"]:
		Global.trigger_event.emit(2)
		Global.save_data["events"]["2"] = true
	elif Global.save_data["toys_delivered"] >= 2 and not Global.save_data["events"]["d1"]:
		Global.play_voice_line.emit(["delivery_1"])
		Global.save_data["events"]["d1"] = true
	elif Global.save_data["toys_delivered"] >= 3 and Global.save_data["events"]["d1"] and not Global.save_data["events"]["d2"]:
		Global.play_voice_line.emit(["delivery_2"])
		Global.save_data["events"]["d2"] = true
	elif Global.save_data["toys_delivered"] >= 4 and Global.save_data["events"]["d2"] and not Global.save_data["events"]["d3"]:
		Global.play_voice_line.emit(["delivery_3"])
		Global.save_data["events"]["d3"] = true
	
	
func _on_delivery_area_body_entered(body: Node3D) -> void:
	if not body is ToyPart:
		return
	idle_time = 0.0
	if not body.toy:
		print("tried to deliver non toy")
		Global.play_voice_line.emit(["non_toy"])
		return
	if body in delivered_toys:
		print("tried to deliver same toy twice")
		Global.play_voice_line.emit(["duplicate_toy"])
		return
	delivered_toys.append(body)
	Global.delivered_toy_part.emit(body)
	

func _update_tv(part_id: int) -> void:
	var base_colour: Color = request_parts[part_id]["base"]["colour"]
	
	var list_of_parts: Array[ToyPart] = []
	var new_position: Vector3 = request_parts[part_id]["position"]
	tv.on_camera_spot.position = new_position
	var car: ToyPart = (request_parts[part_id]["base"]["part"] as PackedScene).instantiate()
	car.auto_attach = true
	car.change_colour(base_colour)
	_hold_still(car)
	list_of_parts.append(car)
	var secondary_id: int = 0
	for node in car.find_children("*", "Node3D", true, false):
		if not node is AttachmentPoint:
			continue
		var wheel: ToyPart = (request_parts[part_id]["secondary"][secondary_id]["part"] as PackedScene).instantiate()
		var secondary_colour: Color = request_parts[part_id]["secondary"][secondary_id]["colour"]
		wheel.auto_attach = true
		wheel.change_colour(secondary_colour)
		wheel.transform = car.transform * _transform_relative_to(node, car)
		_hold_still(wheel)
		list_of_parts.append(wheel)
		secondary_id = wrapi(secondary_id + 1, 0, len(request_parts[part_id]["secondary"]))
		

	tv.put_on_camera(list_of_parts)

func _hold_still(part: ToyPart) -> void:
	part.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	part.freeze = true

func _transform_relative_to(node: Node3D, ancestor: Node3D) -> Transform3D:
	var result: Transform3D = Transform3D.IDENTITY
	var current: Node3D = node
	while current and current != ancestor:
		result = current.transform * result
		current = current.get_parent() as Node3D
	return result
	
func _process(delta: float) -> void:
	idle_time += delta
	if idle_time >= 30.0:
		times_caught_idle +=1
		if times_caught_idle >= 1 and not Global.save_data["events"]["i1"]:
			Global.play_voice_line.emit(["idle_1"])
			Global.save_data["events"]["i1"] = true
		elif times_caught_idle >= 2 and Global.save_data["events"]["i1"] and not Global.save_data["events"]["i2"]:
			Global.play_voice_line.emit(["idle_2"])
			Global.save_data["events"]["21"] = true
		# grace period
		idle_time = -30.0
		
func _object_collided(toy:RigidBody3D, _body:Node):
	_play_sfx("clack_%d"%[randi_range(1,6)], toy.global_position, -30.0)
