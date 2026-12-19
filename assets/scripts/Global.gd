extends Node

# ToyPart, Color
signal coloured_toy_part
# ToyPart
signal attached_toy_part
# ToyPart
signal picked_up_toy_part
# ToyPart
signal dropped_toy_part
# ToyPart
signal delivered_toy_part

var toy_part_0_0:Resource = load("res://assets/scenes/car_base.tscn")
var toy_part_0_1:Resource = load("res://assets/scenes/wheel.tscn")
