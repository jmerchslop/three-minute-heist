extends Node2D

## Owns heist phase, alarm, countdown, cracking, results, pause, restart, run flow, cameras, and gadgets.

enum Phase { PREP, ALARM, ESCAPED, BUSTED, SHOP, RUN_COMPLETE }

@onready var map: Node2D = $Map
@onready var containers_root: Node2D = $Containers
@onready var guards_root: Node2D = $Guards
@onready var cameras_root: Node2D = $Cameras
@onready var effects_root: Node2D = $Effects
@onready var player: CharacterBody2D = $Player
@onready var van: Area2D = $Van
@onready var hud: CanvasLayer = $HUD
@onready var pause_layer: CanvasLayer = $PauseLayer
@onready var run_state: RunState = $RunState
@onready var van_shop: CanvasLayer = $VanShop

var phase: Phase = Phase.PREP
var alarm_started: bool = false
var countdown: float = 0.0
var countdown_running: bool = false
var countdown_pause_left: float = 0.0
var banner_left: float = 0.0
var bag_full_left: float = 0.0
var grab_loot_left: float = 0.0
var escape_banner_left: float = 0.0
var last_take: int = 0
var paused: bool = false
var containers: Array = []
var guards: Array = []
var cameras: Array = []
var smoke_clouds: Array = []
var emp_ring_left: float = 0.0
var emp_ring_radius: float = 0.0
var current_layout: Dictionary = {}
var boot_ok: bool = false


func _ready() -> void:
	van_shop.buy_pressed.connect(_on_shop_buy)
	van_shop.reroll_pressed.connect(_on_shop_reroll)
	van_shop.next_heist_pressed.connect(go_to_next_heist)
	van_shop.buy_smoke_pressed.connect(_on_shop_buy_smoke)
	van_shop.buy_emp_pressed.connect(_on_shop_buy_emp)
	hud.play_again_button.pressed.connect(start_new_run)
	start_new_run()
	boot_ok = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_handle_restart()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		if phase == Phase.PREP or phase == Phase.ALARM:
			set_paused(not paused)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("smoke"):
		use_smoke()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("emp"):
		use_emp()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if paused:
		return
	simulate(delta)


func simulate(delta: float) -> void:
	if phase == Phase.ESCAPED:
		escape_banner_left = maxf(0.0, escape_banner_left - delta)
		if escape_banner_left <= 0.0:
			open_shop()
		hud.tick_hud(delta)
		_refresh_hud()
		return
	if phase == Phase.SHOP or phase == Phase.RUN_COMPLETE or phase == Phase.BUSTED:
		hud.tick_hud(delta)
		_refresh_hud()
		return

	var playing := phase == Phase.PREP or phase == Phase.ALARM
	_update_crack(delta, playing)
	player.tick_move(delta, playing and not player.cracking)

	for guard in guards:
		guard.tick_patrol(delta)
	for camera in cameras:
		camera.tick_camera(delta)
	_tick_effects(delta)

	_update_detection(delta)
	_update_timers(delta)
	_try_van_escape()
	_check_countdown_bust()
	map.tick_lens(delta)
	hud.tick_hud(delta)
	_refresh_hud()


func start_new_run() -> void:
	run_state.start_new_run()
	van_shop.close_shop()
	_load_job(1, true, false)


func reset_heist() -> void:
	var wanted: String = str(Layouts.for_job(run_state.job_number)["id"])
	var rebuild: bool = map.layout_id() != wanted
	_load_job(run_state.job_number, rebuild, true)


func go_to_next_heist() -> void:
	if phase != Phase.SHOP:
		return
	if run_state.job_number >= HeistConfig.JOB_COUNT:
		return
	van_shop.close_shop()
	run_state.job_number += 1
	_load_job(run_state.job_number, true, false)


func open_shop() -> void:
	phase = Phase.SHOP
	escape_banner_left = 0.0
	van_shop.open_shop(run_state)
	_refresh_hud()


