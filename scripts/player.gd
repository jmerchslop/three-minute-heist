extends CharacterBody2D

## Top-down thief: 8-direction move, sneak, bag, and the shared detection meter.

const HeistConfig = preload("res://scripts/heist_config.gd")

var facing := Vector2.DOWN
var sneaking := false
var cracking := false
var detection := 0.0
var bag_slots := 0
var cash := 0
var last_move_dir := Vector2.ZERO


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	motion_mode = MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = HeistConfig.PLAYER_RADIUS
	shape.shape = circle
	add_child(shape)
	reset_player()


func reset_player() -> void:
	global_position = HeistConfig.PLAYER_SPAWN
	velocity = Vector2.ZERO
	facing = Vector2.DOWN
	sneaking = false
	cracking = false
	detection = 0.0
	bag_slots = 0
	cash = 0
	last_move_dir = Vector2.ZERO
	queue_redraw()


func tick_move(_delta: float) -> void:
	if cracking:
		velocity = Vector2.ZERO
		last_move_dir = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	sneaking = Input.is_action_pressed("sneak")
	last_move_dir = dir
	var speed := HeistConfig.SNEAK_SPEED if sneaking else HeistConfig.PLAYER_SPEED
	if dir != Vector2.ZERO:
		facing = dir.normalized()
		velocity = facing * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	queue_redraw()


func is_moving() -> bool:
	return last_move_dir != Vector2.ZERO


func apply_detection(delta: float, in_any_cone: bool) -> void:
	if in_any_cone:
		var fill_time := HeistConfig.DETECT_FILL_SNEAK if sneaking else HeistConfig.DETECT_FILL_NORMAL
		detection = minf(1.0, detection + delta / fill_time)
	else:
		detection = maxf(0.0, detection - delta / HeistConfig.DETECT_DRAIN)
	queue_redraw()


func bag_has_room(slots_needed: int) -> bool:
	return bag_slots + slots_needed <= HeistConfig.BAG_CAPACITY


func add_loot(amount: int, slots_needed: int) -> bool:
	if not bag_has_room(slots_needed):
		return false
	bag_slots += slots_needed
	cash += amount
	return true


func _draw() -> void:
	draw_circle(Vector2.ZERO, HeistConfig.PLAYER_RADIUS, HeistConfig.COLOR_PLAYER)
	draw_circle(Vector2.ZERO, HeistConfig.PLAYER_RADIUS, Color(0.05, 0.25, 0.28), false, 2.0)
	var notch := facing.normalized() * (HeistConfig.PLAYER_RADIUS + 5.0)
	draw_line(Vector2.ZERO, notch, Color(0.05, 0.20, 0.22), 3.0)
	_draw_detection_meter()


func _draw_detection_meter() -> void:
	var center := Vector2(0, -26)
	draw_arc(center, 9.0, 0.0, TAU, 20, Color(0.15, 0.15, 0.18, 0.8), 3.0)
	if detection > 0.0:
		var color := Color(1.0, 0.9, 0.2).lerp(Color(0.95, 0.15, 0.12), detection)
		draw_arc(center, 9.0, -PI * 0.5, -PI * 0.5 + TAU * detection, 20, color, 3.0)
