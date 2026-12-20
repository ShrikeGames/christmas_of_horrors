extends CharacterBody3D
class_name Player

const SPEED: float = 1.5
const MOUSE_TURN: float = 0.05
var mouse_sensitivity: float = 0.15
@export var turn_vertical_min: float = -1.5
@export var turn_vertical_max: float = 0.65
var target_distance: float = 1.0
@export var min_hold_distance: float = 0.65
@export var max_hold_distance: float = 1.5
@export var scroll_step: float = 0.1

@export var head: Node3D
@export var raycast: RayCast3D
@export var target_point: Node3D
@export var capture_mouse:bool = true

func _ready() -> void:
	self.mouse_sensitivity = Global.save_data["settings"]["controls"]["mouse_sens"]
	if capture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Global.mouse_sens_changed.connect(_mouse_sens_changed)

func _mouse_sens_changed(sens:float) -> void:
	mouse_sensitivity = sens

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("scroll_up"):
		set_hold_distance(target_distance + scroll_step)
		return
	if event.is_action_pressed("scroll_down"):
		set_hold_distance(target_distance - scroll_step)
		return
	if not event is InputEventMouseMotion:
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: Vector2 = (event as InputEventMouseMotion).relative * MOUSE_TURN * mouse_sensitivity
		self.rotation.y -= motion.x
		var pitch: float = motion.y * -1.0
		self.head.rotation.x = clampf(self.head.rotation.x + pitch, self.turn_vertical_min, self.turn_vertical_max)
	
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("activate"):
		if raycast.is_colliding() and is_instance_of(raycast.get_collider(), ToyPart):
			var toy_part: ToyPart = raycast.get_collider()
			set_hold_distance((toy_part.global_position - target_point.get_parent_node_3d().global_position).length())
			toy_part.target_point = target_point
			toy_part.follow_mouse = true
			Global.picked_up_toy_part.emit(toy_part)
	if Input.is_action_just_pressed("toggle_mouse"):
		Global.toggle_menu.emit()
	
func set_hold_distance(distance: float) -> void:
	target_distance = clampf(distance, min_hold_distance, max_hold_distance)
	target_point.position = Vector3(0.0, 0.0, -target_distance)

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
