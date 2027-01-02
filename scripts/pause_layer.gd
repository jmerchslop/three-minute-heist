extends CanvasLayer

## Simple pause banner. Esc is handled by Main.

var label: Label


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	label = Label.new()
	label.position = Vector2(0.0, 320.0)
	label.size = Vector2(HeistConfig.VIEW_WIDTH, 60.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 42)
	label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))
	label.text = "PAUSED"
	label.visible = false
	add_child(label)


func set_paused_visible(paused: bool) -> void:
	label.visible = paused
