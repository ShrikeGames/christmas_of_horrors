extends CharacterBody3D
class_name Player

const SPEED:float = 3.0
const MOUSE_TURN:float = 0.05
@export var mouse_sensitivity:float = 0.15
@export var turn_vertical_min: float = -1.5
@export var turn_vertical_max: float = 0.65
var target_distance_percentage:float = 1.0
var target_distance:float = 1.0

@export var head:Node3D
@export var raycast:RayCast3D
@export var target_point:Node3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	
	if not event is InputEventMouseMotion:
		return
	var motion: Vector2 = (event as InputEventMouseMotion).relative * MOUSE_TURN * mouse_sensitivity
	self.rotation.y -= motion.x
	var pitch: float = motion.y * -1.0
	self.head.rotation.x = clampf(self.head.rotation.x + pitch, self.turn_vertical_min, self.turn_vertical_max)
	
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("activate"):
		if raycast.is_colliding() and is_instance_of(raycast.get_collider(), ToyPart):
			var toy_part:ToyPart = raycast.get_collider()
			target_point.global_position = toy_part.global_position
			target_distance = (target_point.global_position - self.head.global_position).length()
			target_distance_percentage = 1.0
			#print(self.head.global_basis.z.normalized())
			#target_point.global_position = -self.head.global_basis.z.normalized() * target_distance * target_distance_percentage
			#print(target_distance)
			toy_part.target_point = target_point
			toy_part.follow_mouse = true
	#if Input.is_action_just_pressed("scroll_up"):
		#target_distance_percentage = clampf(target_distance_percentage+0.1, 0.2, 1.2)
		#target_point.global_position = -self.head.global_basis.z.normalized() * target_distance * target_distance_percentage
		#
	#if Input.is_action_just_pressed("scroll_down"):
		#target_distance_percentage = clampf(target_distance_percentage-0.1, 0.2, 1.2)
		#target_point.global_position = -self.head.global_basis.z.normalized() * target_distance * target_distance_percentage
		#
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()
