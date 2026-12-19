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
# Text, time
signal display_subtitle

var toy_part_0_0:Resource = load("res://assets/scenes/car_base.tscn")
var toy_part_0_1:Resource = load("res://assets/scenes/wheel.tscn")
var toy_part_1_0:Resource = load("res://assets/scenes/elf_base.tscn")
var toy_part_1_1:Resource = load("res://assets/scenes/hat.tscn")
var toy_part_1_2:Resource = load("res://assets/scenes/present.tscn")
var toy_part_2_0:Resource = load("res://assets/scenes/rudolph.tscn")
var toy_part_2_1:Resource = load("res://assets/scenes/ball.tscn")
