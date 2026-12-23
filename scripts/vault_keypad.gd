extends CanvasLayer

## Blueprint Comic keypad for the Floor 3 Grand Vault.

signal digit_pressed(digit: int)
signal clear_pressed
signal enter_pressed
signal close_pressed

var panel: ColorRect
var known_label: Label
var entry_label: Label
var status_label: Label
var entry: String = ""
var shake_left: float = 0.0
var flash_left: float = 0.0
var flash_color: Color = Color.WHITE


func _ready() -> void:
	layer = 20
	visible = false
	_build()


func open_keypad(known: String) -> void:
	visible = true
	entry = ""
	status_label.text = ""
	known_label.text = "KNOWN: %s" % known
	_refresh_entry()
	panel.modulate = Color.WHITE


func close_keypad() -> void:
	visible = false
	entry = ""


func set_known(known: String) -> void:
	known_label.text = "KNOWN: %s" % known


func type_digit(digit: int) -> void:
	if entry.length() >= 3:
		return
	entry += str(digit)
	_refresh_entry()


func backspace() -> void:
	if entry.length() > 0:
		entry = entry.substr(0, entry.length() - 1)
	_refresh_entry()


func clear_entry() -> void:
	entry = ""
	_refresh_entry()


func show_wrong() -> void:
	status_label.text = "WRONG CODE - ALARM PING!"
	status_label.add_theme_color_override("font_color", HeistConfig.COLOR_KEYPAD_BAD)
	shake_left = 0.35
	flash_left = 0.35
	flash_color = HeistConfig.COLOR_KEYPAD_BAD


func show_short() -> void:
	shake_left = 0.25


func tick_keypad(delta: float) -> void:
	if not visible:
		return
	if shake_left > 0.0:
		shake_left = maxf(0.0, shake_left - delta)
		panel.position.x = 390.0 + sin(shake_left * 40.0) * 8.0
	else:
		panel.position.x = 390.0
	if flash_left > 0.0:
		flash_left = maxf(0.0, flash_left - delta)
		panel.color = HeistConfig.COLOR_KEYPAD_NAVY.lerp(flash_color, flash_left / 0.35)
	else:
		panel.color = HeistConfig.COLOR_KEYPAD_NAVY


func _refresh_entry() -> void:
	var shown := ""
	for i in 3:
		if i > 0:
			shown += "  "
		shown += entry[i] if i < entry.length() else "_"
	entry_label.text = shown


func _build() -> void:
	var outline := ColorRect.new()
	outline.position = Vector2(386.0, 136.0)
	outline.size = Vector2(508.0, 448.0)
	outline.color = Color(0.04, 0.05, 0.08)
	outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outline)
	panel = ColorRect.new()
	panel.position = Vector2(390.0, 140.0)
	panel.size = Vector2(500.0, 440.0)
	panel.color = HeistConfig.COLOR_KEYPAD_NAVY
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var title := _label(Vector2(20.0, 16.0), 26, HeistConfig.COLOR_VAULT_TRIM)
	title.text = "GRAND VAULT"
	title.size = Vector2(460.0, 32.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	known_label = _label(Vector2(20.0, 56.0), 18, Color(0.95, 0.82, 0.40))
	known_label.size = Vector2(460.0, 24.0)
	known_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	entry_label = _label(Vector2(20.0, 90.0), 32, Color(0.96, 0.97, 0.94))
	entry_label.size = Vector2(460.0, 40.0)
	entry_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label = _label(Vector2(20.0, 132.0), 16, HeistConfig.COLOR_KEYPAD_BAD)
	status_label.size = Vector2(460.0, 22.0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var keys := [
		[1, 2, 3],
		[4, 5, 6],
		[7, 8, 9],
	]
	for row in keys.size():
		for col in 3:
			_digit_button(keys[row][col], Vector2(70.0 + col * 120.0, 170.0 + row * 52.0))
	_text_button("CLR", Vector2(70.0, 326.0), func(): clear_pressed.emit())
	_digit_button(0, Vector2(190.0, 326.0))
	_text_button("ENTER", Vector2(310.0, 326.0), func(): enter_pressed.emit())
	_text_button("CLOSE", Vector2(190.0, 378.0), func(): close_pressed.emit())
	var hint := _label(Vector2(20.0, 412.0), 13, Color(0.75, 0.82, 0.90))
	hint.text = "0-9 Type - ENTER Confirm - ESC Close"
	hint.size = Vector2(460.0, 18.0)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _digit_button(digit: int, pos: Vector2) -> void:
	_text_button(str(digit), pos, func(): digit_pressed.emit(digit))


func _text_button(text: String, pos: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = Vector2(100.0, 42.0)
	button.pressed.connect(callback)
	panel.add_child(button)


func _label(pos: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	panel.add_child(label)
	return label
