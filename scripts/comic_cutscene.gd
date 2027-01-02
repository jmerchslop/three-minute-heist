extends CanvasLayer

## Reusable motion-comic player. Placeholder panels are drawn in code.

signal cutscene_finished(cutscene_id: String, skipped: bool)

const INK := Color("0E1118")
const SLATE := Color("23324D")
const CYAN := Color("1CE8E8")
const GOLD := Color("F5BD33")
const EMERALD := Color("2FE39A")
const AMBER := Color("F2B340")
const PAPER := Color("F4EFE4")

var open: bool = false
var cutscene_id: String = ""
var pages: Array = []
var page_index: int = 0
var panel_index: int = 0
var panel_time: float = 0.0
var page_fade: float = 0.0
var end_fade: float = 0.0
var fading_page: bool = false
var fading_out: bool = false
var skipped: bool = false
var rain_time: float = 0.0
var camera_pos: Vector2 = Vector2(640, 360)
var camera_zoom: float = 1.0
var camera_from_pos: Vector2 = Vector2(640, 360)
var camera_from_zoom: float = 1.0
var camera_to_pos: Vector2 = Vector2(640, 360)
var camera_to_zoom: float = 1.0
var camera_time: float = 0.0
var page_root: Node2D
var overlay: Control
var hint: Label
var backdrop: ColorRect
var art: Dictionary = {}
var force_missing: Dictionary = {}
var panel_started: Dictionary = {}


func _ready() -> void:
	layer = 19
	visible = false
	backdrop = ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = INK
	backdrop.position = Vector2.ZERO
	backdrop.size = Vector2(1280, 720)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	page_root = Node2D.new()
	page_root.name = "Page"
	add_child(page_root)
	overlay = Control.new()
	overlay.name = "Overlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.draw.connect(_draw_overlay)
	hint = Label.new()
	hint.text = "ESC - SKIP"
	hint.position = Vector2(1120, 688)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.85, 0.88, 0.9, 0.8))
	overlay.add_child(hint)
	page_root.draw.connect(_draw_page)
	page_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_process(false)


func is_playing() -> bool:
	return open


func covers_viewport() -> bool:
	return open and visible and backdrop != null and backdrop.visible and backdrop.color.a >= 1.0 and backdrop.position == Vector2.ZERO and backdrop.size.x >= 1280.0 and backdrop.size.y >= 720.0


func current_panel_id() -> int:
	if not open or pages.is_empty():
		return 0
	var panels: Array = pages[page_index]["panels"]
	return int(panels[panel_index]["id"])


func start_cutscene(data: Dictionary) -> void:
	cutscene_id = str(data.get("id", ""))
	pages = data.get("pages", [])
	page_index = 0
	panel_index = 0
	panel_time = 0.0
	page_fade = 0.0
	end_fade = 0.0
	fading_page = false
	fading_out = false
	skipped = false
	rain_time = 0.0
	panel_started.clear()
	_load_art()
	open = true
	visible = true
	_begin_panel()
	page_root.queue_redraw()
	overlay.queue_redraw()


func tick(delta: float) -> void:
	if not open:
		return
	rain_time += delta
	if fading_out:
		end_fade = minf(1.0, end_fade + delta / CutsceneData.END_FADE)
		overlay.queue_redraw()
		if end_fade >= 1.0:
			_finish(skipped)
		return
	if fading_page:
		page_fade += delta
		overlay.queue_redraw()
		if page_fade >= CutsceneData.PAGE_FADE:
			fading_page = false
			page_fade = 0.0
			page_index += 1
			panel_index = 0
			_begin_panel()
		return
	panel_time += delta
	_tick_camera(delta)
	page_root.queue_redraw()
	overlay.queue_redraw()
	var panel: Dictionary = _panel()
	if panel_time >= float(panel["hold"]):
		_advance_panel()


func handle_input(event: InputEvent) -> bool:
	if not open:
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			skip()
			return true
		if event.keycode == KEY_SPACE or event.keycode == KEY_E or event.keycode == KEY_ENTER:
			advance()
			return true
		return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
		return true
	return true


