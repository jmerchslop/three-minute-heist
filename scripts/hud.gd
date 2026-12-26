extends CanvasLayer

## On-screen labels, countdown, banners, gadget slots, and result text.

var job_label: Label
var job_pill: ColorRect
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
var phase_banner: Label
var trespass_label: Label
var toast_label: Label
var controls_label: Label
var world_prompt: Label
var toast_text: String = ""
var vignette_on: bool = false
var banner_pill: ColorRect
var trespass_pill: ColorRect
var toast_pill: ColorRect
var prompt_pill: ColorRect
var bag_pill: ColorRect
var controls_pill: ColorRect
var escape_pill: ColorRect
var escape_callout: Label
var floor_banner_pill: ColorRect
var floor_banner: Label
var vault_pill: Control
var vault_note: TextureRect
var vault_tracker: Label
var bag_icon: TextureRect
var bag_tier: int = HeistConfig.BAG_TIER_STANDARD
var overload_badge: Label
var overload_pill: ColorRect
var last_greed_bonus: int = 0


func _ready() -> void:
	layer = 10
	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	add_child(overlay)

	job_pill = _make_pill(Vector2(8.0, 8.0), Vector2(268.0, 26.0), Color(0.06, 0.08, 0.12, 0.82))
	job_label = _make_label(Vector2(16.0, 12.0), 16, Color(0.96, 0.97, 0.94))
	job_label.size = Vector2(252.0, 22.0)
	phase_label = _make_label(Vector2(280.0, 12.0), 20, Color(0.08, 0.12, 0.18))
	phase_label.visible = false
	bag_pill = _make_pill(Vector2(968.0, 40.0), Vector2(300.0, 28.0), Color(0.06, 0.08, 0.12, 0.82))
	bag_icon = TextureRect.new()
	bag_icon.position = Vector2(974.0, 42.0)
	bag_icon.size = ArtPack.SIZE_BAG_HUD
	bag_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bag_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bag_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bag_icon.texture = ArtPack.BAG_STANDARD
	add_child(bag_icon)
	bag_label = _make_label(Vector2(1000.0, 44.0), 18, Color(0.96, 0.97, 0.94))
	bag_label.size = Vector2(260.0, 24.0)
	bag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	overload_pill = _make_pill(Vector2(900.0, 72.0), Vector2(360.0, 22.0), Color(0.18, 0.12, 0.02, 0.92))
	overload_pill.visible = false
	overload_badge = _make_label(Vector2(908.0, 73.0), 13, HeistConfig.COLOR_OVERLOAD)
	overload_badge.size = Vector2(344.0, 20.0)
	overload_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	overload_badge.visible = false
	countdown_label = _make_label(Vector2(560.0, 8.0), 36, Color(0.08, 0.12, 0.18))
	countdown_label.size = Vector2(160.0, 44.0)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.visible = false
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
	hint_label.visible = false
	banner_pill = _make_pill(Vector2(292.0, 6.0), Vector2(696.0, 30.0), Color(0.72, 0.78, 0.84, 0.94))
	phase_banner = _make_label(Vector2(300.0, 8.0), 16, Color(0.12, 0.16, 0.22))
	phase_banner.size = Vector2(680.0, 28.0)
	phase_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trespass_pill = _make_pill(Vector2(390.0, 40.0), Vector2(500.0, 24.0), Color(0.28, 0.04, 0.05, 0.94))
	trespass_pill.visible = false
	trespass_label = _make_label(Vector2(390.0, 42.0), 14, Color(1.0, 0.86, 0.86))
	trespass_label.size = Vector2(500.0, 20.0)
	trespass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	escape_pill = _make_pill(Vector2(390.0, 40.0), Vector2(500.0, 22.0), Color(0.18, 0.12, 0.02, 0.92))
	escape_pill.visible = false
	escape_callout = _make_label(Vector2(390.0, 41.0), 13, HeistConfig.COLOR_STAIR_ARROW)
	escape_callout.size = Vector2(500.0, 20.0)
	escape_callout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	escape_callout.visible = false
	floor_banner_pill = _make_pill(Vector2(490.0, 250.0), Vector2(300.0, 36.0), Color(0.08, 0.10, 0.14, 0.92))
	floor_banner_pill.visible = false
	floor_banner = _make_label(Vector2(490.0, 254.0), 22, Color(0.96, 0.97, 0.94))
	floor_banner.size = Vector2(300.0, 28.0)
	floor_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floor_banner.visible = false
	vault_note = TextureRect.new()
	vault_note.position = Vector2(1112.0, 98.0)
	vault_note.size = ArtPack.SIZE_CODE_NOTE
	vault_note.texture = ArtPack.VAULT_CODE_NOTE
	vault_note.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vault_note.stretch_mode = TextureRect.STRETCH_SCALE
	vault_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vault_note)
	vault_pill = vault_note
	vault_tracker = _make_label(Vector2(1118.0, 114.0), HeistConfig.HUD_VAULT_FONT, Color(0.12, 0.08, 0.04))
	vault_tracker.size = Vector2(148.0, 22.0)
	vault_tracker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vault_tracker.text = "VAULT: _ - _ - _"
	toast_pill = _make_pill(Vector2(250.0, 556.0), Vector2(780.0, 30.0), Color(0.08, 0.09, 0.12, 0.92))
	toast_pill.visible = false
	toast_label = _make_label(Vector2(250.0, 560.0), 16, Color(0.95, 0.82, 0.28))
	toast_label.size = Vector2(780.0, 24.0)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls_pill = _make_pill(Vector2(688.0, 684.0), Vector2(580.0, 26.0), Color(0.06, 0.08, 0.12, 0.82))
	controls_label = _make_label(Vector2(700.0, 688.0), 13, Color(0.96, 0.97, 0.94))
	controls_label.size = Vector2(560.0, 22.0)
	controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	prompt_pill = _make_pill(Vector2(0.0, 0.0), Vector2(180.0, 24.0), Color(0.08, 0.09, 0.12, 0.92))
	prompt_pill.visible = false
	world_prompt = _make_label(Vector2(0.0, 0.0), 14, Color(0.98, 0.90, 0.55))
	world_prompt.visible = false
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


