extends CanvasLayer

## Blueprint Comic keypad for the Floor 3 Grand Vault.

signal digit_pressed(digit: int)
signal clear_pressed
signal enter_pressed
signal close_pressed

const PANEL_POS := Vector2(460.0, 140.0)
const SLOT_CENTERS := [42.0, 100.0, 157.0]

var panel: Control
var panel_art: TextureRect
var display_art: TextureRect
var status_label: Label
var code_note: TextureRect
var code_note_label: Label
var digit_labels: Array[Label] = []
var buttons: Array[Button] = []
var entry: String = ""
var shake_left: float = 0.0
var flash_left: float = 0.0
var flash_color: Color = Color.WHITE


func _ready() -> void:
	layer = 20
	visible = false
	_build()


func open_keypad(note_text: String) -> void:
	visible = true
	entry = ""
	status_label.text = ""
	code_note_label.text = note_text
	_refresh_entry()
	panel.modulate = Color.WHITE
	panel.position = PANEL_POS
	_place_code_note()


func close_keypad() -> void:
	visible = false
	entry = ""


func code_note_text() -> String:
	return code_note_label.text if code_note_label else ""


func code_note_texture() -> Texture2D:
	return code_note.texture if code_note else null


func has_known_line() -> bool:
	return false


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


func panel_texture() -> Texture2D:
	return panel_art.texture if panel_art else null


func panel_rect() -> Rect2:
	return Rect2(Vector2.ZERO, panel.size)


func control_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for child in panel.get_children():
		if child is Control:
			var control := child as Control
			rects.append(Rect2(control.position, control.size))
	return rects


func display_texture() -> Texture2D:
	return display_art.texture if display_art else null


func button_texture(button: Button, hovered: bool) -> Texture2D:
	var box: StyleBox = button.get_theme_stylebox("hover" if hovered else "normal")
	if box is StyleBoxTexture:
		return (box as StyleBoxTexture).texture
	return null


func tick_keypad(delta: float) -> void:
	if not visible:
		return
	if shake_left > 0.0:
		shake_left = maxf(0.0, shake_left - delta)
		panel.position.x = PANEL_POS.x + sin(shake_left * 40.0) * 8.0
	else:
		panel.position.x = PANEL_POS.x
	if flash_left > 0.0:
		flash_left = maxf(0.0, flash_left - delta)
		panel.modulate = Color.WHITE.lerp(flash_color, flash_left / 0.35)
	else:
		panel.modulate = Color.WHITE


func _refresh_entry() -> void:
	for i in 3:
		digit_labels[i].text = entry[i] if i < entry.length() else "_"


func _build() -> void:
	panel = Control.new()
	panel.position = PANEL_POS
	panel.size = ArtPack.SIZE_KEYPAD_PANEL
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.clip_contents = true
	add_child(panel)

	panel_art = TextureRect.new()
	panel_art.texture = ArtPack.KEYPAD_PANEL
	panel_art.size = ArtPack.SIZE_KEYPAD_PANEL
	panel_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel_art.stretch_mode = TextureRect.STRETCH_SCALE
	panel_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(panel_art)

	var title := _label(Vector2(20.0, 12.0), 24, HeistConfig.COLOR_VAULT_TRIM)
	title.text = "GRAND VAULT"
	title.size = Vector2(320.0, 28.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	display_art = TextureRect.new()
	display_art.texture = ArtPack.KEYPAD_DISPLAY
	display_art.position = Vector2(80.0, 56.0)
	display_art.size = ArtPack.SIZE_KEYPAD_DISPLAY
	display_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display_art.stretch_mode = TextureRect.STRETCH_SCALE
	display_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(display_art)
	for i in 3:
		var digit := _label(Vector2(80.0 + SLOT_CENTERS[i] - 16.0, 68.0), 28, Color(0.96, 0.97, 0.94))
		digit.size = Vector2(32.0, 40.0)
		digit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		digit_labels.append(digit)

	status_label = _label(Vector2(16.0, 122.0), 14, HeistConfig.COLOR_KEYPAD_BAD)
	status_label.size = Vector2(328.0, 16.0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var keys := [
		[1, 2, 3],
		[4, 5, 6],
		[7, 8, 9],
	]
	for row in keys.size():
		for col in 3:
			_digit_button(keys[row][col], Vector2(36.0 + col * 108.0, 140.0 + row * 48.0))
	_text_button("CLR", Vector2(36.0, 284.0), func(): clear_pressed.emit())
	_digit_button(0, Vector2(144.0, 284.0))
	_text_button("ENTER", Vector2(252.0, 284.0), func(): enter_pressed.emit())
	_text_button("CLOSE", Vector2(144.0, 334.0), func(): close_pressed.emit())
	var hint := _label(Vector2(20.0, 386.0), 11, Color(0.75, 0.82, 0.90))
	hint.text = "0-9 Type - ENTER Confirm - ESC Close"
	hint.size = Vector2(320.0, 16.0)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	code_note = TextureRect.new()
	code_note.texture = ArtPack.VAULT_CODE_NOTE
	code_note.size = HeistConfig.VAULT_NOTE_SIZE
	code_note.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	code_note.stretch_mode = TextureRect.STRETCH_SCALE
	code_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(code_note)
	code_note_label = Label.new()
	code_note_label.size = HeistConfig.VAULT_NOTE_SIZE
	code_note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_note_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	code_note_label.add_theme_font_size_override("font_size", HeistConfig.KEYPAD_NOTE_FONT)
	code_note_label.add_theme_color_override("font_color", Color(0.12, 0.08, 0.04))
	code_note_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	code_note.add_child(code_note_label)
	_place_code_note()


func _place_code_note() -> void:
	if code_note == null:
		return
	var note_x := PANEL_POS.x + (ArtPack.SIZE_KEYPAD_PANEL.x - HeistConfig.VAULT_NOTE_SIZE.x) * 0.5
	var above_y := PANEL_POS.y - HeistConfig.VAULT_NOTE_SIZE.y - HeistConfig.VAULT_NOTE_GAP
	if above_y >= 0.0:
		code_note.position = Vector2(note_x, above_y)
	else:
		code_note.position = Vector2(note_x, PANEL_POS.y + ArtPack.SIZE_KEYPAD_PANEL.y + HeistConfig.VAULT_NOTE_GAP)


func _digit_button(digit: int, pos: Vector2) -> void:
	_text_button(str(digit), pos, func(): digit_pressed.emit(digit))


func _text_button(text: String, pos: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = Vector2(72.0, 46.0)
	button.focus_mode = Control.FOCUS_NONE
	_style_button(button)
	button.pressed.connect(callback)
	panel.add_child(button)
	buttons.append(button)


func _style_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _button_box(ArtPack.KEYPAD_BUTTON))
	button.add_theme_stylebox_override("hover", _button_box(ArtPack.KEYPAD_BUTTON_PRESSED))
	button.add_theme_stylebox_override("pressed", _button_box(ArtPack.KEYPAD_BUTTON_PRESSED))
	button.add_theme_stylebox_override("focus", _button_box(ArtPack.KEYPAD_BUTTON_PRESSED))
	button.add_theme_color_override("font_color", Color(0.96, 0.97, 0.94))
	button.add_theme_color_override("font_hover_color", Color(0.96, 0.97, 0.94))
	button.add_theme_color_override("font_pressed_color", Color(0.96, 0.97, 0.94))
	button.add_theme_font_size_override("font_size", 16)


func _button_box(texture: Texture2D) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = texture
	return box


func _label(pos: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	panel.add_child(label)
	return label
