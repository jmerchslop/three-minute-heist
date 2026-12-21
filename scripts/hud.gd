extends CanvasLayer

## On-screen labels, countdown, banners, and result text.

var phase_label: Label
var bag_label: Label
var countdown_label: Label
var banner_label: Label
var message_label: Label
var result_label: Label
var hint_label: Label
var overlay: ColorRect
var flash_time: float = 0.0
var alarm_visuals: bool = false
var pulse_time: float = 0.0


func _ready() -> void:
	layer = 10
	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	add_child(overlay)

	phase_label = _make_label(Vector2(16.0, 12.0), 22, Color(0.08, 0.12, 0.18))
	bag_label = _make_label(Vector2(1080.0, 12.0), 22, Color(0.08, 0.12, 0.18))
	countdown_label = _make_label(Vector2(560.0, 8.0), 36, Color(0.08, 0.12, 0.18))
	countdown_label.size = Vector2(160.0, 44.0)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label = _make_label(Vector2(340.0, 280.0), 64, Color(0.85, 0.08, 0.08))
	banner_label.size = Vector2(600.0, 80.0)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label = _make_label(Vector2(340.0, 640.0), 22, Color(0.15, 0.08, 0.08))
	message_label.size = Vector2(600.0, 32.0)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label = _make_label(Vector2(240.0, 240.0), 32, Color(0.95, 0.95, 0.95))
	result_label.size = Vector2(800.0, 220.0)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label = _make_label(Vector2(16.0, 688.0), 14, Color(0.12, 0.16, 0.22))
	hint_label.text = "WASD / Arrows move   Shift sneak   E crack / escape   R restart   Esc pause"

	_lights = Control.new()
	_lights.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lights.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lights.draw.connect(_draw_lights)
	add_child(_lights)


var _lights: Control


func _make_label(pos: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
	return label


func tick_hud(delta: float) -> void:
	flash_time += delta
	pulse_time += delta
	if _lights:
		_lights.queue_redraw()


func show_prep(bag_text: String) -> void:
	alarm_visuals = false
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	phase_label.text = "PREP - FIND THE LOOT"
	phase_label.add_theme_color_override("font_color", Color(0.08, 0.12, 0.18))
	bag_label.text = bag_text
	bag_label.add_theme_color_override("font_color", Color(0.08, 0.12, 0.18))
	countdown_label.text = ""
	banner_label.text = ""
	result_label.text = ""
	hint_label.add_theme_color_override("font_color", Color(0.12, 0.16, 0.22))


func show_alarm(bag_text: String, countdown: float, banner_left: float) -> void:
	alarm_visuals = true
	overlay.color = Color(0.7, 0.05, 0.05, 0.16)
	phase_label.text = "ALARM - GET TO THE VAN"
	phase_label.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
	bag_label.text = bag_text
	bag_label.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
	countdown_label.text = format_countdown(countdown)
	if countdown <= HeistConfig.COUNTDOWN_RED_AT:
		var pulse := 0.65 + 0.35 * absf(sin(pulse_time * 8.0))
		countdown_label.add_theme_color_override("font_color", Color(0.9, 0.08, 0.08, pulse))
		countdown_label.add_theme_font_size_override("font_size", 40)
	else:
		countdown_label.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
		countdown_label.add_theme_font_size_override("font_size", 36)
	banner_label.text = "ALARM!" if banner_left > 0.0 else ""
	result_label.text = ""


func show_message(text: String) -> void:
	message_label.text = text


func show_escaped(take: int, time_left: float, alarm_started: bool) -> void:
	alarm_visuals = false
	overlay.color = Color(0.02, 0.08, 0.04, 0.72)
	banner_label.text = ""
	countdown_label.text = ""
	message_label.text = ""
	var lines := "ESCAPED\nTAKE: $%d" % take
	if alarm_started:
		lines += "\nTIME LEFT: %s" % format_countdown(time_left)
	lines += "\nPress R to try again"
	result_label.text = lines
	phase_label.text = ""
	bag_label.text = ""


func show_busted(lost: int) -> void:
	alarm_visuals = false
	overlay.color = Color(0.12, 0.02, 0.02, 0.75)
	banner_label.text = ""
	countdown_label.text = ""
	message_label.text = ""
	result_label.text = "BUSTED\nLOST: $%d\nPress R to try again" % lost
	phase_label.text = ""
	bag_label.text = ""


func format_countdown(seconds: float) -> String:
	var total := int(ceil(maxf(seconds, 0.0)))
	var minutes := total / 60
	var secs := total % 60
	return "%d:%02d" % [minutes, secs]


func _draw_lights() -> void:
	if not alarm_visuals:
		return
	var on := int(flash_time * 6.0) % 2 == 0
	var color := Color(0.95, 0.08, 0.08, 0.85) if on else Color(0.45, 0.02, 0.02, 0.55)
	_lights.draw_rect(Rect2(0.0, 0.0, HeistConfig.VIEW_WIDTH, 8.0), color)
	_lights.draw_rect(Rect2(0.0, HeistConfig.VIEW_HEIGHT - 8.0, HeistConfig.VIEW_WIDTH, 8.0), color)
	_lights.draw_rect(Rect2(0.0, 0.0, 8.0, HeistConfig.VIEW_HEIGHT), color)
	_lights.draw_rect(Rect2(HeistConfig.VIEW_WIDTH - 8.0, 0.0, 8.0, HeistConfig.VIEW_HEIGHT), color)