func _make_pill(pos: Vector2, size: Vector2, color: Color) -> ColorRect:
	var pill := ColorRect.new()
	pill.position = pos
	pill.size = size
	pill.color = color
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pill)
	return pill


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
	if job_pill:
		job_pill.visible = job_label.text != ""
	if bag_pill:
		bag_pill.visible = bag_label.text != ""
	if bag_icon:
		bag_icon.visible = bag_label.text != ""
	if controls_pill:
		controls_pill.visible = controls_label.visible and controls_label.text != ""


func set_job_text(text: String) -> void:
	job_label.text = text


func set_gadget_charges(smoke: int, emp: int) -> void:
	smoke_charges = smoke
	emp_charges = emp
	if _gadgets:
		_gadgets.queue_redraw()


func show_prep(bag_text: String) -> void:
	show_casing(bag_text, false)


func show_casing(bag_text: String, trespassing: bool) -> void:
	_set_alarm_visuals(false)
	vignette_on = false
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	play_again_button.visible = false
	gadgets_visible = true
	phase_label.text = HeistConfig.BANNER_CASING
	_style_phase_banner("casing")
	phase_banner.text = HeistConfig.BANNER_CASING
	trespass_label.text = "TRESPASSING - GUARDS WILL SPOT YOU" if trespassing else ""
	trespass_pill.visible = trespassing
	banner_pill.visible = true
	bag_label.text = bag_text
	bag_label.add_theme_color_override("font_color", Color(0.96, 0.97, 0.94))
	countdown_label.text = ""
	banner_label.text = ""
	result_label.text = ""
	controls_label.text = HeistConfig.CONTROLS_CASING
	controls_label.visible = true
	_redraw_gadgets()


func show_masked(bag_text: String, going_banner: bool) -> void:
	_set_alarm_visuals(false)
	vignette_on = false
	overlay.color = Color(0.7, 0.05, 0.05, 0.0)
	play_again_button.visible = false
	gadgets_visible = true
	phase_label.text = HeistConfig.BANNER_MASKED
	_style_phase_banner("masked")
	phase_banner.text = HeistConfig.BANNER_MASKED
	trespass_label.text = ""
	trespass_pill.visible = false
	banner_pill.visible = true
	bag_label.text = bag_text
	countdown_label.text = ""
	banner_label.text = "GO CRIMINAL!" if going_banner else ""
	banner_label.add_theme_color_override("font_color", Color(0.15, 0.55, 0.62))
	result_label.text = ""
	controls_label.text = HeistConfig.CONTROLS_HEIST
	controls_label.visible = true
	_redraw_gadgets()


