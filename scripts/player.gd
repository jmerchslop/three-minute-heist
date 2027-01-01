extends CharacterBody2D

## Moves the thief, tracks sneak, bag loot, and the detection meter.

var facing: Vector2 = Vector2.DOWN
var sneaking: bool = false
var detection: float = 0.0
var drain_hold: float = 0.0
var bag_slots: int = 0
var bag_cash: int = 0
var cracking: bool = false
var crack_target: Node2D = null
var frozen: bool = false
var bag_capacity: int = HeistConfig.BAG_CAPACITY
var walk_speed: float = HeistConfig.PLAYER_SPEED
var sneak_speed: float = HeistConfig.SNEAK_SPEED
var sneak_fill_rate: float = 1.0
var adrenaline: bool = false
var alarm_active: bool = false
var masked: bool = false
var mask_progress: float = 0.0
var flash_left: float = 0.0
var overloaded_item = null
var bag_tier_name: String = "STANDARD BAG"
var footstep_distance: float = 0.0
var footstep_started: bool = false

signal footstep(sneaking: bool)


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | HeistConfig.PROP_LAYER
	motion_mode = MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = HeistConfig.PLAYER_RADIUS
	shape.shape = circle
	add_child(shape)
	reset_player()


func reset_player(spawn: Vector2 = HeistConfig.PLAYER_SPAWN) -> void:
	global_position = spawn
	velocity = Vector2.ZERO
	facing = Vector2.DOWN
	sneaking = false
	detection = 0.0
	drain_hold = HeistConfig.DETECT_DRAIN_DELAY
	bag_slots = 0
	bag_cash = 0
	cracking = false
	crack_target = null
	alarm_active = false
	masked = false
	mask_progress = 0.0
	flash_left = 0.0
	overloaded_item = null
	queue_redraw()


func set_masked(value: bool) -> void:
	masked = value
	mask_progress = 0.0
	if value:
		flash_left = HeistConfig.GO_CRIMINAL_FLASH_TIME
	queue_redraw()


func apply_upgrades(run_state: RunState) -> void:
	bag_capacity = HeistConfig.BAG_CAPACITY
	walk_speed = HeistConfig.PLAYER_SPEED
	sneak_speed = HeistConfig.SNEAK_SPEED
	sneak_fill_rate = 1.0
	adrenaline = false
	if run_state == null:
		return
	bag_capacity = run_state.bag_capacity()
	bag_tier_name = run_state.bag_tier_name()
	if run_state.has_upgrade(HeistConfig.UPGRADE_SOFT_SOLES):
		sneak_speed = HeistConfig.SNEAK_SPEED * HeistConfig.SOFT_SOLES_SPEED_MULT
		sneak_fill_rate = HeistConfig.SOFT_SOLES_DETECT_RATE
	if run_state.has_upgrade(HeistConfig.UPGRADE_ADRENALINE):
		adrenaline = true


func is_sneaking() -> bool:
	return sneaking


func bag_label() -> String:
	return "%s: %d/%d" % [bag_tier_name, used_slots(), bag_capacity]


func used_slots() -> int:
	var used := bag_slots
	if overloaded_item != null:
		used += int(overloaded_item["slots"])
	return used


func is_overloaded() -> bool:
	return overloaded_item != null


func has_room_for(slots: int) -> bool:
	return bag_slots + slots <= bag_capacity


func add_loot(cash: int, slots: int) -> void:
	bag_cash += cash
	bag_slots += slots


func take_greed_carry(item: Dictionary) -> void:
	overloaded_item = item.duplicate()
	bag_cash += int(item["cash"])
	queue_redraw()


func clear_overload() -> Dictionary:
	var item: Dictionary = {}
	if overloaded_item != null:
		item = overloaded_item.duplicate()
		bag_cash -= int(item["cash"])
		overloaded_item = null
	queue_redraw()
	return item


func current_speed() -> float:
	var speed := sneak_speed if sneaking else walk_speed
	if adrenaline and alarm_active:
		speed *= HeistConfig.ADRENALINE_SPEED_MULT
	if is_overloaded():
		speed *= HeistConfig.OVERLOAD_SPEED_MULT
	return speed


