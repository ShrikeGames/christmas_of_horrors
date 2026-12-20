extends Node3D

@export var second_hand:Node3D


func _on_timer_timeout() -> void:
	second_hand.rotate(Vector3(0,1,0),-deg_to_rad(6))
