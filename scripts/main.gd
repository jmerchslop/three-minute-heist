extends Node2D

## Owns heist phase, alarm, countdown, cracking, results, pause, and restart.

enum Phase { PREP, ALARM, ESCAPED, BUSTED }

@onready var map: Node2D = $Map
@onready var containers_root: Node2D = $Containers
@onready var guards_root: Node2D = $Guards
@onready var player: CharacterBody2D = $Player
@onready var van: Area2D = $Van
@onready var hud: CanvasLayer = $HUD
@onready var pause_layer: CanvasLayer = $PauseLayer

var phase: Phase = Phase.PREP
var alarm_started: bool = false
var countdown: float = 0.0
var countdown_running: bool = false
var banner_left: float = 0.0
var bag_full_left: float = 0.0
var grab_loot_left: float = 0.0
var paused: bool = false
var containers: Array = []
var guards: Array = []
var boot_ok: bool = false


func _ready() -> void:
	_spawn_containers()
	_spawn_guards()
	reset_heist()
	boot_ok = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		reset_heist()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		set_paused(not paused)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if paused:
		return
	simulate(delta)


func simulate(delta: float) -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		_refresh_hud()
		return

	var playing := phase == Phase.PREP or phase == Phase.ALARM
	_update_crack(delta, playing)
	player.tick_move(delta, playing and not player.cracking)

	for guard in guards:
		guard.tick_patrol(delta)

	_update_detection(delta)
	_update_timers(delta)
	_try_van_escape()
	_check_countdown_bust()
	hud.tick_hud(delta)
	_refresh_hud()


func reset_heist() -> void:
	phase = Phase.PREP
	alarm_started = false
	countdown = 0.0
	countdown_running = false
	banner_left = 0.0
	bag_full_left = 0.0
	grab_loot_left = 0.0
	set_paused(false)
	player.reset_player()
	for container in containers:
		container.reset_container()
	for guard in guards:
		guard.reset_guard()
		guard.set_alarm_mode(false)
		guard.set_detection_tint(0.0)
	hud.show_message("")
	_refresh_hud()


func set_paused(value: bool) -> void:
	paused = value
	pause_layer.set_paused_visible(paused)


func start_alarm() -> void:
	if alarm_started:
		return
	alarm_started = true
	phase = Phase.ALARM
	countdown = HeistConfig.COUNTDOWN_START
	countdown_running = true
	banner_left = HeistConfig.ALARM_BANNER_TIME
	player.detection = 0.0
	for guard in guards:
		guard.set_alarm_mode(true)
	_refresh_hud()


func finish_container(container: Node2D) -> void:
	if container == null or container.opened:
		return
	if not player.has_room_for(container.slot_cost):
		bag_full_left = HeistConfig.BAG_FULL_TIME
		container.crack_progress = 0.0
		player.cracking = false
		player.crack_target = null
		return
	player.add_loot(container.cash_value, container.slot_cost)
	container.opened = true
	container.crack_progress = 0.0
	container.queue_redraw()
	player.cracking = false
	player.crack_target = null
	if container.wired:
		start_alarm()


func try_escape() -> bool:
	if phase != Phase.PREP and phase != Phase.ALARM:
		return false
	if not van.player_inside(player):
		return false
	if player.bag_cash < 1:
		grab_loot_left = 1.0
		hud.show_message("GRAB SOME LOOT FIRST")
		return false
	phase = Phase.ESCAPED
	countdown_running = false
	hud.show_escaped(player.bag_cash, countdown, alarm_started)
	return true


func force_bust() -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED:
		return
	phase = Phase.BUSTED
	countdown_running = false
	hud.show_busted(player.bag_cash)


func is_countdown_visible() -> bool:
	return countdown_running and (phase == Phase.ALARM)


func get_phase_name() -> String:
	match phase:
		Phase.PREP:
			return "PREP"
		Phase.ALARM:
			return "ALARM"
		Phase.ESCAPED:
			return "ESCAPED"
		Phase.BUSTED:
			return "BUSTED"
	return "UNKNOWN"


func get_container_by_kind(kind: int) -> Node2D:
	for container in containers:
		if container.kind == kind:
			return container
	return null


func get_containers_by_kind(kind: int) -> Array:
	var found: Array = []
	for container in containers:
		if container.kind == kind:
			found.append(container)
	return found


