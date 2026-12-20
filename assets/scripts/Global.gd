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
# String key, time
signal display_subtitle
# Array[String] keys
signal play_voice_line
# int id
signal trigger_event

signal toggle_menu
# float sens
signal mouse_sens_changed

# RigidBody3D Node
signal object_collided

var save_file_location: String = "user://save_data_v4.json"
var CHEVRON_LEFT:String = "<"
var CHEVRON_RIGHT:String = ">"

var toy_part_0_0: Resource = load("res://assets/scenes/car_base.tscn")
var toy_part_0_1: Resource = load("res://assets/scenes/wheel.tscn")
var toy_part_1_0: Resource = load("res://assets/scenes/elf_base.tscn")
var toy_part_1_1: Resource = load("res://assets/scenes/hat.tscn")
var toy_part_1_2: Resource = load("res://assets/scenes/present.tscn")
var toy_part_2_0: Resource = load("res://assets/scenes/rudolph.tscn")
var toy_part_2_1: Resource = load("res://assets/scenes/ball.tscn")
var knife: Resource = load("res://assets/models/knife.glb")

var dialogue: Dictionary = {
	"shift_start": {
		"subtitle": "Hello, welcome to Toys4Us. It's almost Christmas so I'm so glad we can have you fill in.",
		"voice_line": "res://assets/audio/dialogue/shift_start.wav",
	},
	"shift_start_2": {
		"subtitle": "Don't worry I'll walk you through the process one step at a time.",
		"voice_line": "res://assets/audio/dialogue/shift_start_2.wav",
	},
	"tut_skip": {
		"subtitle": "Well aren't we eager? It's almost like you've done this before. I'll leave you to your work then.",
		"voice_line": "res://assets/audio/dialogue/tut_skip.wav",
	},
	"tut_step_1": {
		"subtitle": "First grab the main body of the wooden car on your right then paint it Red using the buckets on the left.",
		"voice_line": "res://assets/audio/dialogue/tut_step_1.wav",
	},
	"tut_step_2": {
		"subtitle": "Very good! Now place it on the desk in the middle and do the same for the wheels. You can see what colours they should be on the television.",
		"voice_line": "res://assets/audio/dialogue/tut_step_2.wav",
	},
	"tut_step_3": {
		"subtitle": "Now you may assemble the parts together. Snap the wheels onto the main body and then drop it in the Yellow star box for delivery, and you'll be done.",
		"voice_line": "res://assets/audio/dialogue/tut_step_3.wav",
	},
	"tut_step_4": {
		"subtitle": "Fantastic! Now a new toy for your build is shown on the television. Paint, assemble, deliver. It's really that simple.",
		"voice_line": "res://assets/audio/dialogue/tut_step_4.wav",
	},
	"tut_step_5": {
		"subtitle": "At the end of the shift your performance will be graded, and we expect big things from you.",
		"voice_line": "res://assets/audio/dialogue/tut_step_5.wav",
	},
	"non_toy": {
		"subtitle": "I'm afraid we only accept toys in the delivery box. This will negatively affect your final report.",
		"voice_line": "res://assets/audio/dialogue/non_toy.wav",
	},
	"duplicate_toy": {
		"subtitle": "You must think you are sooo clever. No, you cannot simply place the same toy in the box over and over. This behaviour will be noted in your final report.",
		"voice_line": "res://assets/audio/dialogue/duplicate_toy.wav",
	},
	"event_1": {
		"subtitle": "Please ignore any screams, or explosions you may hear. I assure you everything is fine.",
		"voice_line": "res://assets/audio/dialogue/event_1.wav",
	},
	"event_2": {
		"subtitle": "Do not under any circumstance listen to any toys you believe to be talking. It is a fairly common symptom of stress.",
		"voice_line": "res://assets/audio/dialogue/event_2.wav",
	},
	"delivery_1": {
		"subtitle": "Oh... are you sure that's correct?",
		"voice_line": "res://assets/audio/dialogue/delivery_1.wav",
	},
	"delivery_2": {
		"subtitle": "Well, no pressure but 38% of employees have already finished 4 complete toys by now.",
		"voice_line": "res://assets/audio/dialogue/delivery_2.wav",
	},
	"delivery_3": {
		"subtitle": "I'm sure at least some poor child will enjoy that one.",
		"voice_line": "res://assets/audio/dialogue/delivery_3.wav",
	},
	"colour_1": {
		"subtitle": "Lovely colour choice, although I cannot tell if you're colour blind or not.",
		"voice_line": "res://assets/audio/dialogue/colour_1.wav",
	},
	"colour_2": {
		"subtitle": "Before I comment any further I'll let you cook.",
		"voice_line": "res://assets/audio/dialogue/colour_2.wav",
	},
	"colour_3": {
		"subtitle": "Don't mind me, I'm just taking notes.",
		"voice_line": "res://assets/audio/dialogue/colour_3.wav",
	},
	"idle_1": {
		"subtitle": "I can't help but notice you're not doing anything. Are you unwell?",
		"voice_line": "res://assets/audio/dialogue/idle_1.wav",
	},
	"idle_2": {
		"subtitle": "And so Employee 67-213 proceeded to do absolutely nothing of value to anyone. Oh, sorry I was bored and got narrating.",
		"voice_line": "res://assets/audio/dialogue/idle_2.wav",
	},
	"intercom_hit_1": {
		"subtitle": "Kindly watch where you are swinging those around, you hit me.",
		"voice_line": "res://assets/audio/dialogue/intercom_hit_1.wav",
	},
	"intercom_hit_2": {
		"subtitle": "Now now this is the second time. Little Timmy is going to get punished if you keep this up.",
		"voice_line": "res://assets/audio/dialogue/intercom_hit_2.wav",
	},
	"intercom_hit_3": {
		"subtitle": "It is clear to me you are intentionally assaulting me. At this rate you will not have a family to return to this Christmas.",
		"voice_line": "res://assets/audio/dialogue/intercom_hit_3.wav",
	}
	
}
var sfx: Dictionary = {
	"scream": "res://assets/audio/sfx/universfield-scared-woman-scream-191977.mp3",
	"explosion": "res://assets/audio/sfx/universfield-cartoon-explosion-567193.mp3",
	"whispers": "res://assets/audio/sfx/fadingembersaudio-creepy-female-ghost-whispers-430175.mp3",
	"flicker": "res://assets/audio/sfx/freesound_community-flickeringlight-90411.mp3",
	"footsteps": "res://assets/audio/sfx/freesound_community-footsteps-on-wood-floor-14735.mp3",
	"sting": "res://assets/audio/sfx/u_903n3qx7rq-dramatic-sting-118943.mp3",
	"clack_1": "res://assets/audio/sfx/clack_1.wav",
	"clack_2": "res://assets/audio/sfx/clack_2.wav",
	"clack_3": "res://assets/audio/sfx/clack_3.wav",
	"clack_4": "res://assets/audio/sfx/clack_4.wav",
	"clack_5": "res://assets/audio/sfx/clack_5.wav",
	"clack_6": "res://assets/audio/sfx/clack_6.wav",
	"splash_1": "res://assets/audio/sfx/splash_1.wav",
	"splash_2": "res://assets/audio/sfx/splash_2.wav",
	"splash_3": "res://assets/audio/sfx/splash_3.wav",
	"splash_4": "res://assets/audio/sfx/splash_4.wav",
	"splash_5": "res://assets/audio/sfx/splash_5.wav",
	"splash_6": "res://assets/audio/sfx/splash_6.wav"
	
}

