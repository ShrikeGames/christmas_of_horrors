extends Node3D
class_name AttachmentPoint

var is_open:bool = true

func _on_area_3d_body_entered(body: Node3D) -> void:
	if not is_open:
		return
	# check the type of the object is what we expect
	# remove it and add it as child here and set is_open true
	if is_instance_of(body, ToyPart):
		var rigid_body:ToyPart = body as ToyPart
		if rigid_body.follow_mouse:
			print(body)
			rigid_body.global_position = self.global_position
			is_open = false
			rigid_body.target_point = null
			rigid_body.follow_mouse = false
			self.add_child(rigid_body.duplicate())
			rigid_body.queue_free()