func advance() -> void:
	if not open or fading_out:
		return
	if fading_page:
		return
	_advance_panel()


func skip() -> void:
	if not open:
		return
	skipped = true
	fading_out = true
	end_fade = 0.0


func _process(delta: float) -> void:
	tick(delta)


func _panel() -> Dictionary:
	return pages[page_index]["panels"][panel_index]


func treat_as_missing(path: String) -> void:
	force_missing[path] = true


func clear_missing_overrides() -> void:
	force_missing.clear()


func panel_uses_art(panel_id: int) -> bool:
	return _panel_art_ready(panel_id)


func _load_art() -> void:
	art.clear()
	for name in CutsceneData.ART_FILES:
		var path: String = CutsceneData.INTRO_DIR + str(name) + ".png"
		if force_missing.has(path) or not ResourceLoader.exists(path):
			art[name] = null
		else:
			art[name] = load(path)


func _tex(name: String) -> Texture2D:
	return art.get(name, null)


func _panel_art_ready(panel_id: int) -> bool:
	for name in CutsceneData.PANEL_LAYERS[panel_id]:
		if _tex(str(name)) == null:
			return false
	return true


func _begin_panel() -> void:
	panel_time = 0.0
	panel_started[current_panel_id()] = true
	var panel: Dictionary = _panel()
	var rect: Rect2 = CutsceneData.PANEL_RECTS[int(panel["id"])]
	camera_from_pos = camera_pos
	camera_from_zoom = camera_zoom
	camera_to_pos = rect.get_center()
	camera_to_zoom = float(panel["zoom"])
	if panel_index == 0:
		camera_from_pos = Vector2(640, 360)
		camera_from_zoom = float(panel["zoom_from"])
		camera_pos = camera_from_pos
		camera_zoom = camera_from_zoom
	camera_time = 0.0


func _advance_panel() -> void:
	var panels: Array = pages[page_index]["panels"]
	if panel_index + 1 < panels.size():
		panel_index += 1
		_begin_panel()
		return
	if page_index + 1 < pages.size():
		fading_page = true
		page_fade = 0.0
		return
	fading_out = true
	end_fade = 0.0


func _tick_camera(delta: float) -> void:
	camera_time = minf(CutsceneData.CAMERA_TIME, camera_time + delta)
	var t := camera_time / CutsceneData.CAMERA_TIME
	t = t * t * (3.0 - 2.0 * t)
	camera_pos = camera_from_pos.lerp(camera_to_pos, t)
	camera_zoom = lerpf(camera_from_zoom, camera_to_zoom, t)
	# Slow push-in on the first and last panels after the opening camera move.
	var panel: Dictionary = _panel()
	if int(panel["id"]) == 1 or int(panel["id"]) == 6:
		var push := clampf((panel_time - CutsceneData.CAMERA_TIME) / maxf(0.1, float(panel["hold"]) - CutsceneData.CAMERA_TIME), 0.0, 1.0)
		camera_zoom = lerpf(float(panel["zoom_from"]), float(panel["zoom"]), push)
		camera_pos = Vector2(640, 360).lerp(CutsceneData.PANEL_RECTS[int(panel["id"])].get_center(), push * 0.35)


func _finish(was_skipped: bool) -> void:
	open = false
	visible = false
	art.clear()
	cutscene_finished.emit(cutscene_id, was_skipped)


func _draw_page() -> void:
	page_root.scale = Vector2(camera_zoom, camera_zoom)
	page_root.position = Vector2(640, 360) - camera_pos * camera_zoom
	var page_bg := _tex("comic_page_bg")
	if page_bg != null:
		page_root.draw_texture_rect(page_bg, Rect2(0, 0, 1280, 720), false)
	else:
		page_root.draw_rect(Rect2(0, 0, 1280, 720), INK)
	if pages.is_empty():
		return
	var panels: Array = pages[page_index]["panels"]
	for i in range(panel_index + 1):
		_draw_panel(panels[i], i == panel_index)


