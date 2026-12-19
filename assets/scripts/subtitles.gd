extends CenterContainer

@export var subtitles:RichTextLabel
@export var timer:Timer

var heard_dialogue:Array[String] = []

func _ready() -> void:
	Global.display_subtitle.connect(_display_subtitle)

func _display_subtitle(subtitle_text:String, time:float, repeatable:bool = false):
	if not repeatable and subtitle_text in heard_dialogue:
		return
	print("Display subtitle \"%s\" for \"%f\"s"%[subtitle_text, time])
	subtitles.text = subtitle_text
	self.visible = true
	timer.start(time)
	heard_dialogue.append(subtitle_text)

func _on_timer_timeout() -> void:
	self.visible = false