func set_paused(value: bool) -> void:
	paused = value
	pause_layer.set_paused_visible(paused)


func start_alarm() -> void:
	if alarm_started:
		return
	alarm_started = true
	phase = Phase.ALARM
	countdown = run_state.countdown_start()
	countdown_running = true
	countdown_pause_left = 0.0
	banner_left = HeistConfig.ALARM_BANNER_TIME
	player.detection = 0.0
	player.alarm_active = true
	map.set_lens_active(false)
	for guard in guards:
		guard.set_alarm_mode(true)
	for camera in cameras:
		camera.set_alarm_mode(true)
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
	last_take = player.bag_cash
	run_state.bank_escape(last_take)
	countdown_running = false
	map.set_lens_active(false)
	if run_state.job_number >= HeistConfig.JOB_COUNT:
		phase = Phase.RUN_COMPLETE
		hud.show_run_complete(run_state.banked_cash, run_state.upgrades_bought, run_state.owned_upgrade_names())
	else:
		phase = Phase.ESCAPED
		escape_banner_left = HeistConfig.ESCAPE_BANNER_TIME
		hud.show_escape_banner(last_take)
	return true


func force_bust() -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED or phase == Phase.SHOP or phase == Phase.RUN_COMPLETE:
		return
	phase = Phase.BUSTED
	countdown_running = false
	map.set_lens_active(false)
	var total: int = run_state.banked_cash + player.bag_cash
	run_state.total_haul = total
	hud.show_run_over(run_state.job_number, total, run_state.heists_cleared)


func use_smoke() -> bool:
	if paused:
		return false
	if phase != Phase.PREP and phase != Phase.ALARM:
		return false
	if not run_state.spend_smoke():
		return false
	var cloud := Node2D.new()
	cloud.set_script(load("res://scripts/smoke_cloud.gd"))
	effects_root.add_child(cloud)
	cloud.setup(player.global_position)
	smoke_clouds.append(cloud)
	_refresh_hud()
	return true


func use_emp() -> bool:
	if paused:
		return false
	if phase != Phase.PREP and phase != Phase.ALARM:
		return false
	if not run_state.spend_emp():
		return false
	emp_ring_left = HeistConfig.EMP_EXPAND_TIME
	emp_ring_radius = 0.0
	_disable_cameras_in_pulse()
	if alarm_started and countdown_running:
		countdown_pause_left = HeistConfig.EMP_COUNTDOWN_PAUSE
	_refresh_hud()
	return true


func is_countdown_visible() -> bool:
	return countdown_running and (phase == Phase.ALARM)


func is_countdown_paused() -> bool:
	return countdown_pause_left > 0.0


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
		Phase.SHOP:
			return "SHOP"
		Phase.RUN_COMPLETE:
			return "RUN_COMPLETE"
	return "UNKNOWN"


func job_hud_text() -> String:
	var job: Dictionary = HeistConfig.job_data(run_state.job_number)
	return "JOB %d/3 - %s" % [run_state.job_number, job["name"]]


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


func any_camera_sees_player() -> bool:
	for camera in cameras:
		if camera.can_see(player):
			return true
	return false


func _handle_restart() -> void:
	if phase == Phase.SHOP:
		return
	if phase == Phase.BUSTED or phase == Phase.RUN_COMPLETE:
		start_new_run()
		return
	if phase == Phase.PREP or phase == Phase.ALARM:
		reset_heist()


