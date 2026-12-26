extends CanvasLayer

## Getaway Van shop overlay: offers, buy, reroll, and next heist.

signal buy_pressed(index: int)
signal reroll_pressed
signal next_heist_pressed
signal buy_smoke_pressed
signal buy_emp_pressed

var run_state: RunState
var offers: Array[String] = []
var sold: Array[bool] = []
var rng := RandomNumberGenerator.new()

var root_panel: ColorRect
var title_label: Label
var banked_label: Label
var next_job_label: Label
var preview_label: Label
var owned_label: Label
var empty_label: Label
var reroll_button: Button
var next_button: Button
var cards: Array = []
var gadgets_label: Label
var smoke_label: Label
var emp_label: Label
var smoke_button: Button
var emp_button: Button


func _ready() -> void:
	layer = 15
	visible = false
	rng.randomize()
	_build_ui()


func open_shop(p_run_state: RunState) -> void:
	run_state = p_run_state
	visible = true
	roll_offers()
	refresh()


func close_shop() -> void:
	visible = false


func roll_offers(previous: Array[String] = []) -> void:
	offers.clear()
	sold.clear()
	if run_state == null:
		return
	var pool: Array[String] = run_state.unowned_upgrades()
	_shuffle(pool)
	var count := mini(HeistConfig.SHOP_OFFER_COUNT, pool.size())
	for i in count:
		offers.append(pool[i])
		sold.append(false)
	var attempts := 0
	while previous.size() > 0 and offers == previous and pool.size() > offers.size() and attempts < 12:
		_shuffle(pool)
		offers.clear()
		sold.clear()
		for i in count:
			offers.append(pool[i])
			sold.append(false)
		attempts += 1


func can_reroll() -> bool:
	if run_state == null:
		return false
	if run_state.banked_cash < HeistConfig.REROLL_COST:
		return false
	if run_state.unowned_upgrades().size() <= 2:
		return false
	return true


func buy_offer(index: int) -> bool:
	if run_state == null or index < 0 or index >= offers.size():
		return false
	if sold[index]:
		return false
	var upgrade_id := offers[index]
	if not run_state.buy_upgrade(upgrade_id):
		return false
	sold[index] = true
	refresh()
	return true


func reroll() -> bool:
	if not can_reroll():
		return false
	if not run_state.spend_reroll():
		return false
	var previous: Array[String] = offers.duplicate()
	roll_offers(previous)
	refresh()
	return true


func refresh() -> void:
	if run_state == null:
		return
	banked_label.text = "BANKED: $%d" % run_state.banked_cash
	var next_job := mini(run_state.job_number + 1, HeistConfig.JOB_COUNT)
	var job: Dictionary = HeistConfig.job_data(next_job)
	next_job_label.text = "NEXT JOB: %d/3 - %s" % [next_job, job["name"]]
	preview_label.text = str(job["preview"])
	var names := run_state.owned_upgrade_names()
	if names.is_empty():
		owned_label.text = "OWNED UPGRADES\nNone yet"
	else:
		owned_label.text = "OWNED UPGRADES\n" + "\n".join(names)

	var unowned_count := run_state.unowned_upgrades().size()
	empty_label.visible = unowned_count == 0
	empty_label.text = "ALL UPGRADES OWNED"

	for i in cards.size():
		var card: Dictionary = cards[i]
		if i >= offers.size():
			card["panel"].visible = false
			continue
		card["panel"].visible = true
		var upgrade_id := offers[i]
		var def: Dictionary = HeistConfig.UPGRADE_DEFS[upgrade_id]
		var price: int = int(def["price"])
		card["name"].text = str(def["name"])
		card["desc"].text = str(def["desc"])
		card["price"].text = "$%d" % price
		var is_sold: bool = sold[i]
		var affordable := run_state.banked_cash >= price and not is_sold
		var icon: TextureRect = card["icon"]
		icon.texture = ArtPack.upgrade_icon(upgrade_id)
		icon.visible = icon.texture != null
		if is_sold:
			card["panel"].color = HeistConfig.COLOR_CARD_SOLD
			card["buy"].text = "SOLD"
			card["buy"].disabled = true
			icon.modulate = Color(1, 1, 1, 0.4)
		elif affordable:
			card["panel"].color = HeistConfig.COLOR_CARD
			card["buy"].text = "BUY"
			card["buy"].disabled = false
			icon.modulate = Color.WHITE
		else:
			card["panel"].color = HeistConfig.COLOR_CARD_GREY
			card["buy"].text = "BUY"
			card["buy"].disabled = true
			icon.modulate = Color(1, 1, 1, 0.45)

	reroll_button.disabled = not can_reroll()
	reroll_button.text = "REROLL - $%d" % HeistConfig.REROLL_COST
	_refresh_gadgets()


func buy_smoke() -> bool:
	if run_state == null:
		return false
	var bought := run_state.buy_smoke()
	refresh()
	return bought


func buy_emp() -> bool:
	if run_state == null:
		return false
	var bought := run_state.buy_emp()
	refresh()
	return bought