func update_detection(delta: float, seen: bool) -> void:
	if seen:
		drain_hold = HeistConfig.DETECT_DRAIN_DELAY
		var fill_time := HeistConfig.DETECT_FILL_TIME
		if sneaking:
			fill_time = HeistConfig.DETECT_FILL_TIME_SNEAK / sneak_fill_rate
		detection = minf(1.0, detection + delta / fill_time)
	else:
		if drain_hold > 0.0:
			drain_hold = maxf(0.0, drain_hold - delta)
		else:
			detection = maxf(0.0, detection - delta / HeistConfig.DETECT_DRAIN_TIME)
		if detection <= 0.0:
			drain_hold = HeistConfig.DETECT_DRAIN_DELAY
	queue_redraw()


func reset_footsteps() -> void:
	footstep_distance = 0.0
	footstep_started = false


func tick_move(delta: float, allow_move: bool) -> void:
	var before := global_position
	if frozen or not allow_move:
		velocity = Vector2.ZERO
		sneaking = Input.is_action_pressed("sneak")
		move_and_slide()
		queue_redraw()
		reset_footsteps()
		return

	sneaking = Input.is_action_pressed("sneak")
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if cracking:
		velocity = Vector2.ZERO
	else:
		velocity = direction * current_speed()
		if direction != Vector2.ZERO:
			facing = direction.normalized()
	move_and_slide()
	queue_redraw()
	_track_footsteps(before)
	# Keep delta referenced so the tick signature stays consistent.
	if delta < 0.0:
		pass


func _track_footsteps(before: Vector2) -> void:
	if cracking:
		reset_footsteps()
		return
	var moved := global_position.distance_to(before)
	if moved < 0.5:
		reset_footsteps()
		return
	footstep_distance += moved
	var spacing := 60.0 if sneaking else 66.0
	var need := 20.0 if not footstep_started else spacing
	if footstep_distance >= need:
		footstep_distance = 0.0
		footstep_started = true
		footstep.emit(sneaking)


func tick_flash(delta: float) -> void:
	if flash_left > 0.0:
		flash_left = maxf(0.0, flash_left - delta)
		queue_redraw()


func sprite_texture() -> Texture2D:
	return ArtPack.THIEF_CRIMINAL if masked else ArtPack.THIEF_CIVILIAN


func bundle_texture() -> Texture2D:
	if not is_overloaded():
		return null
	return ArtPack.LOOT_BUNDLE


func _draw() -> void:
	var tint := Color.WHITE
	if flash_left > 0.0:
		tint = Color(1.0, 1.0, 0.85)
	ArtPack.draw_centered(self, sprite_texture(), ArtPack.SIZE_THIEF, facing.angle(), tint)
	if is_overloaded():
		var back := -facing.normalized() * 16.0
		draw_set_transform(back, facing.angle(), Vector2.ONE)
		draw_texture_rect(ArtPack.LOOT_BUNDLE, Rect2(-ArtPack.SIZE_BUNDLE * 0.5, ArtPack.SIZE_BUNDLE), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if mask_progress > 0.0:
		var ratio := clampf(mask_progress / HeistConfig.MASK_HOLD_TIME, 0.0, 1.0)
		draw_arc(Vector2.ZERO, 20.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 28, Color(0.95, 0.82, 0.25), 3.0)

	# Detection ring above the player.
	var ring_center := Vector2(0.0, -24.0)
	draw_arc(ring_center, 8.0, 0.0, TAU, 24, Color(0.1, 0.1, 0.1, 0.55), 2.5)
	if detection > 0.0:
		var color := HeistConfig.COLOR_CONE_YELLOW
		if detection > 0.66:
			color = HeistConfig.COLOR_CONE_RED
		elif detection > 0.33:
			color = HeistConfig.COLOR_CONE_ORANGE
		color.a = 1.0
		draw_arc(ring_center, 8.0, -PI * 0.5, -PI * 0.5 + TAU * detection, 24, color, 2.5)