func _draw_panel(panel: Dictionary, current: bool) -> void:
	var rect: Rect2 = CutsceneData.PANEL_RECTS[int(panel["id"])]
	var enter_t := 1.0
	if current:
		var enter_time := CutsceneData.POP_TIME if str(panel["enter"]) == "pop" else CutsceneData.SLIDE_TIME
		enter_t = clampf(panel_time / enter_time, 0.0, 1.0)
		enter_t = 1.0 - pow(1.0 - enter_t, 2.0)
	var draw_rect := rect
	var alpha := 1.0
	if current and enter_t < 1.0:
		match str(panel["enter"]):
			"slide_left":
				draw_rect.position.x -= (1.0 - enter_t) * (rect.position.x + rect.size.x)
			"slide_right":
				draw_rect.position.x += (1.0 - enter_t) * (1280.0 - rect.position.x)
			"slide_bottom":
				draw_rect.position.y += (1.0 - enter_t) * (720.0 - rect.position.y)
			"pop":
				var pop := 0.7 + 0.3 * enter_t + 0.04 * sin(enter_t * PI)
				var center := rect.get_center()
				draw_rect.size = rect.size * pop
				draw_rect.position = center - draw_rect.size * 0.5
				alpha = enter_t
	var shake := Vector2.ZERO
	if current and float(panel["shake"]) > 0.0 and panel_time < float(panel["shake"]) + 0.35:
		shake = Vector2(sin(panel_time * 60.0), cos(panel_time * 47.0)) * 3.0
	draw_rect.position += shake
	var panel_id := int(panel["id"])
	if _panel_art_ready(panel_id):
		_draw_art_panel(panel_id, draw_rect, alpha, current)
	else:
		page_root.draw_rect(draw_rect, Color(SLATE, alpha))
		_draw_placeholder(panel_id, draw_rect, alpha)
	page_root.draw_rect(draw_rect, Color(INK, alpha), false, 4.0)


func _draw_placeholder(panel_id: int, rect: Rect2, alpha: float) -> void:
	var c := rect.get_center()
	match panel_id:
		1:
			page_root.draw_rect(Rect2(rect.position + Vector2(40, 180), Vector2(rect.size.x - 80, 140)), Color("1A2438", alpha))
			page_root.draw_rect(Rect2(c + Vector2(-80, -20), Vector2(160, 70)), Color("2A3A55", alpha))
		2:
			page_root.draw_rect(Rect2(c + Vector2(-40, -70), Vector2(80, 150)), Color("3A2A22", alpha))
			page_root.draw_rect(Rect2(c + Vector2(-18, -20), Vector2(36, 46)), Color(PAPER, alpha))
		3:
			page_root.draw_rect(Rect2(c + Vector2(-30, 10), Vector2(28, 50)), Color(AMBER, alpha))
			page_root.draw_rect(Rect2(c + Vector2(-8, -30), Vector2(50, 64)), Color(PAPER, alpha))
		4:
			page_root.draw_rect(Rect2(rect.position + Vector2(30, 40), Vector2(rect.size.x - 60, rect.size.y - 80)), Color("1A2438", alpha))
			page_root.draw_rect(Rect2(c + Vector2(-16, -28), Vector2(32, 56)), Color(CYAN, alpha))
		5:
			page_root.draw_rect(Rect2(c + Vector2(-90, 10), Vector2(180, 50)), Color("243044", alpha))
			page_root.draw_circle(c + Vector2(-20, -30), 16.0, Color(GOLD, alpha))
		6:
			page_root.draw_rect(Rect2(c + Vector2(40, -10), Vector2(150, 60)), Color("243044", alpha))
			page_root.draw_circle(c + Vector2(-30, 10), 18.0, Color(SLATE, alpha))
			page_root.draw_circle(c + Vector2(170, 8), 8.0, Color(AMBER, alpha))
	var font := ThemeDB.fallback_font
	page_root.draw_string(font, rect.position + Vector2(12, 22), "PANEL %d" % panel_id, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.35 * alpha))


