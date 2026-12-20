extends CenterContainer

@export var subtitles:RichTextLabel
@export var timer:Timer

var heard_dialogue:Array[String] = []

func _ready() -> void:
	Global.display_subtitle.connect(_display_subtitle)

func _display_subtitle(key:String, time:float, repeatable:bool = false):
	var subtitle_text:String = Global.dialogue[key]["subtitle"]
	if not repeatable and key in heard_dialogue:
		return
	print("Display subtitle \"%s\" for \"%f\"s"%[subtitle_text, time])
	subtitles.text = subtitle_text
	self.visible = true
	timer.start(time)
	heard_dialogue.append(key)

func _on_timer_timeout() -> void:
	self.visible = false