func _load_job(job_number: int, rebuild_actors: bool, restore_charges: bool) -> void:
	run_state.job_number = job_number
	if restore_charges:
		run_state.restore_job_charges()
	else:
		run_state.snapshot_job_charges()
	phase = Phase.PREP
	alarm_started = false
	countdown = 0.0
	countdown_running = false
	countdown_pause_left = 0.0
	banner_left = 0.0
	bag_full_left = 0.0
	grab_loot_left = 0.0
	escape_banner_left = 0.0
	emp_ring_left = 0.0
	set_paused(false)
	_clear_effects()
	current_layout = Layouts.for_job(job_number)
	map.load_layout(current_layout)
	if rebuild_actors or containers.is_empty():
		_rebuild_containers()
	else:
		_configure_containers()
	if rebuild_actors or guards.size() != int(HeistConfig.job_data(job_number)["guards"]):
		_rebuild_guards()
	else:
		_reset_guards()
	if rebuild_actors or cameras.size() != int(HeistConfig.job_data(job_number)["cameras"]):
		_rebuild_cameras()
	else:
		_reset_cameras()
	player.reset_player(current_layout["spawn"])
	player.apply_upgrades(run_state)
	_apply_lens()
	hud.show_message("")
	_refresh_hud()


func _rebuild_containers() -> void:
	for container in containers:
		container.queue_free()
	containers.clear()
	_configure_containers()


func _configure_containers() -> void:
	var job: Dictionary = HeistConfig.job_data(run_state.job_number)
	var payout: float = float(job["payout"])
	var hold_mult: float = run_state.hold_multiplier()
	if containers.is_empty():
		_add_container(LootContainer.Kind.MAIN_WIRED, current_layout["main_safe"], payout, hold_mult)
		_add_container(LootContainer.Kind.HIGH_TIER, current_layout["high_watch"], payout, hold_mult)
		_add_container(LootContainer.Kind.HIGH_TIER, current_layout["high_dust"], payout, hold_mult)
		_add_container(LootContainer.Kind.DECOY, current_layout["decoy_a"], payout, hold_mult)
		_add_container(LootContainer.Kind.DECOY, current_layout["decoy_b"], payout, hold_mult)
		_add_container(LootContainer.Kind.DRAWER, current_layout["drawer_a"], payout, hold_mult)
		_add_container(LootContainer.Kind.DRAWER, current_layout["drawer_b"], payout, hold_mult)
		_add_container(LootContainer.Kind.DRAWER, current_layout["drawer_c"], payout, hold_mult)
		return
	var positions: Array = [
		current_layout["main_safe"],
		current_layout["high_watch"],
		current_layout["high_dust"],
		current_layout["decoy_a"],
		current_layout["decoy_b"],
		current_layout["drawer_a"],
		current_layout["drawer_b"],
		current_layout["drawer_c"],
	]
	for i in containers.size():
		containers[i].setup(containers[i].kind, positions[i], payout, hold_mult)
		containers[i].reset_container()


func _reset_guards() -> void:
	var speed: float = float(HeistConfig.job_data(run_state.job_number)["patrol_speed"])
	var patrols: Array = current_layout["patrols"]
	for i in guards.size():
		guards[i].setup(patrols[i], current_layout["high_watch"], speed)
		guards[i].set_alarm_mode(false)
		guards[i].set_detection_tint(0.0)


func _reset_cameras() -> void:
	for camera in cameras:
		camera.reset_camera()


func _add_container(kind: int, pos: Vector2, payout: float, hold_mult: float) -> void:
	var container := Node2D.new()
	container.set_script(load("res://scripts/loot_container.gd"))
	containers_root.add_child(container)
	container.setup(kind, pos, payout, hold_mult)
	containers.append(container)


func _rebuild_guards() -> void:
	for guard in guards:
		guard.queue_free()
	guards.clear()
	var job: Dictionary = HeistConfig.job_data(run_state.job_number)
	var patrols: Array = current_layout["patrols"]
	var speed: float = float(job["patrol_speed"])
	for i in patrols.size():
		var guard := CharacterBody2D.new()
		guard.set_script(load("res://scripts/guard.gd"))
		guards_root.add_child(guard)
		guard.setup(patrols[i], current_layout["high_watch"], speed)
		guard.player_ref = player
		guards.append(guard)


func _rebuild_cameras() -> void:
	for camera in cameras:
		camera.queue_free()
	cameras.clear()
	for data in current_layout["cameras"]:
		var camera := Node2D.new()
		camera.set_script(load("res://scripts/security_camera.gd"))
		cameras_root.add_child(camera)
		camera.setup(data["pos"], data["dir"], data["watch"])
		cameras.append(camera)


