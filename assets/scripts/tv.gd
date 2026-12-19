extends Node3D
class_name TV
@export var on_camera_spot: Node3D

func put_on_camera(objects: Array[ToyPart]):
	for child in on_camera_spot.get_children():
		child.queue_free()
	for object in objects:
		on_camera_spot.add_child(object)
