extends CanvasLayer

## On-screen labels, countdown, banners, gadget slots, and result text.

var job_label: Label
var phase_label: Label
var bag_label: Label
var countdown_label: Label
var banner_label: Label
var message_label: Label
var result_label: Label
var hint_label: Label
var play_again_button: Button
var overlay: ColorRect
var flash_time: float = 0.0
var alarm_visuals: bool = false
var pulse_time: float = 0.0
var smoke_charges: int = 0
var emp_charges: int = 0
var gadgets_visible: bool = true


func _ready() -> void:
	layer = 10
	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	add_child(overlay)

	job_label = _make_label(Vector2(16.0, 12.0), 18, Color(0.08, 0.12, 0.18))
	phase_label = _make_label(Vector2(280.0, 12.0), 20, Color(0.08, 0.12, 0.18))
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
	result_label = _make_label(Vector2(240.0, 180.0), 32, Color(0.95, 0.95, 0.95))
	result_label.size = Vector2(800.0, 280.0)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label = _make_label(Vector2(280.0, 688.0), 14, Color(0.12, 0.16, 0.22))
	hint_label.text = "WASD move   Shift sneak   E crack   1/Q smoke   2/F EMP   R restart   Esc pause"
	play_again_button = Button.new()
	play_again_button.position = Vector2(540.0, 560.0)
	play_again_button.size = Vector2(200.0, 44.0)
	play_again_button.text = "PLAY AGAIN"
	play_again_button.visible = false
	add_child(play_again_button)

	_lights = Control.new()
	_lights.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lights.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lights.draw.connect(_draw_lights)
	add_child(_lights)

	_gadgets = Control.new()
	_gadgets.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gadgets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gadgets.draw.connect(_draw_gadgets)
	add_child(_gadgets)


var _lights: Control
var _gadgets: Control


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
	if _gadgets:
		_gadgets.queue_redraw()


func set_job_text(text: String) -> void:
	job_label.text = text


func set_gadget_charges(smoke: int, emp: int) -> void:
	smoke_charges = smoke
	emp_charges = emp
	if _gadgets:
		_gadgets.queue_redraw()


func show_prep(bag_text: String) -> void:
	_set_alarm_visuals(false)
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	play_again_button.visible = false
	gadgets_visible = true
	phase_label.text = "PREP - FIND THE LOOT"
	phase_label.add_theme_color_override("font_color", Color(0.08, 0.12, 0.18))
	bag_label.text = bag_text
	bag_label.add_theme_color_override("font_color", Color(0.08, 0.12, 0.18))
	countdown_label.text = ""
	banner_label.text = ""
	result_label.text = ""
	hint_label.add_theme_color_override("font_color", Color(0.12, 0.16, 0.22))
	_redraw_gadgets()


func show_alarm(bag_text: String, countdown: float, banner_left: float, countdown_paused: bool = false) -> void:
	_set_alarm_visuals(true)
	overlay.color = Color(0.7, 0.05, 0.05, 0.16)
	play_again_button.visible = false
	gadgets_visible = true
	phase_label.text = "ALARM - GET TO THE VAN"
	phase_label.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
	bag_label.text = bag_text
	bag_label.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
	if countdown_paused:
		countdown_label.text = "PAUSED"
		countdown_label.add_theme_color_override("font_color", Color(0.25, 0.55, 0.95))
		countdown_label.add_theme_font_size_override("font_size", 28)
		overlay.color = Color(0.15, 0.35, 0.75, 0.18)
	else:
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
	_redraw_gadgets()


func show_message(text: String) -> void:
	message_label.text = text


func show_escaped(take: int, time_left: float, alarm_started: bool) -> void:
	show_escape_banner(take)


func show_escape_banner(take: int) -> void:
	_set_alarm_visuals(false)
	overlay.color = Color(0.02, 0.08, 0.04, 0.72)
	banner_label.text = ""
	countdown_label.text = ""
	message_label.text = ""
	play_again_button.visible = false
	gadgets_visible = false
	result_label.text = "ESCAPED - TAKE: $%d" % take
	phase_label.text = ""
	bag_label.text = ""
	job_label.text = ""
	_redraw_gadgets()


func show_busted(lost: int) -> void:
	show_run_over(1, lost, 0)


