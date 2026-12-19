extends Area3D

@export var colour:Color = Color()



func _on_body_entered(body: Node3D) -> void:
	if is_instance_of(body, ToyPart):
		body.change_colour(colour)
