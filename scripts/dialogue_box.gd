extends CanvasLayer

## Reusable comic dialogue box with a talking placeholder portrait.

signal conversation_finished(conversation_id: String)

const CHARS_PER_SEC := 40.0
const MOUTH_SWAP := 0.12
const FADE_TIME := 0.2
const DIM_ALPHA := 0.45

var dim: ColorRect
var portrait: Control
var box: Control
var name_plate: Label
var body: Label
var arrow: Label
var open: bool = false
var closing: bool = false
var conversation_id: String = ""
var lines: Array = []
var line_index: int = 0
var shown_chars: float = 0.0
var mouth_timer: float = 0.0
var mouth_open: bool = false
var fade: float = 0.0
var arrow_time: float = 0.0
var portraits: Dictionary = {}


func _ready() -> void:
	layer = 18
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func start_conversation(id: String) -> bool:
	var next_lines := DialogueData.lines_for(id)
	if next_lines.is_empty() or open:
		return false
	conversation_id = id
	lines = next_lines
	line_index = 0
	open = true
	closing = false
	fade = 0.0
	visible = true
	_show_line()
	return true


func is_dialogue_open() -> bool:
	return open


func advance() -> void:
	if not open or closing:
		return
	if not line_is_complete():
		shown_chars = float(_current_text().length())
		_refresh_text()
		return
	if line_index >= lines.size() - 1:
		_begin_close()
		return
	line_index += 1
	_show_line()


func skip() -> void:
	if open and not closing:
		_begin_close()


func handle_input(event: InputEvent) -> bool:
	if not open:
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		var key: InputEventKey = event
		if key.keycode == KEY_ESCAPE:
			skip()
			return true
		if key.keycode == KEY_E or key.keycode == KEY_SPACE or key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
			advance()
			return true
		return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
		return true
	return true


func current_speaker() -> String:
	if lines.is_empty():
		return ""
	return str(lines[line_index]["speaker"])


func current_name() -> String:
	return name_plate.text if name_plate else ""


func line_is_complete() -> bool:
	return shown_chars >= float(_current_text().length())


func portrait_mouth_open() -> bool:
	return mouth_open


func dim_alpha() -> float:
	return dim.color.a if dim else 0.0


func _process(delta: float) -> void:
	if not open:
		return
	if closing:
		fade = maxf(0.0, fade - delta / FADE_TIME)
		_apply_fade()
		if fade <= 0.0:
			_finish_close()
		return
	if fade < 1.0:
		fade = minf(1.0, fade + delta / FADE_TIME)
		_apply_fade()
	if not line_is_complete():
		shown_chars = minf(float(_current_text().length()), shown_chars + CHARS_PER_SEC * delta)
		mouth_timer += delta
		if mouth_timer >= MOUTH_SWAP:
			mouth_timer = 0.0
			mouth_open = not mouth_open
		_refresh_text()
	else:
		mouth_open = false
		mouth_timer = 0.0
	arrow_time += delta
	_refresh_arrow()
	if portrait:
		portrait.queue_redraw()


func _show_line() -> void:
	shown_chars = 0.0
	mouth_timer = 0.0
	mouth_open = false
	name_plate.text = DialogueData.speaker_name(current_speaker())
	_refresh_text()
	_refresh_arrow()
	if portrait:
		portrait.queue_redraw()


func _refresh_text() -> void:
	var text := _current_text()
	body.text = text.substr(0, int(shown_chars))
	if portrait:
		portrait.queue_redraw()


func _refresh_arrow() -> void:
	arrow.visible = open and not closing and line_is_complete()
	arrow.position.y = 648.0 + sin(arrow_time * 6.0) * 4.0


func _begin_close() -> void:
	closing = true


func _finish_close() -> void:
	var finished_id := conversation_id
	open = false
	closing = false
	visible = false
	conversation_id = ""
	lines = []
	conversation_finished.emit(finished_id)


func _apply_fade() -> void:
	dim.color.a = DIM_ALPHA * fade
	box.modulate.a = fade
	portrait.modulate.a = fade
	name_plate.modulate.a = fade


func _current_text() -> String:
	if lines.is_empty():
		return ""
	return str(lines[line_index]["text"])


func _build() -> void:
	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.0)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	portrait = Control.new()
	portrait.position = Vector2(70.0, 470.0)
	portrait.size = Vector2(220.0, 220.0)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.draw.connect(_draw_portrait)
	add_child(portrait)

	box = Control.new()
	box.position = Vector2(300.0, 520.0)
	box.size = Vector2(940.0, 170.0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.draw.connect(_draw_box)
	add_child(box)

	name_plate = Label.new()
	name_plate.position = Vector2(312.0, 500.0)
	name_plate.size = Vector2(220.0, 28.0)
	name_plate.add_theme_font_size_override("font_size", 16)
	name_plate.add_theme_color_override("font_color", Color(0.96, 0.97, 0.94))
	add_child(name_plate)

	body = Label.new()
	body.position = Vector2(324.0, 548.0)
	body.size = Vector2(880.0, 110.0)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 22)
	body.add_theme_color_override("font_color", Color(0.96, 0.97, 0.94))
	add_child(body)

	arrow = Label.new()
	arrow.text = "▼"
	arrow.position = Vector2(1190.0, 648.0)
	arrow.size = Vector2(30.0, 24.0)
	arrow.add_theme_font_size_override("font_size", 18)
	arrow.add_theme_color_override("font_color", Color(0.96, 0.86, 0.40))
	arrow.visible = false
	add_child(arrow)


func _draw_box() -> void:
	var rect := Rect2(Vector2.ZERO, box.size)
	box.draw_rect(rect, Color("23324D"))
	box.draw_rect(rect, Color("0E1118"), false, 2.5)
	var plate := Rect2(Vector2(8.0, -18.0), Vector2(200.0, 28.0))
	box.draw_rect(plate, Color("23324D"))
	box.draw_rect(plate, Color("0E1118"), false, 2.5)


func _draw_portrait() -> void:
	var speaker := current_speaker()
	var color := DialogueData.speaker_color(speaker)
	var ink := Color("0E1118")
	portrait.draw_circle(Vector2(110.0, 78.0), 52.0, color)
	portrait.draw_arc(Vector2(110.0, 78.0), 52.0, 0.0, TAU, 32, ink, 2.5)
	portrait.draw_rect(Rect2(48.0, 128.0, 124.0, 78.0), color)
	portrait.draw_rect(Rect2(48.0, 128.0, 124.0, 78.0), ink, false, 2.5)
	portrait.draw_circle(Vector2(92.0, 72.0), 6.0, ink)
	portrait.draw_circle(Vector2(128.0, 72.0), 6.0, ink)
	if mouth_open:
		portrait.draw_circle(Vector2(110.0, 100.0), 12.0, ink)
	else:
		portrait.draw_line(Vector2(94.0, 100.0), Vector2(126.0, 100.0), ink, 3.0)
