extends RichTextLabel


@export var slider:HSlider
@export var audio_stream_player:AudioStreamPlayer
@export var chevrons:Node2D
var audio_playback:AudioStreamPlaybackInteractive

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_prepare_audio()
	slider.value_changed.connect(_slider_value_changed)
	Global.load()
	slider.value = Global.save_data.get("settings", {}).get("controls", {}).get("mouse_sens", 0.05) * 100.0
	chevrons.visible = false

func _prepare_audio() -> void:
	var audio_stream_player_stream = preload("res://assets/system/menu/assets/ui/sfx/ui_button_sounds.tres")
	audio_stream_player.stream = audio_stream_player_stream
	audio_stream_player.play()
	audio_playback = self.audio_stream_player.get_stream_playback() as AudioStreamPlaybackInteractive

func _slider_value_changed(value: float) -> void:
	self.audio_stream_player.pitch_scale = randf_range(0.9, 1.1)
	audio_playback.switch_to_clip_by_name("Click")
	update_value(value)

func update_value(linear_value: float):
	Global.save_data.get("settings", {}).get("controls", {}).set("mouse_sens", linear_value/100.0)
	Global.save()
	Global.mouse_sens_changed.emit(linear_value/100.0)

func _on_volume_slider_mouse_entered() -> void:
	self.audio_stream_player.pitch_scale = randf_range(0.9, 1.1)
	audio_playback.switch_to_clip_by_name("Hover")
	chevrons.visible = true

func _on_volume_slider_mouse_exited() -> void:
	chevrons.visible = false