func any_guard_sees_player() -> bool:
	for guard in guards:
		if guard.can_see(player):
			return true
	return false


func _spawn_containers() -> void:
	_add_container(LootContainer.Kind.MAIN_WIRED, HeistConfig.MAIN_SAFE_POS)
	_add_container(LootContainer.Kind.HIGH_TIER, HeistConfig.HIGH_TIER_WATCH_POS)
	_add_container(LootContainer.Kind.HIGH_TIER, HeistConfig.HIGH_TIER_DUST_POS)
	_add_container(LootContainer.Kind.DECOY, HeistConfig.DECOY_POS_A)
	_add_container(LootContainer.Kind.DECOY, HeistConfig.DECOY_POS_B)
	_add_container(LootContainer.Kind.DRAWER, HeistConfig.DRAWER_POS_A)
	_add_container(LootContainer.Kind.DRAWER, HeistConfig.DRAWER_POS_B)
	_add_container(LootContainer.Kind.DRAWER, HeistConfig.DRAWER_POS_C)


func _add_container(kind: int, pos: Vector2) -> void:
	var container := Node2D.new()
	container.set_script(load("res://scripts/loot_container.gd"))
	containers_root.add_child(container)
	container.setup(kind, pos)
	containers.append(container)


func _spawn_guards() -> void:
	for i in HeistConfig.GUARD_COUNT:
		var guard := CharacterBody2D.new()
		guard.set_script(load("res://scripts/guard.gd"))
		guards_root.add_child(guard)
		guard.setup(HeistConfig.GUARD_PATROLS[i], HeistConfig.WATCH_SAFE_POS)
		guard.player_ref = player
		guards.append(guard)


func _update_crack(delta: float, playing: bool) -> void:
	if not playing:
		player.cracking = false
		player.crack_target = null
		return

	var target := _nearest_closed_container()
	var holding := Input.is_action_pressed("interact")
	if target == null or not holding:
		if player.crack_target != null:
			player.crack_target.crack_progress = 0.0
			player.crack_target.queue_redraw()
		player.cracking = false
		player.crack_target = null
		return

	if player.crack_target != target:
		if player.crack_target != null:
			player.crack_target.crack_progress = 0.0
			player.crack_target.queue_redraw()
		target.crack_progress = 0.0

	player.cracking = true
	player.crack_target = target
	target.crack_progress += delta
	target.queue_redraw()
	if target.crack_progress >= target.hold_time:
		finish_container(target)


func _nearest_closed_container() -> Node2D:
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
	if phase != Phase.PREP and phase != Phase.ALARM:
		return
	var seen := any_guard_sees_player()
	player.update_detection(delta, seen)
	for guard in guards:
		guard.set_detection_tint(player.detection)
	if player.detection >= 1.0:
		if phase == Phase.PREP:
			start_alarm()
		elif phase == Phase.ALARM:
			force_bust()


func _update_timers(delta: float) -> void:
	if banner_left > 0.0:
		banner_left = maxf(0.0, banner_left - delta)
	if bag_full_left > 0.0:
		bag_full_left = maxf(0.0, bag_full_left - delta)
	if grab_loot_left > 0.0:
		grab_loot_left = maxf(0.0, grab_loot_left - delta)
	if countdown_running and phase == Phase.ALARM:
		countdown = maxf(0.0, countdown - delta)


func _try_van_escape() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	if van.player_inside(player):
		try_escape()


func _check_countdown_bust() -> void:
	if phase != Phase.ALARM:
		return
	if countdown > 0.0:
		return
	if van.player_inside(player) and player.bag_cash >= 1:
		return
	force_bust()


func _refresh_hud() -> void:
	if phase == Phase.PREP:
		hud.show_prep(player.bag_label())
	elif phase == Phase.ALARM:
		hud.show_alarm(player.bag_label(), countdown, banner_left)
	elif phase == Phase.ESCAPED:
		hud.show_escaped(player.bag_cash, countdown, alarm_started)
	elif phase == Phase.BUSTED:
		hud.show_busted(player.bag_cash)

	if bag_full_left > 0.0:
		hud.show_message("BAG FULL")
	elif grab_loot_left > 0.0:
		hud.show_message("GRAB SOME LOOT FIRST")
	elif phase == Phase.PREP or phase == Phase.ALARM:
		hud.show_message("")
