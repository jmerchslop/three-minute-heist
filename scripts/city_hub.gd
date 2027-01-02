extends CanvasLayer

## Overhead City Hub Map shown after a run ends.

signal jobs_chosen
signal closed_debug

const INK := Color("0E1118")
const SLATE := Color("23324D")
const CYAN := Color("1CE8E8")
const GOLD := Color("F5BD33")
const EMERALD := Color("2FE39A")
const CRIMSON := Color("E63244")

const PINS := [
	{"name": "HOME", "art": "hub_pin_home", "center": Vector2(185, 560), "park": Vector2(112, 560), "action": "home", "ring": CYAN},
	{"name": "GARAGE", "art": "hub_pin_garage", "center": Vector2(395, 560), "park": Vector2(470, 560), "action": "soon", "ring": EMERALD},
	{"name": "JOBS", "art": "hub_pin_jobs", "center": Vector2(635, 355), "park": Vector2(514, 355), "action": "jobs", "ring": GOLD},
	{"name": "POLICE BOARD", "art": "hub_pin_police_board", "center": Vector2(510, 150), "park": Vector2(510, 212), "action": "soon", "ring": CRIMSON},
	{"name": "CREW", "art": "hub_pin_crew", "center": Vector2(1040, 175), "park": Vector2(968, 175), "action": "soon", "ring": CYAN},
	{"name": "BLACK MARKET", "art": "hub_pin_black_market", "center": Vector2(1040, 495), "park": Vector2(968, 495), "action": "soon", "ring": GOLD},
]

var open: bool = false
var debug_mode: bool = false
var selected: int = 2
var van_pos: Vector2 = Vector2(514, 355)
var van_from: Vector2 = Vector2(514, 355)
var van_to: Vector2 = Vector2(514, 355)
var van_face: float = 1.0
var drive_left: float = 0.0
var pending_action: String = ""
var coming_left: float = 0.0
var home_open: bool = false
var fade: float = 0.0
var fading_out: bool = false
var offshore_cash: int = 0
var art: Dictionary = {}
var force_missing: Dictionary = {}
var canvas: Control
var back_button: Button


func _ready() -> void:
	layer = 21
	visible = false
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(canvas)
	canvas.draw.connect(_draw_hub)
	canvas.gui_input.connect(_on_gui_input)
	back_button = Button.new()
	back_button.text = "BACK TO MAP"
	back_button.position = Vector2(540, 430)
	back_button.size = Vector2(200, 40)
	back_button.visible = false
	back_button.pressed.connect(close_home)
	var normal := StyleBoxFlat.new()
	normal.bg_color = INK
	normal.border_color = CYAN
	normal.set_border_width_all(2)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	back_button.add_theme_stylebox_override("normal", normal)
	back_button.add_theme_stylebox_override("hover", normal)
	back_button.add_theme_stylebox_override("pressed", normal)
	back_button.add_theme_color_override("font_color", Color.WHITE)
	canvas.add_child(back_button)


func is_open() -> bool:
	return open


func treat_as_missing(path: String) -> void:
	force_missing[path] = true


func clear_missing() -> void:
	force_missing.clear()


func open_hub(cash: int, debug: bool = false) -> void:
	offshore_cash = cash
	debug_mode = debug
	selected = 2
	van_pos = PINS[2]["park"]
	van_to = van_pos
	drive_left = 0.0
	pending_action = ""
	coming_left = 0.0
	home_open = false
	back_button.visible = false
	fading_out = false
	fade = 0.0
	_load_art()
	open = true
	visible = true
	canvas.queue_redraw()


func close_hub() -> void:
	open = false
	visible = false
	home_open = false
	back_button.visible = false
	art.clear()


func tick(delta: float) -> void:
	if not open:
		return
	if fade < 1.0 and not fading_out:
		fade = minf(1.0, fade + delta / 0.3)
	if coming_left > 0.0:
		coming_left = maxf(0.0, coming_left - delta)
	if drive_left > 0.0:
		drive_left = maxf(0.0, drive_left - delta)
		var t := 1.0 - drive_left / 0.8
		t = t * t * (3.0 - 2.0 * t)
		van_pos = van_from.lerp(van_to, t)
		if drive_left <= 0.0:
			van_pos = van_to
			_do_action(pending_action)
	if fading_out:
		fade = maxf(0.0, fade - delta / 0.3)
		if fade <= 0.0:
			close_hub()
			jobs_chosen.emit()
	canvas.queue_redraw()