func show_run_over(job_number: int, total: int, heists_cleared: int) -> void:
	_set_alarm_visuals(false)
	overlay.color = Color(0.12, 0.02, 0.02, 0.75)
	banner_label.text = ""
	countdown_label.text = ""
	message_label.text = ""
	play_again_button.visible = false
	gadgets_visible = false
	result_label.size = Vector2(800.0, 280.0)
	result_label.text = "BUSTED\nRUN OVER ON JOB %d/3\nTOTAL HAUL: $%d\nHEISTS CLEARED: %d\nPress R to start a new run" % [
		job_number, total, heists_cleared
	]
	phase_label.text = ""
	bag_label.text = ""
	job_label.text = ""
	_redraw_gadgets()


func show_run_complete(total: int, upgrades_bought: int, upgrade_names: Array) -> void:
	_set_alarm_visuals(false)
	overlay.color = Color(0.02, 0.08, 0.04, 0.78)
	banner_label.text = ""
	countdown_label.text = ""
	message_label.text = ""
	gadgets_visible = false
	result_label.size = Vector2(800.0, 280.0)
	var owned := "None"
	if upgrade_names.size() > 0:
		owned = ", ".join(upgrade_names)
	result_label.text = "RUN COMPLETE\nTOTAL HAUL: $%d\nHEISTS CLEARED: 3/3\nUPGRADES BOUGHT: %d\n%s\nPress R or click PLAY AGAIN to start a new run" % [
		total, upgrades_bought, owned
	]
	phase_label.text = ""
	bag_label.text = ""
	job_label.text = ""
	play_again_button.visible = true
	_redraw_gadgets()


func hide_shop_hud() -> void:
	phase_label.text = ""
	bag_label.text = ""
	countdown_label.text = ""
	banner_label.text = ""
	result_label.text = ""
	job_label.text = ""
	play_again_button.visible = false
	gadgets_visible = false
	_set_alarm_visuals(false)
	overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	_redraw_gadgets()


func format_countdown(seconds: float) -> String:
	var total := int(ceil(maxf(seconds, 0.0)))
	var minutes := total / 60
	var secs := total % 60
	return "%d:%02d" % [minutes, secs]


func _set_alarm_visuals(enabled: bool) -> void:
	alarm_visuals = enabled
	if _lights:
		_lights.queue_redraw()


func _redraw_gadgets() -> void:
	if _gadgets:
		_gadgets.queue_redraw()


func _draw_lights() -> void:
	if not alarm_visuals:
		return
	var on := int(flash_time * 6.0) % 2 == 0
	var color := Color(0.95, 0.08, 0.08, 0.85) if on else Color(0.45, 0.02, 0.02, 0.55)
	_lights.draw_rect(Rect2(0.0, 0.0, HeistConfig.VIEW_WIDTH, 8.0), color)
	_lights.draw_rect(Rect2(0.0, HeistConfig.VIEW_HEIGHT - 8.0, HeistConfig.VIEW_WIDTH, 8.0), color)
	_lights.draw_rect(Rect2(0.0, 0.0, 8.0, HeistConfig.VIEW_HEIGHT), color)
	_lights.draw_rect(Rect2(HeistConfig.VIEW_WIDTH - 8.0, 0.0, 8.0, HeistConfig.VIEW_HEIGHT), color)


func _draw_gadgets() -> void:
	if not gadgets_visible:
		return
	_draw_gadget_slot(Vector2(16.0, 628.0), true, smoke_charges)
	_draw_gadget_slot(Vector2(132.0, 628.0), false, emp_charges)


func _draw_gadget_slot(pos: Vector2, is_smoke: bool, charges: int) -> void:
	var dim := charges <= 0
	var panel := Color(0.12, 0.14, 0.18, 0.55 if dim else 0.9)
	_gadgets.draw_rect(Rect2(pos, Vector2(108.0, 52.0)), panel)
	_gadgets.draw_rect(Rect2(pos, Vector2(108.0, 52.0)), Color(0.7, 0.75, 0.8, 0.4 if dim else 0.9), false, 2.0)
	var icon_center := pos + Vector2(22.0, 26.0)
	if is_smoke:
		_gadgets.draw_circle(icon_center, 10.0, Color(0.55, 0.57, 0.60, 0.35 if dim else 0.9))
	else:
		_gadgets.draw_arc(icon_center, 10.0, 0.0, TAU, 20, Color(0.25, 0.55, 0.95, 0.35 if dim else 1.0), 2.5)
	var font := ThemeDB.fallback_font
	var key_text := "[1/Q]" if is_smoke else "[2/F]"
	var text_color := Color(0.75, 0.78, 0.82, 0.45 if dim else 1.0)
	_gadgets.draw_string(font, pos + Vector2(40.0, 22.0), key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, text_color)
	_gadgets.draw_string(font, pos + Vector2(40.0, 40.0), "x%d" % charges, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)
