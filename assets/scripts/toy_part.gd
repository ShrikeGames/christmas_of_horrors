extends RigidBody3D
class_name ToyPart

var follow_mouse: bool = false
var auto_attach: bool = false
var target_point: Node3D
@export var toy: bool = true
@export var follow_speed: float = 15.0
@export var max_follow_speed: float = 10.0
@export var held_angular_damping: float = 10.0
var default_gravity_scale: float = 1.0
var current_colour: Color
var past_colours: Array[Color] = []
@export var emits_light: bool = false
var end_trigger:bool = false
var lifetime:float = 0.0
func change_colour(colour: Color):
	if colour == Color.WHITE:
		return
	past_colours.append(colour)
	current_colour = Color(0, 0, 0, 0)
	for c in past_colours:
		current_colour += c
	current_colour /= len(past_colours)
	current_colour.a = 1.0
	for part in self.find_children("*", "MeshInstance3D", true, false):
		var mesh_part: MeshInstance3D = part
		var new_material: StandardMaterial3D = mesh_part.get_surface_override_material(0).duplicate() as StandardMaterial3D
		new_material.albedo_color = current_colour
		if self.emits_light:
			new_material.emission_enabled = true
			new_material.emission = current_colour
		mesh_part.set_surface_override_material(0, new_material)
	Global.coloured_toy_part.emit(self, colour)

func _ready() -> void:
	default_gravity_scale = gravity_scale
	self.body_entered.connect(_body_entered_event)

func _body_entered_event(body:Node) -> void:
	if lifetime > 1.0:
		Global.object_collided.emit(self, body)

func _physics_process(delta: float) -> void:
	if not follow_mouse or not target_point:
		gravity_scale = default_gravity_scale
		return
	gravity_scale = 0.0
	var to_target: Vector3 = target_point.global_position - global_position
	var gain: float = minf(follow_speed, 1.0 / delta)
	linear_velocity = (to_target * gain).limit_length(max_follow_speed)
	angular_velocity = angular_velocity.lerp(Vector3.ZERO, clampf(held_angular_damping * delta, 0.0, 1.0))


func _process(delta: float) -> void:
	lifetime += delta
	if not follow_mouse:
		return
	if target_point:
		if Input.is_action_just_pressed("deactivate"):
			target_point = null
			follow_mouse = false
			Global.dropped_toy_part.emit(self)
	