func handle_input(event: InputEvent) -> bool:
	if not open:
		return false
	if home_open:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ESCAPE, KEY_E, KEY_ENTER, KEY_SPACE]:
				close_home()
		return true
	if debug_mode and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close_hub()
		closed_debug.emit()
		return true
	if drive_left > 0.0 or fading_out:
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_LEFT, KEY_A]:
			_move_highlight(Vector2.LEFT)
		elif event.keycode in [KEY_RIGHT, KEY_D]:
			_move_highlight(Vector2.RIGHT)
		elif event.keycode in [KEY_UP, KEY_W]:
			_move_highlight(Vector2.UP)
		elif event.keycode in [KEY_DOWN, KEY_S]:
			_move_highlight(Vector2.DOWN)
		elif event.keycode in [KEY_E, KEY_ENTER]:
			choose_pin(selected)
		return true
	return true


func choose_pin(index: int) -> void:
	if not open or home_open or drive_left > 0.0 or fading_out:
		return
	selected = index
	var park: Vector2 = PINS[index]["park"]
	pending_action = str(PINS[index]["action"])
	if van_pos.distance_to(park) <= 1.0:
		_do_action(pending_action)
		canvas.queue_redraw()
		return
	van_from = van_pos
	van_to = park
	van_face = 1.0 if park.x >= van_pos.x else -1.0
	drive_left = 0.8
	canvas.queue_redraw()


func close_home() -> void:
	home_open = false
	back_button.visible = false
	canvas.queue_redraw()


func _do_action(action: String) -> void:
	if action == "jobs":
		fading_out = true
	elif action == "home":
		home_open = true
		back_button.visible = true
	elif action == "soon":
		coming_left = 1.5
	canvas.queue_redraw()


func _move_highlight(dir: Vector2) -> void:
	var origin: Vector2 = PINS[selected]["center"]
	var best := -1
	var best_score := INF
	for i in PINS.size():
		if i == selected:
			continue
		var delta: Vector2 = PINS[i]["center"] - origin
		if delta.dot(dir) <= 8.0:
			continue
		var side := absf(delta.x) if dir.y != 0.0 else absf(delta.y)
		var score := delta.length() + side * 1.5
		if score < best_score:
			best_score = score
			best = i
	if best >= 0:
		selected = best
		canvas.queue_redraw()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hit := _pin_at(event.position)
		if hit >= 0 and drive_left <= 0.0 and not home_open:
			selected = hit
			canvas.queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var hit := _pin_at(event.position)
		if hit >= 0:
			choose_pin(hit)


func _pin_at(pos: Vector2) -> int:
	for i in PINS.size():
		if pos.distance_to(PINS[i]["center"]) <= 48.0:
			return i
	return -1


func _load_art() -> void:
	art.clear()
	for pin in PINS:
		_load_one(str(pin["art"]))
	_load_one("hub_city_map")
	_load_one("hub_van_token")


func _load_one(name: String) -> void:
	var path := "res://assets/sprites/hub/%s.png" % name
	if force_missing.has(path) or not ResourceLoader.exists(path):
		art[name] = null
	else:
		art[name] = load(path)


func _tex(name: String) -> Texture2D:
	return art.get(name, null)


