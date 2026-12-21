extends Node2D

## Game state for the H1 heist: prep, alarm, countdown, results, and restart.

const HeistConfig = preload("res://scripts/heist_config.gd")
const PlayerScript = preload("res://scripts/player.gd")
const GuardScript = preload("res://scripts/guard.gd")
const ContainerScript = preload("res://scripts/loot_container.gd")
const MapScript = preload("res://scripts/map.gd")
const VanScript = preload("res://scripts/van.gd")
const HudScript = preload("res://scripts/hud.gd")
const PauseScript = preload("res://scripts/pause_layer.gd")

enum Phase { PREP, ALARM, ESCAPED, BUSTED }

var phase: Phase = Phase.PREP
var paused := false
var alarm_started := false
var countdown_running := false
var countdown_left := 0.0
var bag_full_left := 0.0
var crack_target: Node2D = null

var map: Node2D
var containers_root: Node2D
var guards_root: Node2D
var player: CharacterBody2D
var van: Area2D
var hud: CanvasLayer
var pause_layer: CanvasLayer
var world_modulate: CanvasModulate

var containers: Array[Node2D] = []
var guards: Array[CharacterBody2D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_input_map()
	_build_world()
	reset_heist()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		reset_heist()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if paused:
		return
	tick_game(delta)


func toggle_pause() -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		return
	paused = not paused
	pause_layer.set_paused_visible(paused)


func reset_heist() -> void:
	paused = false
	pause_layer.set_paused_visible(false)
	phase = Phase.PREP
	alarm_started = false
	countdown_running = false
	countdown_left = 0.0
	bag_full_left = 0.0
	crack_target = null
	world_modulate.color = Color.WHITE
	player.reset_player()
	for container in containers:
		container.reset_container()
	for guard in guards:
		guard.reset_guard()
	hud.show_prep()
	hud.set_bag(player.bag_slots, HeistConfig.BAG_CAPACITY)


func tick_game(delta: float) -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		hud.tick_hud(delta)
		return

	_update_crack(delta)
	player.tick_move(delta)
	for guard in guards:
		guard.tick_patrol(delta)

	_update_detection(delta)
	_update_countdown(delta)
	hud.set_bag(player.bag_slots, HeistConfig.BAG_CAPACITY)
	hud.tick_hud(delta)

	if bag_full_left > 0.0:
		bag_full_left = maxf(0.0, bag_full_left - delta)


func start_alarm() -> void:
	if alarm_started:
		return
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		return
	alarm_started = true
	phase = Phase.ALARM
	countdown_running = true
	countdown_left = HeistConfig.COUNTDOWN_SECONDS
	world_modulate.color = HeistConfig.COLOR_ALARM_TINT
	for guard in guards:
		guard.alarm_mode = true
	hud.show_alarm_banner()
	hud.set_countdown(countdown_left)


func finish_container(container: Node2D) -> String:
	if container.opened:
		return "already_open"
	if not player.bag_has_room(container.slots):
		bag_full_left = HeistConfig.BAG_FULL_LABEL_TIME
		hud.show_bag_full()
		container.crack_progress = 0.0
		container.queue_redraw()
		return "bag_full"
	player.add_loot(container.cash, container.slots)
	container.opened = true
	container.crack_progress = 0.0
	container.queue_redraw()
	hud.set_bag(player.bag_slots, HeistConfig.BAG_CAPACITY)
	if container.wired:
		start_alarm()
	return "opened"


func try_escape() -> String:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		return "already_over"
	if not van.contains_point(player.global_position):
		return "not_in_van"
	if player.cash < HeistConfig.VAN_MIN_CASH:
		hud.show_need_loot()
		return "need_loot"
	phase = Phase.ESCAPED
	countdown_running = false
	hud.show_escaped(player.cash, countdown_left, alarm_started)
	return "escaped"


func bust(lost_cash: int = -1) -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		return
	phase = Phase.BUSTED
	countdown_running = false
	var lost: int = player.cash if lost_cash < 0 else lost_cash
	hud.show_busted(lost)


func player_in_van() -> bool:
	return van.contains_point(player.global_position)


func any_guard_sees_player() -> bool:
	for guard in guards:
		if guard.can_see_point(player.global_position):
			return true
	return false


func get_container(container_id: String) -> Node2D:
	for container in containers:
		if container.container_id == container_id:
			return container
	return null


func get_watch_guard() -> CharacterBody2D:
	for guard in guards:
		if guard.is_watch_guard:
			return guard
	return null


func decoys_have_no_clues() -> bool:
	var decoy_positions: Array[Vector2] = [HeistConfig.DECOY_A_POS, HeistConfig.DECOY_B_POS]
	for pos in decoy_positions:
		if pos.distance_to(HeistConfig.WIRED_SAFE_POS) < 8.0:
			return false
		if pos.distance_to(HeistConfig.GOLD_DUST_POS) < 70.0:
			return false
		if pos.distance_to(HeistConfig.WATCH_POST_POS) < 70.0:
			return false
		if map.cable_points.size() > 0 and map.cable_points[map.cable_points.size() - 1].distance_to(pos) < 40.0:
			return false
	return true


func _update_crack(delta: float) -> void:
	var holding := Input.is_action_pressed("interact")
	if van.contains_point(player.global_position):
		player.cracking = false
		_clear_crack_progress()
		if Input.is_action_just_pressed("interact"):
			try_escape()
		return

	var nearest := _nearest_container_in_range()
	if holding and nearest != null and not nearest.opened:
		player.cracking = true
		if crack_target != nearest:
			_clear_crack_progress()
			crack_target = nearest
		nearest.crack_progress += delta
		nearest.queue_redraw()
		if nearest.crack_progress >= nearest.hold_time:
			finish_container(nearest)
			player.cracking = false
			crack_target = null
	else:
		player.cracking = false
		_clear_crack_progress()


func _clear_crack_progress() -> void:
	if crack_target != null:
		crack_target.crack_progress = 0.0
		crack_target.queue_redraw()
	crack_target = null
	for container in containers:
		if container.crack_progress > 0.0 and not container.opened:
			container.crack_progress = 0.0
			container.queue_redraw()


func _nearest_container_in_range() -> Node2D:
	var best: Node2D = null
	var best_dist := HeistConfig.CRACK_RANGE
	for container in containers:
		if container.opened:
			continue
		var dist := player.global_position.distance_to(container.global_position)
		if dist <= best_dist:
			best_dist = dist
			best = container
	return best


func _update_detection(delta: float) -> void:
	var seen := any_guard_sees_player()
	player.apply_detection(delta, seen)
	for guard in guards:
		guard.set_detection_tint(player.detection)
	if player.detection >= 1.0:
		if phase == Phase.PREP:
			start_alarm()
			player.detection = 0.0
		elif phase == Phase.ALARM:
			bust()


func _update_countdown(delta: float) -> void:
	if not countdown_running:
		return
	countdown_left = maxf(0.0, countdown_left - delta)
	hud.set_countdown(countdown_left)
	if countdown_left <= 0.0 and not player_in_van():
		bust()


func _build_world() -> void:
	world_modulate = CanvasModulate.new()
	world_modulate.name = "WorldModulate"
	add_child(world_modulate)

	map = Node2D.new()
	map.name = "Map"
	map.set_script(MapScript)
	add_child(map)

	containers_root = Node2D.new()
	containers_root.name = "Containers"
	add_child(containers_root)
	_spawn_containers()

	guards_root = Node2D.new()
	guards_root.name = "Guards"
	add_child(guards_root)
	_spawn_guards()

	player = CharacterBody2D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	add_child(player)

	van = Area2D.new()
	van.name = "Van"
	van.set_script(VanScript)
	add_child(van)

	hud = CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(HudScript)
	add_child(hud)

	pause_layer = CanvasLayer.new()
	pause_layer.name = "PauseLayer"
	pause_layer.set_script(PauseScript)
	add_child(pause_layer)


func _spawn_containers() -> void:
	_add_container("drawer_a", ContainerScript.Kind.DRAWER, HeistConfig.DRAWER_A_POS)
	_add_container("drawer_b", ContainerScript.Kind.DRAWER, HeistConfig.DRAWER_B_POS)
	_add_container("drawer_c", ContainerScript.Kind.DRAWER, HeistConfig.DRAWER_C_POS)
	_add_container("decoy_a", ContainerScript.Kind.DECOY, HeistConfig.DECOY_A_POS)
	_add_container("decoy_b", ContainerScript.Kind.DECOY, HeistConfig.DECOY_B_POS)
	_add_container("high_tier_watch", ContainerScript.Kind.HIGH_TIER, HeistConfig.HIGH_TIER_WATCH_POS)
	_add_container("high_tier_gold", ContainerScript.Kind.HIGH_TIER, HeistConfig.HIGH_TIER_GOLD_POS)
	_add_container("wired_main", ContainerScript.Kind.WIRED, HeistConfig.WIRED_SAFE_POS)


func _add_container(container_id: String, kind: int, pos: Vector2) -> void:
	var container := Node2D.new()
	container.name = container_id
	container.set_script(ContainerScript)
	containers_root.add_child(container)
	container.setup(container_id, kind, pos)
	containers.append(container)


func _spawn_guards() -> void:
	# Watch guard: extra waypoint in front of the NW high-tier safe, 2.5 s pause, faces the safe.
	var watch_wps: Array[Vector2] = [
		Vector2(250.0, 125.0),
		Vector2(430.0, 125.0),
		Vector2(430.0, 230.0),
		HeistConfig.WATCH_POST_POS,
		Vector2(250.0, 230.0),
	]
	var watch_pauses: Array[float] = [
		HeistConfig.GUARD_WAYPOINT_PAUSE,
		HeistConfig.GUARD_WAYPOINT_PAUSE,
		HeistConfig.GUARD_WAYPOINT_PAUSE,
		HeistConfig.GUARD_WATCH_PAUSE,
		HeistConfig.GUARD_WAYPOINT_PAUSE,
	]
	var watch_faces: Array[Vector2] = [
		Vector2.ZERO,
		Vector2.ZERO,
		Vector2.ZERO,
		HeistConfig.HIGH_TIER_WATCH_POS,
		Vector2.ZERO,
	]
	_add_guard("GuardWatch", watch_wps, watch_pauses, watch_faces, true, HeistConfig.HIGH_TIER_WATCH_POS)

	# East loop through the NE and East rooms.
	var east_wps: Array[Vector2] = [
		Vector2(860.0, 125.0),
		Vector2(1020.0, 125.0),
		Vector2(1020.0, 230.0),
		Vector2(942.0, 236.0),
		Vector2(942.0, 310.0),
		Vector2(1020.0, 400.0),
		Vector2(860.0, 400.0),
		Vector2(942.0, 310.0),
		Vector2(942.0, 236.0),
	]
	_add_guard("GuardEast", east_wps, _normal_pauses(east_wps.size()), _zero_faces(east_wps.size()), false, Vector2.ZERO)

	# Middle / west loop. Door waypoints keep the path legal.
	var mid_wps: Array[Vector2] = [
		Vector2(250.0, 320.0),
		Vector2(430.0, 320.0),
		Vector2(470.0, 348.0),
		Vector2(540.0, 348.0),
		Vector2(720.0, 370.0),
		Vector2(720.0, 420.0),
		Vector2(540.0, 400.0),
		Vector2(470.0, 348.0),
		Vector2(430.0, 400.0),
	]
	_add_guard("GuardMid", mid_wps, _normal_pauses(mid_wps.size()), _zero_faces(mid_wps.size()), false, Vector2.ZERO)


func _add_guard(guard_name: String, wps: Array[Vector2], pauses: Array[float], faces: Array[Vector2], watch_guard: bool, watch_safe: Vector2) -> void:
	var guard := CharacterBody2D.new()
	guard.name = guard_name
	guard.set_script(GuardScript)
	guards_root.add_child(guard)
	guard.setup(wps, pauses, faces, watch_guard, watch_safe)
	guards.append(guard)


func _normal_pauses(count: int) -> Array[float]:
	var pauses: Array[float] = []
	for i in count:
		pauses.append(HeistConfig.GUARD_WAYPOINT_PAUSE)
	return pauses


func _zero_faces(count: int) -> Array[Vector2]:
	var faces: Array[Vector2] = []
	for i in count:
		faces.append(Vector2.ZERO)
	return faces


func _ensure_input_map() -> void:
	# Input actions also live in project.godot. This keeps headless runs safe if a map entry is missing.
	_ensure_action("move_left", [KEY_A, KEY_LEFT])
	_ensure_action("move_right", [KEY_D, KEY_RIGHT])
	_ensure_action("move_up", [KEY_W, KEY_UP])
	_ensure_action("move_down", [KEY_S, KEY_DOWN])
	_ensure_action("sneak", [KEY_SHIFT])
	_ensure_action("interact", [KEY_E])
	_ensure_action("restart", [KEY_R])
	_ensure_action("pause", [KEY_ESCAPE])


func _ensure_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	if InputMap.action_get_events(action).is_empty():
		for key in keys:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