func _refresh_gadgets() -> void:
	if run_state == null or smoke_label == null:
		return
	smoke_label.text = "Smoke Bomb x%d / %d" % [run_state.smoke_charges, HeistConfig.GADGET_MAX_CHARGES]
	emp_label.text = "EMP Pulse x%d / %d" % [run_state.emp_charges, HeistConfig.GADGET_MAX_CHARGES]
	var smoke_ok := run_state.banked_cash >= HeistConfig.SMOKE_PRICE and run_state.smoke_charges < HeistConfig.GADGET_MAX_CHARGES
	var emp_ok := run_state.banked_cash >= HeistConfig.EMP_PRICE and run_state.emp_charges < HeistConfig.GADGET_MAX_CHARGES
	smoke_button.disabled = not smoke_ok
	emp_button.disabled = not emp_ok
	smoke_button.text = "BUY SMOKE - $%d" % HeistConfig.SMOKE_PRICE
	emp_button.text = "BUY EMP - $%d" % HeistConfig.EMP_PRICE


func _build_ui() -> void:
	root_panel = ColorRect.new()
	root_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_panel.color = HeistConfig.COLOR_SHOP_BG
	root_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root_panel)

	title_label = _label(Vector2(40.0, 24.0), 36, HeistConfig.COLOR_SHOP_TITLE)
	title_label.text = "GETAWAY VAN"
	banked_label = _label(Vector2(40.0, 72.0), 22, Color(0.92, 0.94, 0.90))
	next_job_label = _label(Vector2(40.0, 104.0), 22, Color(0.92, 0.94, 0.90))
	preview_label = _label(Vector2(40.0, 132.0), 16, Color(0.75, 0.80, 0.78))
	owned_label = _label(Vector2(980.0, 72.0), 16, Color(0.92, 0.94, 0.90))
	owned_label.size = Vector2(260.0, 180.0)
	empty_label = _label(Vector2(40.0, 360.0), 24, Color(0.92, 0.94, 0.90))
	empty_label.visible = false

	for i in HeistConfig.SHOP_OFFER_COUNT:
		cards.append(_make_card(i))

	gadgets_label = _label(Vector2(40.0, 500.0), 20, HeistConfig.COLOR_SHOP_TITLE)
	gadgets_label.text = "GADGETS"
	smoke_label = _label(Vector2(40.0, 532.0), 16, Color(0.92, 0.94, 0.90))
	emp_label = _label(Vector2(360.0, 532.0), 16, Color(0.92, 0.94, 0.90))
	smoke_button = _button(Vector2(40.0, 560.0), Vector2(220.0, 40.0), "BUY SMOKE - $400")
	smoke_button.pressed.connect(_on_buy_smoke)
	emp_button = _button(Vector2(360.0, 560.0), Vector2(220.0, 40.0), "BUY EMP - $500")
	emp_button.pressed.connect(_on_buy_emp)

	reroll_button = _button(Vector2(40.0, 640.0), Vector2(220.0, 44.0), "REROLL - $250")
	reroll_button.pressed.connect(_on_reroll)
	next_button = _button(Vector2(1020.0, 640.0), Vector2(220.0, 44.0), "NEXT HEIST")
	next_button.pressed.connect(_on_next)


func _make_card(index: int) -> Dictionary:
	var panel := ColorRect.new()
	panel.position = Vector2(40.0 + float(index) * 300.0, 200.0)
	panel.size = Vector2(280.0, 280.0)
	panel.color = HeistConfig.COLOR_CARD
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.gui_input.connect(_on_card_input.bind(index))
	root_panel.add_child(panel)

	var icon := TextureRect.new()
	icon.position = Vector2(12.0, 12.0)
	icon.size = ArtPack.SIZE_UPGRADE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(icon)

	var name_label := Label.new()
	name_label.position = Vector2(58.0, 16.0)
	name_label.size = Vector2(206.0, 32.0)
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", Color(0.08, 0.10, 0.12))
	panel.add_child(name_label)

	var desc_label := Label.new()
	desc_label.position = Vector2(16.0, 60.0)
	desc_label.size = Vector2(248.0, 90.0)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.add_theme_font_size_override("font_size", 16)
	desc_label.add_theme_color_override("font_color", Color(0.12, 0.14, 0.16))
	panel.add_child(desc_label)

	var price_label := Label.new()
	price_label.position = Vector2(16.0, 160.0)
	price_label.add_theme_font_size_override("font_size", 20)
	price_label.add_theme_color_override("font_color", Color(0.08, 0.10, 0.12))
	panel.add_child(price_label)

	var buy := Button.new()
	buy.position = Vector2(16.0, 210.0)
	buy.size = Vector2(248.0, 44.0)
	buy.text = "BUY"
	buy.pressed.connect(_on_buy.bind(index))
	panel.add_child(buy)

	return {
		"panel": panel,
		"name": name_label,
		"desc": desc_label,
		"price": price_label,
		"buy": buy,
		"icon": icon,
	}


func card_icon_texture(index: int) -> Texture2D:
	if index < 0 or index >= cards.size():
		return null
	return cards[index]["icon"].texture


func _label(pos: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	root_panel.add_child(label)
	return label


func _button(pos: Vector2, size: Vector2, text: String) -> Button:
	var button := Button.new()
	button.position = pos
	button.size = size
	button.text = text
	root_panel.add_child(button)
	return button


func _shuffle(pool: Array[String]) -> void:
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp


func _on_buy(index: int) -> void:
	buy_pressed.emit(index)


func _on_reroll() -> void:
	reroll_pressed.emit()


func _on_next() -> void:
	next_heist_pressed.emit()


func _on_buy_smoke() -> void:
	buy_smoke_pressed.emit()


func _on_buy_emp() -> void:
	buy_emp_pressed.emit()


func _on_card_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		buy_pressed.emit(index)
