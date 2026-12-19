extends Node3D
class_name AttachmentPoint

@export var area: Area3D
var is_open: bool = true

func _physics_process(_delta: float) -> void:
	if not is_open:
		return
	for body in area.get_overlapping_bodies():
		var part:ToyPart = body as ToyPart
		if part and (part.follow_mouse or part.auto_attach):
			attach(part)
			return

func attach(part: ToyPart) -> void:
	var host:RigidBody3D = find_host_body()
	if host == null or host == part:
		return
	is_open = false
	part.follow_mouse = false
	part.target_point = null
	part.global_transform = global_transform
	for child in part.get_children():
		if child is CollisionShape3D:
			child.reparent(host)
		else:
			child.reparent(self)
	part.queue_free()
	Global.attached_toy_part.emit(part)

func find_host_body() -> RigidBody3D:
	var node = get_parent()
	while node and not node is RigidBody3D:
		node = node.get_parent()
	return node as RigidBody3D
