extends Node3D

@export var next_part_id: int = 0
@export var tv:TV
@export var request_parts:Array = [
{
	"base": {
		"part": Global.toy_part_0_0,
		"colour": Color.RED,
	},
	"secondary": {
		"part": Global.toy_part_0_1,
		"colour": Color.BLUE,
	}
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
	pass
	
func _update_tv(part_id:int) -> void:
	var base_colour:Color = request_parts[part_id]["base"]["colour"]
	var secondary_colour:Color = request_parts[part_id]["secondary"]["colour"]
	var list_of_parts:Array[ToyPart] = []

	var car:ToyPart = (request_parts[part_id]["base"]["part"] as PackedScene).instantiate()
	car.auto_attach = true
	car.change_colour(base_colour)
	_hold_still(car)
	list_of_parts.append(car)

	for node in car.find_children("*", "Node3D", true, false):
		if not node is AttachmentPoint:
			continue
		var wheel:ToyPart = (request_parts[part_id]["secondary"]["part"] as PackedScene).instantiate()
		wheel.auto_attach = true
		wheel.change_colour(secondary_colour)
		wheel.transform = car.transform * _transform_relative_to(node, car)
		_hold_still(wheel)
		list_of_parts.append(wheel)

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
