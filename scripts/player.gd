extends CharacterBody2D

## Moves the thief, tracks sneak, bag loot, and the detection meter.

var facing: Vector2 = Vector2.DOWN
var sneaking: bool = false
var detection: float = 0.0
var bag_slots: int = 0
var bag_cash: int = 0
var cracking: bool = false
var crack_target: Node2D = null
var frozen: bool = false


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
	detection = 0.0
	bag_slots = 0
	bag_cash = 0
	cracking = false
	crack_target = null
	queue_redraw()


func is_sneaking() -> bool:
	return sneaking


func bag_label() -> String:
	return "BAG %d/%d" % [bag_slots, HeistConfig.BAG_CAPACITY]


func has_room_for(slots: int) -> bool:
	return bag_slots + slots <= HeistConfig.BAG_CAPACITY


func add_loot(cash: int, slots: int) -> void:
	bag_cash += cash
	bag_slots += slots


func update_detection(delta: float, seen: bool) -> void:
	if seen:
		var fill_time := HeistConfig.DETECT_FILL_TIME_SNEAK if sneaking else HeistConfig.DETECT_FILL_TIME
		detection = minf(1.0, detection + delta / fill_time)
	else:
		detection = maxf(0.0, detection - delta / HeistConfig.DETECT_DRAIN_TIME)
	queue_redraw()


func tick_move(delta: float, allow_move: bool) -> void:
	if frozen or not allow_move:
		velocity = Vector2.ZERO
		sneaking = Input.is_action_pressed("sneak")
		move_and_slide()
		queue_redraw()
		return

	sneaking = Input.is_action_pressed("sneak")
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if cracking:
		velocity = Vector2.ZERO
	else:
		var speed := HeistConfig.SNEAK_SPEED if sneaking else HeistConfig.PLAYER_SPEED
		velocity = direction * speed
		if direction != Vector2.ZERO:
			facing = direction.normalized()
	move_and_slide()
	queue_redraw()
	# Keep delta referenced so the tick signature stays consistent.
	if delta < 0.0:
		pass


func _draw() -> void:
	draw_circle(Vector2.ZERO, HeistConfig.PLAYER_RADIUS, HeistConfig.COLOR_PLAYER)
	draw_circle(Vector2.ZERO, HeistConfig.PLAYER_RADIUS, Color(0.05, 0.25, 0.28), false, 2.0)
	var notch := facing.normalized() * (HeistConfig.PLAYER_RADIUS + 2.0)
	draw_circle(notch, 3.5, Color(0.08, 0.35, 0.38))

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