var DEFAULT_SAVE_DATA:Dictionary = {
	"toys_delivered": 0,
	"tutorial_steps_completed": 0,
	"events": {
		"1": false,
		"2": false,
		"3": false,
		"4": false,
		"5": false,
		"6": false,
		"d1": false,
		"d2": false,
		"d3": false,
		"c1": false,
		"c2": false,
		"c3": false,
		"i1": false,
		"i2": false
		
	},
	"settings": {
		"toggles": {
			"difficulty": 1,
			"tutorial": 1,
			"mode": 0,
		},
		"controls": {
			"mouse_sens": 0.05
		},
		"audio": {
			"volume": {
				"Master": 90.0,
				"UI": 90.0,
				"Music": 50.0,
				"SFX": 90.0,
				"Voice": 90.0
			}
		}
	},
	"game": {
		"started": false
	}
}
var save_data:Dictionary = DEFAULT_SAVE_DATA.duplicate(true)

func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json_string = FileAccess.get_file_as_string(path)
	var json_dict = JSON.parse_string(json_string)
	
	return json_dict

func save() -> void:
	var json_string := JSON.stringify(save_data)
	# We will need to open/create a new file for this data string
	var file_access := FileAccess.open(save_file_location, FileAccess.WRITE)
	if not file_access:
		print("An error happened while saving data: ", FileAccess.get_open_error())
		return
	file_access.store_line(json_string)
	file_access.close()

func load() -> void:
	var saved_json: Dictionary = read_json(save_file_location)
	if not saved_json.is_empty():
		save_data = saved_json

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
