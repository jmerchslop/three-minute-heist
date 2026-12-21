extends CanvasLayer

## Simple pause overlay. Esc toggles it from main.gd.

var panel: ColorRect
var label: Label


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = ColorRect.new()
	panel.color = Color(0.02, 0.03, 0.06, 0.55)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.visible = false
	add_child(panel)
	label = Label.new()
	label.text = "PAUSED"
	label.position = Vector2(540, 320)
	label.size = Vector2(200, 50)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 40)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.visible = false
	add_child(label)


func set_paused_visible(paused: bool) -> void:
	panel.visible = paused
	label.visible = paused
