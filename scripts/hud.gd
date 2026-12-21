extends CanvasLayer

## Prep label, bag, countdown, banners, crack hints, and result screens.

const HeistConfig = preload("res://scripts/heist_config.gd")

var phase_label: Label
var bag_label: Label
var countdown_label: Label
var banner_label: Label
var hint_label: Label
var result_panel: ColorRect
var result_title: Label
var result_detail: Label
var result_hint: Label
var tint_rect: ColorRect
var edge_lights: Array[ColorRect] = []
var banner_left := 0.0
var bag_full_left := 0.0
var loot_hint_left := 0.0
var alarm_on := false
var flash_time := 0.0
var pulse_time := 0.0


func _ready() -> void:
	layer = 10
	_build_ui()
	show_prep()


func _build_ui() -> void:
	tint_rect = ColorRect.new()
	tint_rect.color = Color(0.7, 0.05, 0.05, 0.0)
	tint_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint_rect)

	_add_edge_light(Rect2(0, 0, HeistConfig.WINDOW_WIDTH, 10))
	_add_edge_light(Rect2(0, HeistConfig.WINDOW_HEIGHT - 10, HeistConfig.WINDOW_WIDTH, 10))
	_add_edge_light(Rect2(0, 0, 10, HeistConfig.WINDOW_HEIGHT))
	_add_edge_light(Rect2(HeistConfig.WINDOW_WIDTH - 10, 0, 10, HeistConfig.WINDOW_HEIGHT))

	phase_label = _make_label(Vector2(20, 16), 22, Color(0.95, 0.96, 0.98))
	bag_label = _make_label(Vector2(20, 44), 20, Color(0.95, 0.90, 0.55))
	countdown_label = _make_label(Vector2(560, 12), 42, Color(0.98, 0.98, 0.98))
	countdown_label.size = Vector2(160, 50)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label = _make_label(Vector2(440, 300), 64, Color(1.0, 0.2, 0.18))
	banner_label.size = Vector2(400, 80)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label = _make_label(Vector2(440, 640), 22, Color(1.0, 0.92, 0.45))
	hint_label.size = Vector2(400, 30)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	result_panel = ColorRect.new()
	result_panel.color = Color(0.05, 0.06, 0.10, 0.82)
	result_panel.position = Vector2(340, 200)
	result_panel.size = Vector2(600, 280)
	result_panel.visible = false
	add_child(result_panel)

	result_title = _make_label(Vector2(360, 220), 48, Color.WHITE)
	result_title.size = Vector2(560, 60)
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_detail = _make_label(Vector2(360, 300), 28, Color(0.95, 0.90, 0.55))
	result_detail.size = Vector2(560, 80)
	result_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_hint = _make_label(Vector2(360, 400), 22, Color(0.85, 0.88, 0.92))
	result_hint.size = Vector2(560, 40)
	result_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_hint.text = "Press R to try again"


func _add_edge_light(rect: Rect2) -> void:
	var light := ColorRect.new()
	light.color = Color(0.9, 0.1, 0.1, 0.0)
	light.position = rect.position
	light.size = rect.size
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(light)
	edge_lights.append(light)


func _make_label(pos: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
	return label


func show_prep() -> void:
	alarm_on = false
	phase_label.text = "PREP - FIND THE LOOT"
	countdown_label.visible = false
	countdown_label.text = ""
	banner_label.visible = false
	banner_left = 0.0
	tint_rect.color.a = 0.0
	_set_edge_alpha(0.0)
	hide_result()
	set_bag(0, HeistConfig.BAG_CAPACITY)


func set_bag(used: int, capacity: int) -> void:
	bag_label.text = "BAG %d/%d" % [used, capacity]


func show_alarm_banner() -> void:
	alarm_on = true
	phase_label.text = "ALARM - GET TO THE VAN"
	banner_label.text = "ALARM!"
	banner_label.visible = true
	banner_left = HeistConfig.ALARM_BANNER_TIME
	countdown_label.visible = true
	tint_rect.color = Color(0.7, 0.05, 0.05, 0.16)


func set_countdown(seconds_left: float) -> void:
	countdown_label.visible = true
	var whole := int(ceil(seconds_left - 0.0001))
	if seconds_left <= 0.0:
		whole = 0
	elif seconds_left >= HeistConfig.COUNTDOWN_SECONDS:
		whole = int(HeistConfig.COUNTDOWN_SECONDS)
	var minutes := whole / 60
	var seconds := whole % 60
	countdown_label.text = "%d:%02d" % [minutes, seconds]
	if seconds_left <= HeistConfig.COUNTDOWN_PULSE_AT:
		countdown_label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.18))
	else:
		countdown_label.add_theme_color_override("font_color", Color(0.98, 0.98, 0.98))


func show_bag_full() -> void:
	hint_label.text = "BAG FULL"
	bag_full_left = HeistConfig.BAG_FULL_LABEL_TIME
	hint_label.visible = true


func show_need_loot() -> void:
	hint_label.text = "GRAB SOME LOOT FIRST"
	loot_hint_left = 1.2
	hint_label.visible = true


func show_escaped(take: int, time_left: float, alarm_started: bool) -> void:
	result_panel.visible = true
	result_title.visible = true
	result_detail.visible = true
	result_hint.visible = true
	result_title.text = "ESCAPED"
	result_title.add_theme_color_override("font_color", Color(0.45, 0.95, 0.55))
	var detail := "TAKE: $%d" % take
	if alarm_started:
		var whole := int(ceil(maxf(time_left, 0.0) - 0.0001))
		detail += "\nTIME LEFT: %d:%02d" % [whole / 60, whole % 60]
	result_detail.text = detail
	phase_label.text = "ESCAPED"


func show_busted(lost: int) -> void:
	result_panel.visible = true
	result_title.visible = true
	result_detail.visible = true
	result_hint.visible = true
	result_title.text = "BUSTED"
	result_title.add_theme_color_override("font_color", Color(1.0, 0.28, 0.24))
	result_detail.text = "LOST: $%d" % lost
	phase_label.text = "BUSTED"


func hide_result() -> void:
	result_panel.visible = false
	result_title.visible = false
	result_detail.visible = false
	result_hint.visible = false


func tick_hud(delta: float) -> void:
	flash_time += delta
	pulse_time += delta
	if banner_left > 0.0:
		banner_left = maxf(0.0, banner_left - delta)
		banner_label.visible = banner_left > 0.0
	if bag_full_left > 0.0:
		bag_full_left = maxf(0.0, bag_full_left - delta)
		if bag_full_left <= 0.0 and loot_hint_left <= 0.0:
			hint_label.visible = false
	if loot_hint_left > 0.0:
		loot_hint_left = maxf(0.0, loot_hint_left - delta)
		if loot_hint_left <= 0.0 and bag_full_left <= 0.0:
			hint_label.visible = false
	if alarm_on:
		var flash := 0.25 + 0.55 * absf(sin(flash_time * 8.0))
		_set_edge_alpha(flash)
	if countdown_label.visible and countdown_label.text != "":
		var pulse := 1.0
		if countdown_label.get_theme_color("font_color").r > 0.9 and countdown_label.get_theme_color("font_color").g < 0.4:
			pulse = 0.75 + 0.25 * absf(sin(pulse_time * 6.0))
		countdown_label.modulate.a = pulse


func _set_edge_alpha(alpha: float) -> void:
	for light in edge_lights:
		light.color.a = alpha