func show_alarm(bag_text: String, countdown: float, banner_left: float, countdown_paused: bool = false) -> void:
	_set_alarm_visuals(true)
	overlay.color = Color(0.7, 0.05, 0.05, 0.16)
	play_again_button.visible = false
	gadgets_visible = true
	vignette_on = true
	var alarm_text := "ALARM! %s - GET TO THE VAN!" % format_countdown(countdown)
	if countdown_paused:
		alarm_text += " PAUSED"
	phase_label.text = alarm_text
	_style_phase_banner("alarm")
	phase_banner.text = alarm_text
	var pulse_speed := 10.0 if countdown <= HeistConfig.COUNTDOWN_RED_AT else 4.0
	var banner_pulse := 0.7 + 0.3 * absf(sin(pulse_time * pulse_speed))
	phase_banner.add_theme_color_override("font_color", Color(1.0, 0.92, 0.92, banner_pulse))
	phase_label.add_theme_color_override("font_color", Color(0.35, 0.05, 0.05))
	trespass_label.text = ""
	trespass_pill.visible = false
	banner_pill.visible = true
	controls_label.text = HeistConfig.CONTROLS_HEIST
	controls_label.visible = true
	bag_label.text = bag_text
	bag_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.86))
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
	if banner_left > 0.0:
		banner_label.text = "ALARM!"
		banner_label.add_theme_color_override("font_color", Color(0.85, 0.08, 0.08))
	elif banner_label.text == "ALARM!":
		banner_label.text = ""
	result_label.text = ""
	_redraw_gadgets()


func show_message(text: String) -> void:
	message_label.text = text


func show_escaped(take: int, time_left: float, alarm_started: bool) -> void:
	show_escape_banner(take)


func show_escape_banner(take: int, greed_bonus: int = 0) -> void:
	last_greed_bonus = greed_bonus
	_set_alarm_visuals(false)
	overlay.color = Color(0.02, 0.08, 0.04, 0.72)
	banner_label.text = ""
	countdown_label.text = ""
	message_label.text = ""
	play_again_button.visible = false
	gadgets_visible = false
	if greed_bonus > 0:
		result_label.text = "ESCAPED! +$%s (INCLUDES +$%s GREED BONUS)" % [_format_cash(take), _format_cash(greed_bonus)]
	else:
		result_label.text = "ESCAPED - TAKE: $%d" % take
	phase_label.text = ""
	bag_label.text = ""
	job_label.text = ""
	phase_banner.text = ""
	trespass_label.text = ""
	banner_pill.visible = false
	trespass_pill.visible = false
	controls_label.visible = false
	world_prompt.visible = false
	prompt_pill.visible = false
	set_overload_badge(false)
	vignette_on = false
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
	phase_banner.text = ""
	trespass_label.text = ""
	banner_pill.visible = false
	trespass_pill.visible = false
	controls_label.visible = false
	world_prompt.visible = false
	prompt_pill.visible = false
	set_overload_badge(false)
	vignette_on = false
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
	phase_banner.text = ""
	trespass_label.text = ""
	banner_pill.visible = false
	trespass_pill.visible = false
	controls_label.visible = false
	world_prompt.visible = false
	prompt_pill.visible = false
	set_overload_badge(false)
	vignette_on = false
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
	phase_banner.text = ""
	trespass_label.text = ""
	banner_pill.visible = false
	trespass_pill.visible = false
	controls_label.visible = false
	world_prompt.visible = false
	prompt_pill.visible = false
	toast_label.text = ""
	toast_pill.visible = false
	set_overload_badge(false)
	vignette_on = false
	_redraw_gadgets()


func set_toast(text: String) -> void:
	toast_text = text
	toast_label.text = text
	toast_pill.visible = text != ""


func set_overload_badge(show_badge: bool) -> void:
	if overload_badge == null:
		return
	overload_badge.visible = show_badge
	overload_pill.visible = show_badge
	overload_badge.text = HeistConfig.BADGE_OVERLOADED if show_badge else ""


func set_escape_callout(show_callout: bool) -> void:
	if escape_pill == null:
		return
	escape_pill.visible = show_callout
	escape_callout.visible = show_callout
	escape_callout.text = HeistConfig.ESCAPE_CALLOUT if show_callout else ""


func set_vault_tracker(text: String, complete: bool, opened: bool) -> void:
	if vault_tracker == null:
		return
	vault_tracker.visible = text != ""
	if vault_note:
		vault_note.visible = text != ""
	vault_tracker.text = text
	var color := Color(0.42, 0.28, 0.04) if complete or opened else Color(0.12, 0.08, 0.04)
	vault_tracker.add_theme_color_override("font_color", color)


func set_bag_tier(tier: int) -> void:
	bag_tier = tier
	if bag_icon:
		bag_icon.texture = ArtPack.bag_icon(tier)


func bag_icon_texture() -> Texture2D:
	return bag_icon.texture if bag_icon else null