func visible_caption_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if not open or pages.is_empty() or fading_page or fading_out:
		return rects
	for item in _text_layout(_panel()):
		if str(item["kind"]) == "caption" and bool(item["visible"]):
			rects.append(item["rect"])
	return rects


func text_boxes() -> Array:
	if not open or pages.is_empty() or fading_page or fading_out:
		return []
	return _text_layout(_panel())


func clipped_layer_rects(panel_id: int) -> Array[Rect2]:
	var rect: Rect2 = CutsceneData.PANEL_RECTS[panel_id]
	var shift := _parallax_shift(rect)
	var out: Array[Rect2] = []
	for name in CutsceneData.PANEL_LAYERS[panel_id]:
		var dest := _layer_rect(rect, 1.06, shift, str(name))
		out.append(dest.intersection(rect))
	return out


func _wrap_text(text: String, font: Font, font_size: int, max_width: float) -> String:
	var words := text.split(" ")
	var lines: PackedStringArray = []
	var line := ""
	for word in words:
		var trial := word if line == "" else line + " " + word
		if font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width or line == "":
			line = trial
		else:
			lines.append(line)
			line = word
	if line != "":
		lines.append(line)
	return "\n".join(lines)


func _text_layout(panel: Dictionary) -> Array:
	var font := ThemeDB.fallback_font
	var margin := 24.0
	var items: Array = []
	for item in panel["texts"]:
		var text := str(item["text"])
		var kind := str(item["kind"])
		var font_size := 28 if kind == "sfx" else 16
		var max_width := 200.0 if kind == "speech" else 340.0
		if kind == "sfx":
			max_width = 160.0
			font_size = 22
		var wrapped := _wrap_text(text, font, font_size, max_width)
		var text_size := font.get_multiline_string_size(wrapped, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var pad := Vector2(20, 16)
		if kind == "speech":
			pad = Vector2(28, 20)
		elif kind == "sfx":
			pad = Vector2(36, 24)
		var box_size := text_size + pad * 2.0
		if kind == "speech":
			box_size.y = maxf(box_size.y, 68.0)
			box_size.x = maxf(box_size.x, 160.0)
		var anchor: Vector2 = item.get("anchor", Vector2(48, 48))
		var screen := page_root.position + anchor * camera_zoom
		var rect := Rect2(screen, box_size)
		rect.position.x = clampf(rect.position.x, margin, 1280.0 - margin - rect.size.x)
		rect.position.y = clampf(rect.position.y, margin, 720.0 - margin - rect.size.y)
		var text_pos := rect.position + (rect.size - text_size) * 0.5
		var text_rect := Rect2(text_pos, text_size)
		var tail_rect := Rect2()
		if kind == "speech":
			tail_rect = _tail_rect(rect, str(item.get("speaker", "")))
		var delay := float(item["delay"])
		var fade := 0.0
		if panel_time >= delay + CutsceneData.TEXT_FADE:
			fade = 1.0
		elif panel_time >= delay:
			fade = (panel_time - delay) / CutsceneData.TEXT_FADE
		items.append({
			"kind": kind,
			"text": wrapped,
			"rect": rect,
			"text_rect": text_rect,
			"tail_rect": tail_rect,
			"speaker": str(item.get("speaker", "")),
			"visible": panel_time >= delay,
			"fade": fade,
		})
	return items


func _draw_texts(panel: Dictionary, _rect: Rect2) -> void:
	var font := ThemeDB.fallback_font
	for item in _text_layout(panel):
		if not bool(item["visible"]):
			continue
		var fade := float(item["fade"])
		var rect: Rect2 = item["rect"]
		var text := str(item["text"])
		var kind := str(item["kind"])
		var text_rect: Rect2 = item["text_rect"]
		if kind == "caption":
			if _tex("comic_caption_box") != null:
				_draw_nine(overlay, _tex("comic_caption_box"), rect, 20.0, fade)
			else:
				overlay.draw_rect(rect, Color(PAPER, fade))
				overlay.draw_rect(rect, Color(INK, fade), false, 2.0)
			overlay.draw_multiline_string(font, text_rect.position + Vector2(0, font.get_ascent(16)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, -1, Color(INK, fade))
		elif kind == "speech":
			if _tex("comic_bubble") != null and _tex("comic_bubble_tail") != null:
				_draw_nine(overlay, _tex("comic_bubble"), rect, 40.0, fade)
				_draw_tail(rect, str(item["speaker"]), fade)
			else:
				overlay.draw_rect(rect, Color(1, 1, 1, fade))
				overlay.draw_rect(rect, Color(INK, fade), false, 2.0)
				overlay.draw_colored_polygon(PackedVector2Array([rect.position + Vector2(24, rect.size.y), rect.position + Vector2(40, rect.size.y), rect.position + Vector2(28, rect.size.y + 14)]), Color(1, 1, 1, fade))
			overlay.draw_multiline_string(font, text_rect.position + Vector2(0, font.get_ascent(16)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, -1, Color(INK, fade))
		else:
			if _tex("comic_sfx_burst") != null:
				overlay.draw_set_transform(rect.get_center(), deg_to_rad(-8.0), Vector2.ONE)
				overlay.draw_texture_rect(_tex("comic_sfx_burst"), Rect2(-rect.size * 0.5, rect.size), false, Color(1, 1, 1, fade))
				overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			overlay.draw_multiline_string(font, text_rect.position + Vector2(0, font.get_ascent(22)), text, HORIZONTAL_ALIGNMENT_CENTER, text_rect.size.x, 22, -1, Color(INK, fade))
			if _tex("comic_sfx_burst") == null:
				overlay.draw_string(font, rect.position + Vector2(0, 26), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(GOLD, fade))


func _draw_art_panel(panel_id: int, rect: Rect2, alpha: float, current: bool) -> void:
	var shift := _parallax_shift(rect)
	var grow := 1.06
	for name in CutsceneData.PANEL_LAYERS[panel_id]:
		var layer := str(name)
		var opacity := alpha * _layer_opacity(panel_id, layer, current)
		if opacity <= 0.0:
			continue
		var dest := _layer_rect(rect, grow, shift, layer)
		if layer == "intro_p2_notice" and current:
			dest = _notice_rect(dest)
		_draw_clipped_texture(_tex(layer), dest, rect, Color(1, 1, 1, opacity))


func _parallax_shift(rect: Rect2) -> Vector2:
	var delta := camera_pos - rect.get_center()
	return Vector2(clampf(delta.x / 40.0, -1.0, 1.0), clampf(delta.y / 40.0, -1.0, 1.0)) * 8.0


func _layer_rect(rect: Rect2, grow: float, shift: Vector2, layer: String) -> Rect2:
	var size := rect.size * grow
	var origin := rect.get_center() - size * 0.5
	var group_shift := shift
	if layer.ends_with("_bg") or layer.ends_with("lamp_glow") or layer.ends_with("headlights"):
		group_shift = -shift
	elif layer.ends_with("_fg"):
		group_shift = shift * 1.15
	return Rect2(origin + group_shift, size)


func _layer_opacity(panel_id: int, layer: String, current: bool) -> float:
	var t := panel_time if current else 99.0
	if layer == "intro_p1_lamp_glow":
		var cycle := fmod(t, 2.4)
		if cycle < 1.8:
			return 1.0
		if cycle < 1.88:
			return 0.25
		if cycle < 1.98:
			return 1.0
		if cycle < 2.10:
			return 0.40
		return 1.0
	if layer == "intro_p2_notice":
		if not current:
			return 1.0
		if t < 0.25:
			return 0.0
		return clampf((t - 0.25) / 0.20, 0.0, 1.0)
	if layer == "intro_p4_phone_lit" or layer == "intro_p4_buzz_lines":
		if not current:
			return 1.0
		return 1.0 if fmod(t, 0.60) < 0.35 else 0.0
	if layer == "intro_p6_headlights":
		if not current:
			return 1.0
		if t < 0.3:
			return 0.0
		return clampf((t - 0.3) / 0.6, 0.0, 1.0)
	return 1.0


func _notice_rect(dest: Rect2) -> Rect2:
	var t := panel_time
	var scale := 1.0
	if t >= 0.25 and t < 0.45:
		scale = lerpf(1.3, 1.0, (t - 0.25) / 0.20)
	elif t < 0.25:
		scale = 1.3
	var paper := dest.position + Vector2(284.0, 157.0) * (dest.size / Vector2(608, 276))
	var size := dest.size * scale
	return Rect2(paper - (paper - dest.position) * scale, size)


func _draw_nine(target: CanvasItem, texture: Texture2D, rect: Rect2, margin: float, fade: float) -> void:
	var style := StyleBoxTexture.new()
	style.texture = texture
	var safe_margin := minf(margin * 0.5, minf(rect.size.x, rect.size.y) * 0.35)
	style.texture_margin_left = safe_margin
	style.texture_margin_right = safe_margin
	style.texture_margin_top = safe_margin
	style.texture_margin_bottom = safe_margin
	style.modulate_color = Color(1, 1, 1, fade)
	target.draw_style_box(style, rect)


func _draw_clipped_texture(texture: Texture2D, dest: Rect2, clip: Rect2, color: Color) -> void:
	var visible := dest.intersection(clip)
	if visible.size.x <= 0.0 or visible.size.y <= 0.0 or dest.size.x <= 0.0 or dest.size.y <= 0.0:
		return
	var tex_size := texture.get_size()
	var src := Rect2(
		(visible.position - dest.position) / dest.size * tex_size,
		visible.size / dest.size * tex_size
	)
	page_root.draw_texture_rect_region(texture, visible, src, color)


func _tail_rect(bubble: Rect2, speaker: String) -> Rect2:
	if speaker == "left":
		return Rect2(Vector2(bubble.position.x - 20.0, bubble.get_center().y - 12.0), Vector2(28, 24))
	return Rect2(Vector2(bubble.end.x - 8.0, bubble.get_center().y - 12.0), Vector2(28, 24))


func _draw_tail(bubble: Rect2, speaker: String, fade: float) -> void:
	var tail := _tex("comic_bubble_tail")
	var tail_rect := _tail_rect(bubble, speaker)
	var angle := -PI * 0.5
	if speaker == "left":
		angle = PI * 0.5
	overlay.draw_set_transform(tail_rect.get_center(), angle, Vector2.ONE)
	overlay.draw_texture_rect(tail, Rect2(-tail_rect.size * 0.5, tail_rect.size), false, Color(1, 1, 1, fade))
	overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_rain_layer(name: String, speed: float, fallback_start: int) -> void:
	var texture := _tex(name)
	if texture == null:
		for i in range(fallback_start, fallback_start + 20):
			var x := fmod(float(i * 67) + rain_time * 40.0, 1280.0)
			var y := fmod(float(i * 91) + rain_time * speed, 720.0)
			overlay.draw_line(Vector2(x, y), Vector2(x - 6, y + 16), Color(0.7, 0.8, 0.9, 0.25), 1.0)
		return
	var offset := Vector2(fposmod(rain_time * 30.0, 1280.0), fposmod(rain_time * speed, 1280.0))
	for oy in [-1, 0, 1]:
		for ox in [-1, 0, 1]:
			overlay.draw_texture(texture, Vector2(ox, oy) * 1280.0 - offset)


func _draw_overlay() -> void:
	_draw_rain_layer("comic_rain_far", 80.0, 0)
	_draw_rain_layer("comic_rain_near", 160.0, 20)
	if open and not pages.is_empty() and not fading_page and not fading_out:
		_draw_texts(_panel(), CutsceneData.PANEL_RECTS[current_panel_id()])
	if fading_page:
		var a := 1.0 - absf(page_fade / CutsceneData.PAGE_FADE * 2.0 - 1.0)
		overlay.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, a))
	if fading_out:
		overlay.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, end_fade))