func _apply_lens() -> void:
	var show_lens := phase == Phase.PREP and run_state.has_upgrade(HeistConfig.UPGRADE_BLUEPRINT_LENS)
	map.set_lens_active(show_lens)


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
	var camera_sees := any_camera_sees_player()
	var seen := any_guard_sees_player() or camera_sees
	player.update_detection(delta, seen)
	for guard in guards:
		guard.set_detection_tint(player.detection)
	for camera in cameras:
		camera.set_detecting(camera.can_see(player))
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
	if countdown_pause_left > 0.0:
		countdown_pause_left = maxf(0.0, countdown_pause_left - delta)
	elif countdown_running and phase == Phase.ALARM:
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


func _tick_effects(delta: float) -> void:
	var kept: Array = []
	for cloud in smoke_clouds:
		if cloud == null or not is_instance_valid(cloud):
			continue
		cloud.tick_cloud(delta)
		if is_instance_valid(cloud) and not cloud.is_queued_for_deletion():
			kept.append(cloud)
	smoke_clouds = kept
	if emp_ring_left > 0.0:
		emp_ring_left = maxf(0.0, emp_ring_left - delta)
		var t := 1.0 - (emp_ring_left / HeistConfig.EMP_EXPAND_TIME)
		emp_ring_radius = HeistConfig.EMP_RADIUS * t
		queue_redraw()
	elif emp_ring_radius > 0.0:
		emp_ring_radius = 0.0
		queue_redraw()


func _disable_cameras_in_pulse() -> void:
	for camera in cameras:
		var dist := player.global_position.distance_to(camera.global_position)
		if dist > HeistConfig.EMP_RADIUS:
			continue
		if not Vision.has_line_of_sight(player, camera.global_position):
			continue
		camera.disable_for(HeistConfig.EMP_DISABLE_TIME)


func _clear_effects() -> void:
	for cloud in smoke_clouds:
		if cloud != null and is_instance_valid(cloud):
			cloud.queue_free()
	smoke_clouds.clear()
	emp_ring_left = 0.0
	emp_ring_radius = 0.0


func _refresh_hud() -> void:
	hud.set_gadget_charges(run_state.smoke_charges, run_state.emp_charges)
	if phase == Phase.PREP or phase == Phase.ALARM:
		hud.set_job_text(job_hud_text())
	if phase == Phase.PREP:
		hud.show_prep(player.bag_label())
	elif phase == Phase.ALARM:
		hud.show_alarm(player.bag_label(), countdown, banner_left, is_countdown_paused())
	elif phase == Phase.ESCAPED:
		hud.show_escape_banner(last_take)
	elif phase == Phase.BUSTED:
		hud.show_run_over(run_state.job_number, run_state.total_haul, run_state.heists_cleared)
	elif phase == Phase.SHOP:
		hud.hide_shop_hud()
		van_shop.refresh()
	elif phase == Phase.RUN_COMPLETE:
		hud.show_run_complete(run_state.banked_cash, run_state.upgrades_bought, run_state.owned_upgrade_names())

	if bag_full_left > 0.0:
		hud.show_message("BAG FULL")
	elif grab_loot_left > 0.0:
		hud.show_message("GRAB SOME LOOT FIRST")
	elif phase == Phase.PREP or phase == Phase.ALARM:
		hud.show_message("")


func _on_shop_buy(index: int) -> void:
	van_shop.buy_offer(index)


func _on_shop_reroll() -> void:
	van_shop.reroll()


func _on_shop_buy_smoke() -> void:
	van_shop.buy_smoke()


func _on_shop_buy_emp() -> void:
	van_shop.buy_emp()


func _draw() -> void:
	if emp_ring_radius <= 0.0:
		return
	draw_arc(player.global_position, emp_ring_radius, 0.0, TAU, 48, Color(0.25, 0.65, 1.0, 0.9), 3.0)