func bag_icon_rect() -> Rect2:
	return Rect2(bag_icon.position, bag_icon.size)


func bag_counter_rect() -> Rect2:
	return Rect2(bag_pill.position, bag_pill.size)


func phase_banner_rect() -> Rect2:
	return Rect2(banner_pill.position, banner_pill.size)


func vault_note_rect() -> Rect2:
	return Rect2(vault_note.position, vault_note.size)


func vault_note_texture() -> Texture2D:
	return vault_note.texture if vault_note else null


func gadget_icon_texture(is_smoke: bool) -> Texture2D:
	return ArtPack.GADGET_SMOKE if is_smoke else ArtPack.GADGET_EMP


func show_floor_banner(text: String) -> void:
	if floor_banner == null:
		return
	floor_banner.visible = text != ""
	floor_banner_pill.visible = text != ""
	floor_banner.text = text


func set_controls_drop(overloaded: bool, heist_live: bool) -> void:
	if not heist_live:
		return
	controls_label.text = HeistConfig.CONTROLS_HEIST
	if overloaded:
		controls_label.text += HeistConfig.CONTROLS_DROP


func set_world_prompt(text: String, screen_pos: Vector2, gold: bool = false) -> void:
	if text == "":
		world_prompt.visible = false
		prompt_pill.visible = false
		return
	world_prompt.visible = true
	prompt_pill.visible = true
	world_prompt.text = text
	var color := HeistConfig.COLOR_OVERLOAD if gold else Color(0.98, 0.90, 0.55)
	world_prompt.add_theme_color_override("font_color", color)
	var width := maxf(150.0, float(text.length()) * 8.2 + 16.0)
	prompt_pill.position = screen_pos
	prompt_pill.size = Vector2(width, 24.0)
	world_prompt.position = screen_pos + Vector2(8.0, 2.0)
	world_prompt.size = Vector2(width - 12.0, 20.0)


func _style_phase_banner(mode: String) -> void:
	phase_banner.modulate = Color.WHITE
	banner_pill.modulate = Color.WHITE
	if mode == "casing":
		banner_pill.color = Color(0.72, 0.78, 0.84, 0.94)
		phase_banner.add_theme_color_override("font_color", Color(0.12, 0.16, 0.22))
	elif mode == "masked":
		banner_pill.color = Color(0.95, 0.86, 0.55, 0.94)
		phase_banner.add_theme_color_override("font_color", Color(0.28, 0.18, 0.04))
	else:
		banner_pill.color = Color(0.55, 0.06, 0.06, 0.94)
		phase_banner.add_theme_color_override("font_color", Color(1.0, 0.94, 0.94))


func set_controls_visible(visible: bool) -> void:
	controls_label.visible = visible
	if controls_pill:
		controls_pill.visible = visible


func _format_cash(amount: int) -> String:
	var raw := str(amount)
	var out := ""
	var count := 0
	for i in range(raw.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = raw[i] + out
		count += 1
	return out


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
	if vignette_on:
		var vig := 0.10 + 0.08 * absf(sin(pulse_time * 3.0))
		var edge := Color(0.7, 0.05, 0.05, vig)
		_lights.draw_rect(Rect2(0.0, 0.0, HeistConfig.VIEW_WIDTH, 28.0), edge)
		_lights.draw_rect(Rect2(0.0, HeistConfig.VIEW_HEIGHT - 28.0, HeistConfig.VIEW_WIDTH, 28.0), edge)
		_lights.draw_rect(Rect2(0.0, 0.0, 28.0, HeistConfig.VIEW_HEIGHT), edge)
		_lights.draw_rect(Rect2(HeistConfig.VIEW_WIDTH - 28.0, 0.0, 28.0, HeistConfig.VIEW_HEIGHT), edge)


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
	var icon := ArtPack.GADGET_SMOKE if is_smoke else ArtPack.GADGET_EMP
	var icon_pos := pos + Vector2(6.0, 10.0)
	_gadgets.draw_texture_rect(icon, Rect2(icon_pos, ArtPack.SIZE_GADGET), false, Color(1, 1, 1, 0.35 if dim else 1.0))
	var font := ThemeDB.fallback_font
	var key_text := "[1/Q]" if is_smoke else "[2/F]"
	var text_color := Color(0.75, 0.78, 0.82, 0.45 if dim else 1.0)
	_gadgets.draw_string(font, pos + Vector2(40.0, 22.0), key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, text_color)
	_gadgets.draw_string(font, pos + Vector2(40.0, 40.0), "x%d" % charges, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)
