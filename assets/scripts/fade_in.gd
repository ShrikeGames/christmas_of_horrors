extends ColorRect

func _ready() -> void:
	self.color.a = 0.0
	self.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(delta: float) -> void:
	self.color.a = clampf(self.color.a+delta, 0, 1.0)
