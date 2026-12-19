extends Node3D


var delivered_toys:Array[ToyPart] = []

@export var next_part_id: int = 0
@export var tv:TV
@export var request_parts:Array = [
{
	"base": {
		"part": Global.toy_part_0_0,
		"colour": Color.RED,
	},
	"secondary": [
		{
			"part": Global.toy_part_0_1,
			"colour": Color.BLUE,
		},
		{
			"part": Global.toy_part_0_1,
			"colour": Color.BLUE,
		},
		{
			"part": Global.toy_part_0_1,
			"colour": Color.BLUE,
		},
		{
			"part": Global.toy_part_0_1,
			"colour": Color.BLUE,
		}
	],
	"position": Vector3(0,0,-0.228)
},
{
	"base": {
		"part": Global.toy_part_0_0,
		"colour": Color.PURPLE,
	},
	"secondary": [{
		"part": Global.toy_part_0_1,
		"colour": Color.RED,
	},
	{
		"part": Global.toy_part_0_1,
		"colour": Color.RED,
	},
	{
		"part": Global.toy_part_0_1,
		"colour": Color.RED,
	},
	{
		"part": Global.toy_part_0_1,
		"colour": Color.RED,
	}],
	"position": Vector3(0,0,-0.228)
},
{
	"base": {
		"part": Global.toy_part_1_0,
		"colour": Color.WHITE,
	},
	"secondary": [{
		"part": Global.toy_part_1_1,
		"colour": Color.GREEN,
	},
	{
		"part": Global.toy_part_1_2,
		"colour": Color.WHITE,
	},
	],
	"position": Vector3(0,-0.05,-0.4)
},
{
	"base": {
		"part": Global.toy_part_2_0,
		"colour": Color.WHITE,
	},
	"secondary": [{
		"part": Global.toy_part_2_1,
		"colour": Color.RED,
	}],
	"position": Vector3(0,-0.15,-0.92)
}
]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.coloured_toy_part.connect(_coloured_toy_part)
	Global.attached_toy_part.connect(_attached_toy_part)
	Global.picked_up_toy_part.connect(_picked_up_toy_part)
	Global.dropped_toy_part.connect(_dropped_toy_part)
	Global.delivered_toy_part.connect(_delivered_toy_part)
	_update_tv(next_part_id)

func _coloured_toy_part(toy_part:ToyPart, colour:Color):
	if toy_part.auto_attach:
		return
	
	print("_coloured_toy_part ", toy_part, colour)
	pass

func _attached_toy_part(toy_part:ToyPart):
	if toy_part.auto_attach:
		return
	
	print("_attached_toy_part ", toy_part)
	pass
	
func _picked_up_toy_part(toy_part:ToyPart):
	print("_picked_up_toy_part ", toy_part)
	pass
	
func _dropped_toy_part(toy_part:ToyPart):
	print("_dropped_toy_part ", toy_part)
	pass
	
func _delivered_toy_part(toy_part:ToyPart):
	print("_delivered_toy_part ", toy_part)
	next_part_id = wrapi(next_part_id+1, 0, len(request_parts))
	_update_tv(next_part_id)
	
func _on_delivery_area_body_entered(body: Node3D) -> void:
	if not body is ToyPart:
		return
	
	if not body.toy:
		print("tried to deliver non toy")
		Global.display_subtitle.emit("Please only put completed Toys in the delivery box. Your actions have noted and will be reflected in your final report.", 4.0)
		# TODO have voice line play if they do this
		return
	if body in delivered_toys:
		print("tried to deliver same toy twice")
		Global.display_subtitle.emit("Your attempts to game the system by delivering the same toy twice is noted and will be reflected in your final report.", 4.0)
		# TODO have voice line play if they do this
		return
	delivered_toys.append(body)
	Global.delivered_toy_part.emit(body)

func _update_tv(part_id:int) -> void:
	var base_colour:Color = request_parts[part_id]["base"]["colour"]
	
	var list_of_parts:Array[ToyPart] = []
	var new_position:Vector3 =  request_parts[part_id]["position"]
	tv.on_camera_spot.position = new_position
	var car:ToyPart = (request_parts[part_id]["base"]["part"] as PackedScene).instantiate()
	car.auto_attach = true
	car.change_colour(base_colour)
	_hold_still(car)
	list_of_parts.append(car)
	var secondary_id:int = 0
	for node in car.find_children("*", "Node3D", true, false):
		if not node is AttachmentPoint:
			continue
		var wheel:ToyPart = (request_parts[part_id]["secondary"][secondary_id]["part"] as PackedScene).instantiate()
		var secondary_colour:Color = request_parts[part_id]["secondary"][secondary_id]["colour"]
		wheel.auto_attach = true
		wheel.change_colour(secondary_colour)
		wheel.transform = car.transform * _transform_relative_to(node, car)
		_hold_still(wheel)
		list_of_parts.append(wheel)
		secondary_id = wrapi(secondary_id+1,0,len(request_parts[part_id]["secondary"]))
		

	tv.put_on_camera(list_of_parts)

func _hold_still(part:ToyPart) -> void:
	part.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	part.freeze = true

func _transform_relative_to(node:Node3D, ancestor:Node3D) -> Transform3D:
	var result:Transform3D = Transform3D.IDENTITY
	var current:Node3D = node
	while current and current != ancestor:
		result = current.transform * result
		current = current.get_parent() as Node3D
	return result