func _draw_hub() -> void:
	var map_tex := _tex("hub_city_map")
	if map_tex != null:
		canvas.draw_texture_rect(map_tex, Rect2(0, 0, 1280, 720), false)
	else:
		canvas.draw_rect(Rect2(0, 0, 1280, 720), SLATE)
		for x in range(0, 1280, 64):
			canvas.draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.3, 0.4, 0.5, 0.35), 1.0)
		for y in range(0, 720, 64):
			canvas.draw_line(Vector2(0, y), Vector2(1280, y), Color(0.3, 0.4, 0.5, 0.35), 1.0)
	for i in PINS.size():
		_draw_pin(i)
	_draw_van()
	canvas.draw_rect(Rect2(0, 0, 1280, 44), Color(INK, 0.92))
	var font := ThemeDB.fallback_font
	canvas.draw_string(font, Vector2(24, 30), "CITY HUB", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, CYAN)
	var cash := "OFFSHORE: $%d" % offshore_cash
	canvas.draw_string(font, Vector2(980, 30), cash, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GOLD)
	canvas.draw_rect(Rect2(0, 684, 1280, 36), Color(INK, 0.88))
	canvas.draw_string(font, Vector2(300, 708), "ARROWS / WASD: CHOOSE    E / ENTER: GO    CLICK A PIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.9, 0.92, 0.9))
	if coming_left > 0.0:
		var box := Rect2(490, 600, 300, 52)
		canvas.draw_rect(box, Color(INK, 0.92))
		canvas.draw_rect(box, GOLD, false, 2.0)
		canvas.draw_string(font, Vector2(548, 634), "COMING SOON", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GOLD)
	if home_open:
		canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55))
		var panel := Rect2(340, 200, 600, 320)
		canvas.draw_rect(panel, SLATE)
		canvas.draw_rect(panel, INK, false, 4.0)
		canvas.draw_string(font, Vector2(590, 270), "HOME", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, CYAN)
		canvas.draw_string(font, Vector2(455, 330), "Your cramped starter garage.", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		canvas.draw_string(font, Vector2(500, 368), "The walkable home comes later.", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.8, 0.84, 0.86))
	if debug_mode:
		canvas.draw_string(font, Vector2(24, 70), "DEBUG - ESC TO CLOSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GOLD)
	if fade < 1.0 or fading_out:
		canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 1.0 - fade))


func _draw_pin(index: int) -> void:
	var pin: Dictionary = PINS[index]
	var center: Vector2 = pin["center"]
	var tex := _tex(str(pin["art"]))
	var soon := str(pin["action"]) == "soon"
	var modulate := Color(0.75, 0.78, 0.8, 0.9) if soon else Color.WHITE
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(center - Vector2(48, 48), Vector2(96, 96)), false, modulate)
	else:
		canvas.draw_circle(center, 36.0, SLATE)
		canvas.draw_arc(center, 40.0, 0.0, TAU, 32, pin["ring"], 3.0)
	if index == selected:
		canvas.draw_arc(center, 54.0, 0.0, TAU, 40, CYAN, 4.0)
	var font := ThemeDB.fallback_font
	var label := str(pin["name"])
	var plate_w := 168.0 if label.length() > 8 else 120.0
	var plate_h := 42.0 if soon else 26.0
	var plate := Rect2(center.x - plate_w * 0.5, center.y + 50.0, plate_w, plate_h)
	canvas.draw_rect(plate, Color(INK, 0.88))
	canvas.draw_rect(plate, SLATE, false, 1.0)
	canvas.draw_string(font, plate.position + Vector2(8, 18), label, HORIZONTAL_ALIGNMENT_CENTER, plate_w - 16.0, 13, Color.WHITE)
	if soon:
		canvas.draw_string(font, plate.position + Vector2(8, 35), "COMING SOON", HORIZONTAL_ALIGNMENT_CENTER, plate_w - 16.0, 11, Color(0.7, 0.72, 0.74))


func _draw_van() -> void:
	var tex := _tex("hub_van_token")
	var rect := Rect2(van_pos - Vector2(24, 16), Vector2(48, 32))
	if tex != null:
		if van_face < 0.0:
			canvas.draw_set_transform(van_pos, 0.0, Vector2(-1, 1))
			canvas.draw_texture_rect(tex, Rect2(Vector2(-24, -16), Vector2(48, 32)), false)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			canvas.draw_texture_rect(tex, rect, false)
	else:
		canvas.draw_rect(rect, EMERALD)
		canvas.draw_rect(Rect2(van_pos + Vector2(4, -8), Vector2(12, 10)), INK)
