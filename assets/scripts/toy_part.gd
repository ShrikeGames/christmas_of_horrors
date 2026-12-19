extends RigidBody3D
class_name ToyPart

var follow_mouse:bool = false
var target_point:Node3D
const strength:float = 15.0
var current_colour:Color

func change_colour(colour:Color):
	current_colour = (current_colour + colour) * 0.5
	for part in self.find_children("*", "MeshInstance3D", true):
		var mesh_part:MeshInstance3D = part
		var new_material:StandardMaterial3D = mesh_part.get_surface_override_material(0).duplicate() as StandardMaterial3D
		new_material.albedo_color = current_colour
		mesh_part.set_surface_override_material(0, new_material)

func _physics_process(_delta: float) -> void:
	if not follow_mouse:
		return
	if target_point:
		self.global_position = self.target_point.global_position
		#var distance:Vector3 = (self.target_point.global_position - self.global_position)
		#if abs(distance.length()) > 0.15:
			#var force:Vector3 = (distance).normalized() * strength
			#force.y *= 2.0
			#apply_central_force(force)
		

func _process(_delta: float) -> void:
	if not follow_mouse:
		return
	if target_point:
		if Input.is_action_just_pressed("deactivate"):
			target_point = null
			follow_mouse = false
		
	
