extends Node2D

## Owns heist phase, casing, mask-up, alarm, countdown, cracking, results, cameras, and gadgets.

enum Phase { CASING, MASKED_UP, ALARM, ESCAPED, BUSTED, SHOP, RUN_COMPLETE }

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

var phase: Phase = Phase.CASING
var alarm_started: bool = false
var countdown: float = 0.0
var countdown_running: bool = false
var countdown_pause_left: float = 0.0
var banner_left: float = 0.0
var bag_full_left: float = 0.0
var grab_loot_left: float = 0.0
var casing_prompt_left: float = 0.0
var casing_prompt_text: String = ""
var escape_banner_left: float = 0.0
var going_criminal_left: float = 0.0
var last_take: int = 0
var paused: bool = false
var containers: Array = []
var guards: Array = []
var guard_nav: GuardNav = null
var cameras: Array = []
var smoke_clouds: Array = []
var emp_ring_left: float = 0.0
var emp_ring_radius: float = 0.0
var current_layout: Dictionary = {}
var boot_ok: bool = false
var mask_hold: float = 0.0
var clue_seen: Dictionary = {}
var toast_queue: Array = []
var toast_left: float = 0.0
var cash_pops: Array = []
var fx_overlay: Node2D
var fog: CanvasLayer
var scouted: Dictionary = {}
var memory_layer: Node2D
var wall_layer: Node2D
var props_root: Node2D
var prop_fog: CanvasLayer
var shortcuts_root: Node2D
var drops_root: Node2D
var shortcuts: Array = []
var dropped_items: Array = []
var cameras_disabled: bool = false
var vent_cooldown_left: float = 0.0
var last_greed_bonus: int = 0
var shortcut_hold_target: Node2D = null
var floor_number: int = 1
var floor_states: Array = []
var stairs_root: Node2D
var stair_nodes: Array = []
var stair_fade: ColorRect
var stair_fade_layer: CanvasLayer
var stair_phase: String = ""
var stair_fade_left: float = 0.0
var stair_pending: Dictionary = {}
var stair_cooldown_left: float = 0.0
var arrival_grace_left: float = 0.0
var floor_banner_left: float = 0.0
var vault_code: String = ""
var vault_clues: Array = []
var vault_opened: bool = false
var vault_looted: bool = false
var code_found: bool = false
var clue_intro_shown: bool = false
var grand_vault: Node2D
var clue_nodes: Array = []
var keypad: CanvasLayer
var keypad_open: bool = false
var dialogue: CanvasLayer
var audio: Node
var last_countdown_second: int = -1
var last_detection: float = 0.0
var was_trespassing: bool = false
var trespass_cooldown: float = 0.0
var camera_servo_cooldown: float = 0.0
var hover_cooldown: float = 0.0
var detection_rose: bool = false
var story_save: RefCounted
var cutscene: CanvasLayer
var script_run: bool = false
var cutscene_writes_save: bool = false
var hub: CanvasLayer
var drive_layer: CanvasLayer
var drive_canvas: Control
var result_wait: float = 0.0
var held_at_result: Dictionary = {}
var drive_active: bool = false
var drive_time: float = 0.0
var drive_delay: float = 0.2
var drive_van_x: float = 640.0
var drive_fade: float = 0.0
var drive_sound_played: bool = false
var hub_from_result: bool = false
var drive_lights: Texture2D
var vault_banner_left: float = 0.0
var vault_ping_left: float = 0.0
var vault_wrong_left: float = 0.0


func _ready() -> void:
	van_shop.buy_pressed.connect(_on_shop_buy)
	van_shop.reroll_pressed.connect(_on_shop_reroll)
	van_shop.next_heist_pressed.connect(go_to_next_heist)
	van_shop.buy_smoke_pressed.connect(_on_shop_buy_smoke)
	van_shop.buy_emp_pressed.connect(_on_shop_buy_emp)
	hud.play_again_button.pressed.connect(_on_play_again)
	_connect_shop_audio()
	fx_overlay = Node2D.new()
	fx_overlay.name = "FxOverlay"
	fx_overlay.z_index = 40
	fx_overlay.z_as_relative = false
	add_child(fx_overlay)
	fx_overlay.draw.connect(_draw_fx)
	fog = CanvasLayer.new()
	fog.set_script(load("res://scripts/fog_of_war.gd"))
	fog.name = "Fog"
	add_child(fog)
	memory_layer = Node2D.new()
	memory_layer.name = "ScoutMemory"
	memory_layer.z_index = 35
	memory_layer.z_as_relative = false
	add_child(memory_layer)
	memory_layer.draw.connect(_draw_memory)
	player.z_index = 50
	player.z_as_relative = false
	map.z_index = 0
	containers_root.z_index = 1
	van.z_index = 1
	wall_layer = Node2D.new()
	wall_layer.name = "WallLayer"
	wall_layer.set_script(load("res://scripts/wall_layer.gd"))
	wall_layer.z_index = 3
	wall_layer.map = map
	add_child(wall_layer)
	props_root = Node2D.new()
	props_root.name = "Props"
	props_root.set_script(load("res://scripts/prop_layer.gd"))
	props_root.z_index = 1
	add_child(props_root)
	move_child(props_root, containers_root.get_index())
	prop_fog = CanvasLayer.new()
	prop_fog.name = "PropFog"
	prop_fog.set_script(load("res://scripts/prop_fog_layer.gd"))
	add_child(prop_fog)
	effects_root.z_index = 4
	cameras_root.z_index = 5
	guards_root.z_index = 6
	shortcuts_root = Node2D.new()
	shortcuts_root.name = "Shortcuts"
	shortcuts_root.z_index = 2
	add_child(shortcuts_root)
	stairs_root = Node2D.new()
	stairs_root.name = "Stairs"
	stairs_root.z_index = 2
	add_child(stairs_root)
	stair_fade_layer = CanvasLayer.new()
	stair_fade_layer.layer = 8
	add_child(stair_fade_layer)
	stair_fade = ColorRect.new()
	stair_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	stair_fade.color = Color(0.02, 0.03, 0.06, 0.0)
	stair_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stair_fade_layer.add_child(stair_fade)
	keypad = CanvasLayer.new()
	keypad.set_script(load("res://scripts/vault_keypad.gd"))
	keypad.name = "VaultKeypad"
	add_child(keypad)
	keypad.digit_pressed.connect(_on_keypad_digit)
	keypad.clear_pressed.connect(_on_keypad_clear)
	keypad.enter_pressed.connect(_on_keypad_enter)
	keypad.close_pressed.connect(_on_keypad_close_pressed)
	dialogue = CanvasLayer.new()
	dialogue.set_script(load("res://scripts/dialogue_box.gd"))
	dialogue.name = "DialogueBox"
	add_child(dialogue)
	cutscene = CanvasLayer.new()
	cutscene.set_script(load("res://scripts/comic_cutscene.gd"))
	cutscene.name = "ComicCutscene"
	add_child(cutscene)
	cutscene.cutscene_finished.connect(_on_cutscene_finished)
	hub = CanvasLayer.new()
	hub.set_script(load("res://scripts/city_hub.gd"))
	hub.name = "CityHub"
	add_child(hub)
	hub.jobs_chosen.connect(_on_hub_jobs)
	hub.closed_debug.connect(_on_hub_debug_closed)
	drive_layer = CanvasLayer.new()
	drive_layer.layer = 16
	drive_layer.visible = false
	add_child(drive_layer)
	drive_canvas = Control.new()
	drive_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	drive_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drive_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	drive_layer.add_child(drive_canvas)
	drive_canvas.draw.connect(_draw_drive_off)
	if ResourceLoader.exists("res://assets/sprites/hub/van_headlights.png"):
		drive_lights = load("res://assets/sprites/hub/van_headlights.png")
	story_save = load("res://scripts/story_save.gd").new()
	script_run = OS.get_cmdline_args().has("--script")
	if not script_run:
		story_save.load_save()
	audio = Node.new()
	audio.name = "AudioManager"
	audio.set_script(load("res://scripts/audio_manager.gd"))
	add_child(audio)
	player.footstep.connect(_on_player_footstep)
	drops_root = Node2D.new()
	drops_root.name = "DroppedLoot"
	drops_root.z_index = 2
	add_child(drops_root)
	start_new_run()
	boot_ok = true
	_maybe_play_intro()


func _input(event: InputEvent) -> void:
	if hub != null and hub.is_open():
		if event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
			return
		if hub.handle_input(event):
			get_viewport().set_input_as_handled()
		return
	if drive_active:
		if _fresh_continue(event):
			_finish_drive_off()
		get_viewport().set_input_as_handled()
		return
	if _result_waiting() and _fresh_continue(event) and result_wait >= 0.75:
		start_drive_off()
		get_viewport().set_input_as_handled()
		return
	if cutscene != null and cutscene.is_playing():
		if cutscene.handle_input(event):
			get_viewport().set_input_as_handled()
		return
	if dialogue != null and dialogue.is_dialogue_open():
		if dialogue.handle_input(event):
			get_viewport().set_input_as_handled()
		return
	if keypad_open and event is InputEventKey:
		if _handle_keypad_input(event):
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if hub != null and hub.is_open():
		get_viewport().set_input_as_handled()
		return
	if drive_active or _result_waiting():
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F6 and OS.is_debug_build():
		if (cutscene == null or not cutscene.is_playing()) and (dialogue == null or not dialogue.is_dialogue_open()):
			open_hub(true)
		get_viewport().set_input_as_handled()
		return
	if cutscene != null and cutscene.is_playing():
		get_viewport().set_input_as_handled()
		return
	if dialogue != null and dialogue.is_dialogue_open():
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F7 and OS.is_debug_build():
		if dialogue == null or not dialogue.is_dialogue_open():
			play_intro(false)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8 and OS.is_debug_build():
		start_conversation("preview")
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9 and OS.is_debug_build():
		map.set_code_hatch_preview(not map.code_hatch_preview)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("restart"):
		_handle_restart()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		if _job_active():
			var pausing := not paused
			set_paused(pausing)
			if audio:
				audio.play_unpaused("pause_open" if pausing else "pause_close")
			if paused:
				mask_hold = 0.0
				player.mask_progress = 0.0
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("smoke"):
		use_smoke()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("emp"):
		use_emp()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("drop_greed"):
		drop_greed()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if cutscene != null and cutscene.is_playing():
		cutscene.tick(delta)
	if hub != null and hub.is_open():
		hub.tick(delta)
	if drive_active:
		_tick_drive_off(delta)
	elif _result_waiting():
		result_wait += delta


func _physics_process(delta: float) -> void:
	if paused:
		return
	if cutscene != null and cutscene.is_playing():
		return
	if hub != null and hub.is_open():
		return
	if drive_active:
		return
	if dialogue != null and dialogue.is_dialogue_open():
		_tick_audio(delta)
		return
	simulate(delta)


func _result_waiting() -> bool:
	return not script_run and not drive_active and (hub == null or not hub.is_open()) and (phase == Phase.BUSTED or phase == Phase.RUN_COMPLETE)


func _arm_result_continue() -> void:
	if script_run:
		return
	result_wait = 0.0
	held_at_result.clear()
	for key in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_R, KEY_W, KEY_A, KEY_S, KEY_D]:
		if Input.is_key_pressed(key):
			held_at_result[key] = true
	_apply_continue_hint()


func _apply_continue_hint() -> void:
	if script_run or hud == null:
		return
	var hint := "Press any key to continue"
	hud.result_label.text = hud.result_label.text.replace("Press R or click PLAY AGAIN to start a new run", hint).replace("Press R to start a new run", hint)


func _fresh_continue(event: InputEvent) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		if held_at_result.has(event.keycode) and Input.is_key_pressed(event.keycode):
			return false
		held_at_result.erase(event.keycode)
		return true
	return false


func start_drive_off() -> void:
	if drive_active:
		return
	drive_active = true
	drive_time = 0.0
	drive_delay = 0.5 if phase == Phase.BUSTED else 0.2
	drive_van_x = HeistConfig.VAN_CENTER.x
	drive_fade = 0.0
	drive_sound_played = false
	hud.result_label.text = ""
	hud.play_again_button.visible = false
	hud.overlay.color = Color(0, 0, 0, 0)
	if floor_number != 1:
		show_floor_now(1)
	player.visible = false
	van.visible = false
	drive_layer.visible = true
	drive_canvas.queue_redraw()


func _tick_drive_off(delta: float) -> void:
	drive_time += delta
	if drive_time >= drive_delay:
		if not drive_sound_played:
			_play("van_escape")
			drive_sound_played = true
		var move_t := drive_time - drive_delay
		drive_van_x = HeistConfig.VAN_CENTER.x + move_t * move_t * 420.0
	if drive_time >= 1.5:
		drive_fade = clampf((drive_time - 1.5) / 0.3, 0.0, 1.0)
	drive_canvas.queue_redraw()
	if drive_time >= 1.8:
		_finish_drive_off()


func _finish_drive_off() -> void:
	drive_active = false
	drive_layer.visible = false
	open_hub(false)


func open_hub(debug: bool) -> void:
	hub_from_result = not debug
	var cash := 0
	if story_save != null and story_save.data.has("offshore_cash"):
		cash = int(story_save.data["offshore_cash"])
	if hud:
		hud.visible = false
	hub.open_hub(cash, debug)


func _on_hub_jobs() -> void:
	if hud:
		hud.visible = true
	player.visible = true
	van.visible = true
	start_new_run()


func _on_hub_debug_closed() -> void:
	if hud:
		hud.visible = true


func _draw_drive_off() -> void:
	var van_tex: Texture2D = ArtPack.GETAWAY_VAN
	var center := Vector2(drive_van_x, HeistConfig.VAN_CENTER.y)
	if van_tex != null:
		drive_canvas.draw_texture_rect(van_tex, Rect2(center - Vector2(80, 48), Vector2(160, 96)), false)
	if drive_lights != null:
		var lights: Texture2D = drive_lights
		drive_canvas.draw_set_transform(center + Vector2(80, 0), 0.0, Vector2(-1, 1))
		drive_canvas.draw_texture_rect(lights, Rect2(Vector2(-24, -16), Vector2(48, 32)), false, Color(1, 1, 1, 0.7))
		drive_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if drive_fade > 0.0:
		drive_canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, drive_fade))


func is_cutscene_playing() -> bool:
	return cutscene != null and cutscene.is_playing()


func play_intro(write_save: bool) -> void:
	if cutscene == null:
		return
	cutscene_writes_save = write_save
	if hud:
		hud.set_controls_visible(false)
	cutscene.start_cutscene(CutsceneData.INTRO)


func _maybe_play_intro() -> void:
	if script_run:
		return
	if story_save != null and not story_save.intro_seen():
		play_intro(true)


func _on_cutscene_finished(_cutscene_id: String, _skipped: bool) -> void:
	if cutscene_writes_save and story_save != null:
		story_save.mark_intro_seen()
	cutscene_writes_save = false
	if hud:
		hud.set_controls_visible(true)


func start_conversation(id: String) -> bool:
	if dialogue == null:
		return false
	return dialogue.start_conversation(id)


func is_dialogue_open() -> bool:
	return dialogue != null and dialogue.is_dialogue_open()


func simulate(delta: float) -> void:
	_tick_audio(delta)
	if cutscene != null and cutscene.is_playing():
		return
	if dialogue != null and dialogue.is_dialogue_open():
		return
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

	var playing := _job_active()
	_tick_stairs(delta)
	if stair_phase != "":
		playing = false
	if keypad_open:
		playing = false
		keypad.tick_keypad(delta)
		if vault_wrong_left > 0.0:
			vault_wrong_left = maxf(0.0, vault_wrong_left - delta)
			if vault_wrong_left <= 0.0:
				keypad.clear_entry()
	_update_mask(delta)
	_update_interact(delta, playing)
	player.tick_move(delta, playing and not player.cracking and shortcut_hold_target == null)
	player.tick_flash(delta)

	for guard in guards:
		guard.tick_patrol(delta)
	_tick_cameras(delta)
	_tick_effects(delta)
	_tick_vault_fx(delta)
	_tick_cash_pops(delta)
	_tick_toasts(delta)
	_tick_drops(delta)
	if vent_cooldown_left > 0.0:
		vent_cooldown_left = maxf(0.0, vent_cooldown_left - delta)

	_update_calm_cones()
	_update_fog()
	_update_detection(delta)
	_update_timers(delta)
	_tick_polish_audio(delta)
	_sync_crack_loop()
	_try_casing_prompts()
	_check_clues()
	_check_countdown_bust()
	map.tick_lens(delta)
	hud.tick_hud(delta)
	_refresh_hud()


func start_new_run() -> void:
	run_state.start_new_run()
	van_shop.close_shop()
	if player:
		player.visible = true
	if van:
		van.visible = true
	_load_job(1, true, false)


func start_job_with_seed(seed: int) -> void:
	run_state.job_seed_override = seed
	_load_job(run_state.job_number, true, true)


func reset_heist() -> void:
	var wanted: String = str(Layouts.for_job(run_state.job_number)["id"])
	var rebuild: bool = map.layout_id() != wanted
	_load_job(run_state.job_number, rebuild, true)


func go_to_next_heist() -> void:
	if phase != Phase.SHOP:
		return
	_play("ui_click", -6.0)
	if run_state.job_number >= HeistConfig.JOB_COUNT:
		return
	van_shop.close_shop()
	run_state.job_number += 1
	_load_job(run_state.job_number, true, false)
	_play("shop_next_heist")


func open_shop() -> void:
	phase = Phase.SHOP
	escape_banner_left = 0.0
	van_shop.open_shop(run_state)
	_refresh_hud()


func set_paused(value: bool) -> void:
	var changed := paused != value
	paused = value
	if changed and audio:
		audio.set_audio_paused(paused)
	pause_layer.set_paused_visible(paused)
	if paused:
		mask_hold = 0.0
		player.mask_progress = 0.0
		if audio:
			audio.stop_charge()
			audio.stop_shortcut_loop()
		hud.set_controls_visible(false)


func mask_up() -> void:
	if phase != Phase.CASING:
		return
	phase = Phase.MASKED_UP
	player.set_masked(true)
	going_criminal_left = HeistConfig.GO_CRIMINAL_BANNER_TIME
	mask_hold = 0.0
	_apply_lens()
	if audio:
		audio.stop_charge()
	_play("go_criminal")
	if any_guard_sees_player() or any_camera_sees_player():
		_play("spotted_alarm")
		start_alarm()
	_refresh_hud()


func start_alarm() -> void:
	if alarm_started:
		return
	_play("alarm_start")
	if audio:
		audio.start_siren()
	if phase == Phase.CASING:
		player.set_masked(true)
	alarm_started = true
	phase = Phase.ALARM
	countdown = run_state.countdown_start()
	countdown_running = true
	countdown_pause_left = 0.0
	banner_left = HeistConfig.ALARM_BANNER_TIME
	player.detection = 0.0
	player.drain_hold = HeistConfig.DETECT_DRAIN_DELAY
	detection_rose = false
	for guard in guards:
		guard.clear_suspicion()
	if audio:
		audio.stop_detect_loop()
	player.alarm_active = true
	map.set_lens_active(false)
	for guard in guards:
		guard.set_alarm_mode(true)
		guard.set_calm_cone(false)
	for camera in cameras:
		camera.set_alarm_mode(true)
		camera.set_calm_cone(false)
	_refresh_hud()


func finish_container(container: Node2D) -> void:
	if container == null or container.opened:
		return
	if not _heist_live():
		return
	var item := _item_from_container(container)
	if player.has_room_for(container.slot_cost):
		player.add_loot(container.cash_value, container.slot_cost)
	elif not player.is_overloaded():
		player.take_greed_carry(item)
		_queue_toast(HeistConfig.TOAST_OVERLOADED, HeistConfig.OVERLOAD_TOAST_TIME)
	else:
		bag_full_left = HeistConfig.BAG_FULL_TIME
		container.crack_progress = 0.0
		player.cracking = false
		player.crack_target = null
		_play("bag_full")
		return
	var became_overloaded: bool = player.is_overloaded()
	container.opened = true
	container.crack_progress = 0.0
	container.queue_redraw()
	player.cracking = false
	player.crack_target = null
	if audio:
		audio.stop_crack()
	if container.kind == LootContainer.Kind.DRAWER:
		_play("drawer_open")
	elif container.wired:
		_play("main_safe_open")
	else:
		_play("safe_open")
	_play("loot_cash", -4.0)
	if became_overloaded:
		_play("greed_overload", -3.0)
	_spawn_cash_pop(container.global_position, container.cash_value)
	if container.wired:
		start_alarm()


func try_escape() -> bool:
	if not _heist_live():
		return false
	if not van.player_inside(player):
		return false
	if player.bag_cash < 1:
		grab_loot_left = 1.0
		hud.show_message("GRAB SOME LOOT FIRST")
		_play("denied")
		return false
	last_greed_bonus = 0
	if player.is_overloaded():
		last_greed_bonus = HeistConfig.greed_bonus(int(player.overloaded_item["cash"]))
	last_take = player.bag_cash + last_greed_bonus
	run_state.bank_escape(last_take)
	_stop_job_audio()
	_play("van_escape")
	countdown_running = false
	map.set_lens_active(false)
	if run_state.job_number >= HeistConfig.JOB_COUNT:
		phase = Phase.RUN_COMPLETE
		hud.show_run_complete(run_state.banked_cash, run_state.upgrades_bought, run_state.owned_upgrade_names())
		_arm_result_continue()
	else:
		phase = Phase.ESCAPED
		escape_banner_left = HeistConfig.ESCAPE_BANNER_TIME
		hud.show_escape_banner(last_take, last_greed_bonus)
	return true


func force_bust() -> void:
	if phase == Phase.ESCAPED or phase == Phase.BUSTED or phase == Phase.SHOP or phase == Phase.RUN_COMPLETE:
		return
	close_keypad()
	phase = Phase.BUSTED
	_stop_job_audio()
	countdown_running = false
	map.set_lens_active(false)
	var total: int = run_state.banked_cash + player.bag_cash
	run_state.total_haul = total
	hud.show_run_over(run_state.job_number, total, run_state.heists_cleared)
	_arm_result_continue()


func use_smoke() -> bool:
	if paused:
		return false
	if not _heist_live():
		return false
	if not run_state.spend_smoke():
		_play("gadget_empty")
		return false
	var cloud := Node2D.new()
	cloud.set_script(load("res://scripts/smoke_cloud.gd"))
	effects_root.add_child(cloud)
	cloud.setup(player.global_position)
	smoke_clouds.append(cloud)
	_play("smoke_throw")
	_refresh_hud()
	return true


func use_emp() -> bool:
	if paused:
		return false
	if not _heist_live():
		return false
	if not run_state.spend_emp():
		_play("gadget_empty")
		return false
	emp_ring_left = HeistConfig.EMP_EXPAND_TIME
	emp_ring_radius = 0.0
	var disabled_camera := _disable_cameras_in_pulse()
	_play("emp_pulse")
	if disabled_camera:
		_play("camera_disabled")
	if alarm_started and countdown_running:
		countdown_pause_left = HeistConfig.EMP_COUNTDOWN_PAUSE
		_play("countdown_paused")
	_refresh_hud()
	return true


func is_countdown_visible() -> bool:
	return countdown_running and (phase == Phase.ALARM)


func is_countdown_paused() -> bool:
	return countdown_pause_left > 0.0


func is_detection_allowed() -> bool:
	if arrival_grace_left > 0.0:
		return false
	if phase == Phase.CASING:
		return map.is_restricted(player.global_position)
	return phase == Phase.MASKED_UP or phase == Phase.ALARM


func is_trespassing() -> bool:
	return phase == Phase.CASING and map.is_restricted(player.global_position)


func get_phase_name() -> String:
	match phase:
		Phase.CASING:
			return "CASING"
		Phase.MASKED_UP:
			return "MASKED_UP"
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


func phase_banner_text() -> String:
	return hud.phase_banner.text


func job_hud_text() -> String:
	var job: Dictionary = HeistConfig.job_data(run_state.job_number)
	return "%s - FLOOR %d/3" % [job["name"], floor_number]


func building_guard_count() -> int:
	var total := 0
	for floor_n in range(1, HeistConfig.FLOOR_COUNT + 1):
		total += int(HeistConfig.FLOOR_GUARDS[run_state.job_number][floor_n - 1])
	return total


func building_camera_count() -> int:
	var total := 0
	for floor_n in range(1, HeistConfig.FLOOR_COUNT + 1):
		total += int(HeistConfig.FLOOR_CAMERAS[run_state.job_number][floor_n - 1])
	return total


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


func floating_prompt_text() -> String:
	return hud.world_prompt.text if hud.world_prompt.visible else ""


func current_toast_text() -> String:
	return hud.toast_label.text


func _job_active() -> bool:
	return phase == Phase.CASING or phase == Phase.MASKED_UP or phase == Phase.ALARM


func _heist_live() -> bool:
	return phase == Phase.MASKED_UP or phase == Phase.ALARM


func _handle_restart() -> void:
	if phase == Phase.SHOP:
		return
	if phase == Phase.BUSTED or phase == Phase.RUN_COMPLETE:
		if not script_run:
			start_drive_off()
			return
		start_new_run()
		_play("restart")
		return
	if _job_active():
		reset_heist()
		_play("restart")


func _load_job(job_number: int, rebuild_actors: bool, restore_charges: bool) -> void:
	run_state.job_number = job_number
	if restore_charges:
		run_state.restore_job_charges()
	else:
		run_state.snapshot_job_charges()
	phase = Phase.CASING
	alarm_started = false
	countdown = 0.0
	countdown_running = false
	countdown_pause_left = 0.0
	banner_left = 0.0
	bag_full_left = 0.0
	grab_loot_left = 0.0
	casing_prompt_left = 0.0
	escape_banner_left = 0.0
	going_criminal_left = 0.0
	emp_ring_left = 0.0
	mask_hold = 0.0
	clue_seen.clear()
	toast_queue.clear()
	toast_left = 0.0
	cash_pops.clear()
	cameras_disabled = false
	vent_cooldown_left = 0.0
	last_greed_bonus = 0
	shortcut_hold_target = null
	set_paused(false)
	_clear_effects()
	_clear_drops()
	floor_number = 1
	stair_phase = ""
	stair_fade_left = 0.0
	stair_cooldown_left = 0.0
	arrival_grace_left = 0.0
	floor_banner_left = 0.0
	vault_banner_left = 0.0
	vault_ping_left = 0.0
	close_keypad()
	if stair_fade:
		stair_fade.color.a = 0.0
	_build_vault_state(job_number)
	_build_floor_states(job_number)
	_show_floor(1, false)
	player.reset_player(current_layout["spawn"])
	player.apply_upgrades(run_state)
	_apply_lens()
	hud.show_message("")
	hud.set_toast("")
	_refresh_hud()
	player.reset_footsteps()
	last_countdown_second = -1
	last_detection = 0.0
	if audio:
		audio.stop_all()
		audio.start_ambience(_ambience_for_job(job_number))
	was_trespassing = false
	trespass_cooldown = 0.0
	camera_servo_cooldown = 0.0
	detection_rose = false


func _rebuild_containers() -> void:
	for container in containers:
		container.queue_free()
	containers.clear()
	_configure_containers()


func _configure_containers() -> void:
	var job: Dictionary = HeistConfig.job_data(run_state.job_number)
	var payout: float = float(job["payout"]) * HeistConfig.floor_loot_mult(floor_number)
	var hold_mult: float = run_state.hold_multiplier()
	var specs: Array = _active_container_specs()
	if containers.size() != specs.size():
		for container in containers:
			container.queue_free()
		containers.clear()
	if containers.is_empty():
		for spec in specs:
			_add_container(int(spec["kind"]), spec["pos"], payout, hold_mult)
		return
	for i in containers.size():
		containers[i].setup(int(specs[i]["kind"]), specs[i]["pos"], payout, hold_mult)
		containers[i].reset_container()


func _containers_match_floor() -> bool:
	var specs: Array = _active_container_specs()
	if containers.size() != specs.size():
		return false
	for i in containers.size():
		if containers[i].kind != int(specs[i]["kind"]):
			return false
		if containers[i].global_position.distance_to(specs[i]["pos"]) > 0.5:
			return false
	return true


func _active_container_specs() -> Array:
	var specs: Array = [
		{"kind": LootContainer.Kind.MAIN_WIRED, "pos": current_layout["main_safe"]},
		{"kind": LootContainer.Kind.HIGH_TIER, "pos": current_layout["high_watch"]},
		{"kind": LootContainer.Kind.HIGH_TIER, "pos": current_layout["high_dust"]},
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = run_state.floor_seed(run_state.job_number, floor_number) + 7919
	var decoys: Array = [current_layout["decoy_a"], current_layout["decoy_b"]]
	var drawers: Array = [current_layout["drawer_a"], current_layout["drawer_b"], current_layout["drawer_c"]]
	if floor_number <= 1:
		specs.append({"kind": LootContainer.Kind.DECOY, "pos": decoys[rng.randi_range(0, 1)]})
		specs.append({"kind": LootContainer.Kind.DRAWER, "pos": drawers[rng.randi_range(0, 2)]})
	elif floor_number == 2:
		specs.append({"kind": LootContainer.Kind.DECOY, "pos": decoys[0]})
		specs.append({"kind": LootContainer.Kind.DECOY, "pos": decoys[1]})
		var skip := rng.randi_range(0, 2)
		for i in drawers.size():
			if i != skip:
				specs.append({"kind": LootContainer.Kind.DRAWER, "pos": drawers[i]})
	else:
		specs.append({"kind": LootContainer.Kind.DECOY, "pos": decoys[0]})
		specs.append({"kind": LootContainer.Kind.DECOY, "pos": decoys[1]})
		for drawer_pos in drawers:
			specs.append({"kind": LootContainer.Kind.DRAWER, "pos": drawer_pos})
		specs.append({"kind": LootContainer.Kind.DRAWER, "pos": Vector2(170.0, 520.0)})
		specs.append({"kind": LootContainer.Kind.DRAWER, "pos": Vector2(1130.0, 140.0)})
	return specs


func _reset_guards() -> void:
	var speed: float = float(HeistConfig.job_data(run_state.job_number)["patrol_speed"])
	var patrols: Array = current_layout["patrols"]
	for i in guards.size():
		guards[i].setup(patrols[i], current_layout["high_watch"], speed)
		guards[i].set_nav(guard_nav)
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
		guard.set_nav(guard_nav)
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
	var quiet := phase == Phase.CASING or phase == Phase.MASKED_UP
	var show_lens := quiet and run_state.has_upgrade(HeistConfig.UPGRADE_BLUEPRINT_LENS)
	map.set_lens_active(show_lens)


func _update_mask(delta: float) -> void:
	if phase != Phase.CASING:
		mask_hold = 0.0
		player.mask_progress = 0.0
		return
	if Input.is_action_pressed("mask_up"):
		if mask_hold <= 0.0 and audio:
			audio.start_charge()
		mask_hold += delta
		player.mask_progress = mask_hold
		player.queue_redraw()
		if mask_hold >= HeistConfig.MASK_HOLD_TIME:
			mask_up()
	else:
		if audio:
			audio.stop_charge()
		mask_hold = 0.0
		player.mask_progress = 0.0
		player.queue_redraw()


func _update_interact(delta: float, playing: bool) -> void:
	if not playing:
		_cancel_holds()
		return
	if phase == Phase.CASING:
		_cancel_holds()
	if Input.is_action_just_pressed("interact"):
		var drop_near := _heist_live() and _nearest_drop() != null
		if not drop_near and (_try_use_stairs() or _try_read_clue()):
			return
	if not _heist_live():
		_cancel_holds()
		return
	if floor_number == 1 and van.player_inside(player):
		_cancel_holds()
		if Input.is_action_just_pressed("interact"):
			try_escape()
		return
	var drop := _nearest_drop()
	if drop != null:
		_cancel_holds()
		if Input.is_action_just_pressed("interact"):
			try_pickup(drop)
		return
	var shortcut := _nearest_shortcut()
	if shortcut != null:
		_update_shortcut_hold(delta, shortcut)
		return
	var crack_target := _nearest_closed_container()
	if crack_target != null:
		_update_crack(delta, true)
		return
	_cancel_holds()
	if Input.is_action_just_pressed("interact"):
		if _near_vault():
			_try_open_keypad()
		elif not _try_use_stairs():
			_try_read_clue()


func _update_crack(delta: float, playing: bool) -> void:
	if not playing:
		player.cracking = false
		player.crack_target = null
		return

	var target := _nearest_closed_container()
	var holding := Input.is_action_pressed("interact")
	if target != null and not player.has_room_for(target.slot_cost) and player.is_overloaded():
		holding = false
		if Input.is_action_just_pressed("interact"):
			_play("bag_full")
	if target == null or not holding:
		if player.crack_target != null:
			if not Input.is_action_pressed("interact") and player.crack_target.crack_progress > 0.0 and not player.crack_target.opened:
				_play("crack_cancel")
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


func _cancel_holds() -> void:
	if player.crack_target != null:
		player.crack_target.crack_progress = 0.0
		player.crack_target.queue_redraw()
	player.cracking = false
	player.crack_target = null
	if shortcut_hold_target != null:
		shortcut_hold_target.progress = 0.0
		shortcut_hold_target.queue_redraw()
	shortcut_hold_target = null
	if audio:
		audio.stop_shortcut_loop()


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


func _update_calm_cones() -> void:
	var calm: bool = phase == Phase.CASING and not map.is_restricted(player.global_position)
	for guard in guards:
		guard.set_calm_cone(calm)
	for camera in cameras:
		camera.set_calm_cone(calm)


func _update_detection(delta: float) -> void:
	if not _job_active():
		return
	var seen := false
	if is_detection_allowed():
		seen = any_guard_sees_player() or any_camera_sees_player()
	var detection_before: float = player.detection
	player.update_detection(delta, seen)
	if detection_before <= 0.0 and player.detection > 0.0:
		_play("detect_start")
		detection_rose = true
	if audio:
		if seen and player.detection < 1.0 and not alarm_started:
			audio.start_detect_loop()
		else:
			audio.stop_detect_loop()
	if detection_rose and detection_before > 0.0 and player.detection <= 0.0 and not seen and not alarm_started:
		_play("detect_lost")
		detection_rose = false
	last_detection = player.detection
	for guard in guards:
		guard.set_detection_tint(player.detection)
	for camera in cameras:
		camera.set_detecting(is_detection_allowed() and camera.can_see(player))
	if player.detection >= 1.0:
		if phase == Phase.CASING or phase == Phase.MASKED_UP:
			_play("spotted_alarm")
			start_alarm()
		elif phase == Phase.ALARM:
			_play("caught")
			force_bust()
	_update_guard_suspicion(delta)


func _update_timers(delta: float) -> void:
	if banner_left > 0.0:
		banner_left = maxf(0.0, banner_left - delta)
	if stair_cooldown_left > 0.0:
		stair_cooldown_left = maxf(0.0, stair_cooldown_left - delta)
	if arrival_grace_left > 0.0:
		arrival_grace_left = maxf(0.0, arrival_grace_left - delta)
	if floor_banner_left > 0.0:
		floor_banner_left = maxf(0.0, floor_banner_left - delta)
	if bag_full_left > 0.0:
		bag_full_left = maxf(0.0, bag_full_left - delta)
	if grab_loot_left > 0.0:
		grab_loot_left = maxf(0.0, grab_loot_left - delta)
	if casing_prompt_left > 0.0:
		casing_prompt_left = maxf(0.0, casing_prompt_left - delta)
	if going_criminal_left > 0.0:
		going_criminal_left = maxf(0.0, going_criminal_left - delta)
	if countdown_pause_left > 0.0:
		countdown_pause_left = maxf(0.0, countdown_pause_left - delta)
		if countdown_pause_left <= 0.0 and phase == Phase.ALARM and countdown_running:
			_play("countdown_resume")
	elif countdown_running and phase == Phase.ALARM:
		countdown = maxf(0.0, countdown - delta)
		_tick_countdown_audio()


func _try_casing_prompts() -> void:
	if phase != Phase.CASING:
		return
	if not Input.is_action_just_pressed("interact"):
		return
	if van.player_inside(player):
		casing_prompt_text = "GO CRIMINAL FIRST"
		casing_prompt_left = HeistConfig.CASING_PROMPT_TIME
		_play("denied")
		return
	if _near_vault():
		_play("denied")
	if _nearest_shortcut() != null or _nearest_closed_container() != null:
		casing_prompt_text = "HOLD SPACE TO GO CRIMINAL FIRST"
		casing_prompt_left = HeistConfig.CASING_PROMPT_TIME
		_play("denied")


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
	_play("time_up")
	force_bust()


func _check_clues() -> void:
	if phase != Phase.CASING and phase != Phase.MASKED_UP:
		return
	if _near_cable() and _cable_in_sight():
		_queue_clue("cable", _cable_toast())
	_check_shortcut_toast()
	if player.global_position.distance_to(current_layout["gold_dust"]) <= HeistConfig.CLUE_DUST_RANGE and is_in_player_sight(current_layout["gold_dust"]):
		_queue_clue("dust", "CLUE: Gold dust & drag marks - high-value safe!")
	_check_watch_clue()
	_check_camera_clue()


func _near_cable() -> bool:
	var path: Array = current_layout.get("cable", [])
	for i in range(path.size() - 1):
		if _distance_to_segment(player.global_position, path[i], path[i + 1]) <= HeistConfig.CLUE_CABLE_RANGE:
			return true
	return false


func _distance_to_segment(point: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var length_sq := ab.length_squared()
	if length_sq <= 0.0001:
		return point.distance_to(a)
	var t := clampf((point - a).dot(ab) / length_sq, 0.0, 1.0)
	return point.distance_to(a + ab * t)


func _cable_toast() -> String:
	var payout_mult := float(HeistConfig.job_data(run_state.job_number)["payout"]) * HeistConfig.floor_loot_mult(floor_number)
	var payout := HeistConfig.round_payout(HeistConfig.MAIN_SAFE_CASH, payout_mult)
	return "CLUE: Yellow cable leads to the Main Wired Safe ($%s)!" % _format_cash(payout)


func _format_cash(amount: int) -> String:
	var raw := str(amount)
	var out := ""
	var count := 0
	for i in range(raw.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = raw[i] + out
		count += 1
	return out


func _check_watch_clue() -> void:
	var index := int(current_layout.get("watch_guard_index", 1))
	if index < 0 or index >= guards.size():
		return
	var guard = guards[index]
	if guard.pause_left <= 0.0:
		return
	var wp: Dictionary = guard.waypoints[guard.waypoint_index]
	if not bool(wp.get("watch", false)):
		return
	if player.global_position.distance_to(guard.global_position) > HeistConfig.CLUE_WATCH_RANGE:
		return
	if not is_in_player_sight(guard.global_position):
		return
	if not Vision.has_line_of_sight(player, guard.global_position):
		return
	_queue_clue("watch", "CLUE: Guard babysitting a safe - high-value loot!")


func _check_camera_clue() -> void:
	for camera in cameras:
		var seen := is_in_player_sight(camera.global_position) or is_in_player_sight(camera.watch_pos)
		if not seen:
			continue
		if player.global_position.distance_to(camera.watch_pos) <= HeistConfig.CLUE_CAMERA_RANGE:
			_queue_clue("camera", "CLUE: Camera coverage - guards high-value loot, never decoys!")
			return
		if player.global_position.distance_to(camera.global_position) <= HeistConfig.CLUE_CAMERA_RANGE:
			_queue_clue("camera", "CLUE: Camera coverage - guards high-value loot, never decoys!")
			return


func _queue_clue(clue_id: String, text: String) -> void:
	if clue_seen.has(clue_id):
		return
	clue_seen[clue_id] = true
	_play("clue_found")
	_queue_toast(text, HeistConfig.CLUE_TOAST_TIME)


func _queue_toast(text: String, duration: float) -> void:
	toast_queue.append({"text": text, "time": duration})
	if toast_left <= 0.0:
		_show_next_toast()


func _show_next_toast() -> void:
	if toast_queue.is_empty():
		hud.set_toast("")
		toast_left = 0.0
		return
	var next: Dictionary = toast_queue.pop_front()
	hud.set_toast(str(next["text"]))
	toast_left = float(next["time"])


func _tick_toasts(delta: float) -> void:
	if toast_left <= 0.0:
		return
	toast_left = maxf(0.0, toast_left - delta)
	if toast_left <= 0.0:
		_show_next_toast()


func _spawn_cash_pop(pos: Vector2, amount: int) -> void:
	cash_pops.append({"pos": pos, "text": "+$%s!" % _format_cash(amount), "life": HeistConfig.CASH_POPUP_TIME})
	_redraw_fx()


func _tick_cash_pops(delta: float) -> void:
	var kept: Array = []
	for pop in cash_pops:
		pop["life"] = float(pop["life"]) - delta
		if float(pop["life"]) > 0.0:
			kept.append(pop)
	cash_pops = kept
	if not cash_pops.is_empty():
		_redraw_fx()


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
		_redraw_fx()
	elif emp_ring_radius > 0.0:
		emp_ring_radius = 0.0
		_redraw_fx()


func _disable_cameras_in_pulse() -> bool:
	var disabled_any := false
	for camera in cameras:
		var dist := player.global_position.distance_to(camera.global_position)
		if dist > HeistConfig.EMP_RADIUS:
			continue
		if not Vision.has_line_of_sight(player, camera.global_position):
			continue
		camera.disable_for(HeistConfig.EMP_DISABLE_TIME)
		disabled_any = true
	return disabled_any


func _clear_effects() -> void:
	for cloud in smoke_clouds:
		if cloud != null and is_instance_valid(cloud):
			cloud.queue_free()
	smoke_clouds.clear()
	emp_ring_left = 0.0
	emp_ring_radius = 0.0
	_redraw_fx()


func _refresh_hud() -> void:
	hud.set_gadget_charges(run_state.smoke_charges, run_state.emp_charges)
	if _job_active():
		hud.set_job_text(job_hud_text())
	if phase == Phase.CASING:
		hud.show_casing(player.bag_label(), is_trespassing())
	elif phase == Phase.MASKED_UP:
		hud.show_masked(player.bag_label(), going_criminal_left > 0.0)
	elif phase == Phase.ALARM:
		hud.show_alarm(player.bag_label(), countdown, banner_left, is_countdown_paused())
	elif phase == Phase.ESCAPED:
		hud.show_escape_banner(last_take, last_greed_bonus)
	elif phase == Phase.BUSTED:
		hud.show_run_over(run_state.job_number, run_state.total_haul, run_state.heists_cleared)
		_apply_continue_hint()
	elif phase == Phase.SHOP:
		hud.hide_shop_hud()
		van_shop.refresh()
	elif phase == Phase.RUN_COMPLETE:
		hud.show_run_complete(run_state.banked_cash, run_state.upgrades_bought, run_state.owned_upgrade_names())
		_apply_continue_hint()

	if paused:
		hud.set_controls_visible(false)

	hud.set_overload_badge(_job_active() and player.is_overloaded())
	hud.set_controls_drop(player.is_overloaded(), phase == Phase.MASKED_UP or phase == Phase.ALARM)
	hud.set_escape_callout(_escape_callout_visible())
	hud.set_bag_tier(run_state.bag_tier)
	hud.set_vault_tracker(_vault_tracker_text(), _vault_code_complete(), vault_opened)
	if vault_banner_left > 0.0:
		var payout := int(HeistConfig.VAULT_PAYOUTS[run_state.job_number])
		hud.show_floor_banner("VAULT CRACKED! +$%s - RUN TO FLOOR 1 VAN!" % _format_cash(payout))
	elif floor_banner_left > 0.0:
		hud.show_floor_banner("FLOOR %d" % floor_number)
	else:
		hud.show_floor_banner("")
	_refresh_world_prompt()

	if bag_full_left > 0.0:
		hud.show_message("BAG FULL")
	elif grab_loot_left > 0.0:
		hud.show_message("GRAB SOME LOOT FIRST")
	elif casing_prompt_left > 0.0:
		hud.show_message(casing_prompt_text)
	elif _job_active():
		hud.show_message("")


func _refresh_world_prompt() -> void:
	if not _job_active():
		hud.set_world_prompt("", Vector2.ZERO)
		return
	var text := ""
	var anchor := Vector2.ZERO
	var gold := false
	if floor_number == 1 and van.player_inside(player):
		anchor = van.global_position + Vector2(-70.0, -48.0)
		if phase == Phase.CASING:
			text = "GO CRIMINAL FIRST"
		elif player.bag_cash < 1:
			text = "GRAB LOOT FIRST"
		else:
			text = "[E] ESCAPE ($%s)" % _format_cash(player.bag_cash)
	else:
		var drop := _nearest_drop()
		var shortcut := _nearest_shortcut()
		var target := _nearest_closed_container()
		if drop != null:
			anchor = drop.global_position + Vector2(-70.0, -42.0)
			if player.is_overloaded():
				text = HeistConfig.PROMPT_OVERLOADED
				gold = true
			else:
				text = HeistConfig.PROMPT_PICKUP
				gold = true
		elif shortcut != null:
			anchor = shortcut.global_position + Vector2(-80.0, -42.0)
			if phase == Phase.CASING:
				text = "GO CRIMINAL FIRST [SPACE]"
			else:
				text = _shortcut_prompt(shortcut)
		elif target != null:
			anchor = target.global_position + Vector2(-70.0, -42.0)
			if phase == Phase.CASING:
				text = "GO CRIMINAL FIRST [SPACE]"
			elif player.has_room_for(target.slot_cost):
				text = "[HOLD E] CRACK"
			elif player.is_overloaded():
				text = HeistConfig.PROMPT_OVERLOADED
				gold = true
			else:
				text = HeistConfig.PROMPT_GREED
				gold = true
		else:
			var stair := _nearest_stair()
			var clue := _nearest_clue()
			if stair != null:
				anchor = stair.global_position + Vector2(-70.0, -48.0)
				text = _stair_prompt(stair)
			elif _near_vault():
				anchor = grand_vault.global_position + Vector2(-90.0, -58.0)
				if phase == Phase.CASING:
					text = "GO CRIMINAL [HOLD SPACE] TO CRACK VAULT"
				else:
					text = "[E] ENTER VAULT CODE"
			elif clue != null:
				anchor = clue.global_position + Vector2(-80.0, -42.0)
				text = "[E] READ VAULT CODE" if clue.read else "[E] INSPECT CODE CLUE"
	if player.mask_progress > 0.0 and phase == Phase.CASING:
		text = "GOING CRIMINAL..."
		anchor = player.global_position + Vector2(-60.0, -52.0)
		gold = false
	hud.set_world_prompt(text, anchor, gold)


func _on_shop_buy(index: int) -> void:
	_play("ui_click", -6.0)
	if van_shop.buy_offer(index):
		_play("shop_buy")
	else:
		_play("denied")


func _on_shop_reroll() -> void:
	_play("ui_click", -6.0)
	if van_shop.reroll():
		_play("shop_reroll")


func _on_shop_buy_smoke() -> void:
	_play("ui_click", -6.0)
	if van_shop.buy_smoke():
		_play("shop_buy")


func _on_shop_buy_emp() -> void:
	_play("ui_click", -6.0)
	if van_shop.buy_emp():
		_play("shop_buy")


func _redraw_fx() -> void:
	if fx_overlay:
		fx_overlay.queue_redraw()


func prop_sight_state(index: int) -> String:
	if props_root == null or index < 0 or index >= props_root.props.size():
		return ""
	var prop: Dictionary = props_root.props[index]
	if is_in_player_sight(prop["pos"]):
		return "full"
	return "grey"


func is_in_player_sight(point: Vector2) -> bool:
	if fog == null or player == null:
		return true
	return fog.is_in_sight(point, player.global_position)


func _cable_in_sight() -> bool:
	var path: Array = current_layout.get("cable", [])
	for point in path:
		if is_in_player_sight(point):
			return true
	return false


func _update_fog() -> void:
	if fog == null:
		return
	fog.rebuild(player, map.get_wall_rects())
	if prop_fog:
		prop_fog.apply_polygon(fog.polygon)
	_scout_clues()
	_apply_live_visibility()
	_apply_clue_draw_modes()
	if memory_layer:
		memory_layer.queue_redraw()
	map.queue_redraw()
	if wall_layer:
		wall_layer.queue_redraw()


func clue_display_state(kind: String) -> String:
	var in_sight := false
	var remembered := bool(scouted.get(kind, false))
	if kind == "cable":
		in_sight = _cable_in_sight()
	elif kind == "junction":
		in_sight = is_in_player_sight(current_layout.get("junction", Vector2.ZERO))
	elif kind == "dust":
		in_sight = is_in_player_sight(current_layout.get("gold_dust", Vector2.ZERO))
	if in_sight:
		return "live"
	if remembered:
		return "memory"
	return "hidden"


func _apply_clue_draw_modes() -> void:
	# Live clues draw on the map inside the sight hole. Scouted memory is redrawn above the fog.
	map.set_clue_modes(
		"live" if clue_display_state("cable") == "live" else "hidden",
		"live" if clue_display_state("junction") == "live" else "hidden",
		"live" if clue_display_state("dust") == "live" else "hidden"
	)


func _scout_clues() -> void:
	if _cable_in_sight():
		scouted["cable"] = true
	if is_in_player_sight(current_layout.get("junction", Vector2.ZERO)):
		scouted["junction"] = true
	if is_in_player_sight(current_layout.get("gold_dust", Vector2.ZERO)):
		scouted["dust"] = true
	for camera in cameras:
		if is_in_player_sight(camera.global_position):
			scouted["cam_%d" % camera.get_instance_id()] = true
			camera.scouted = true
	_scout_shortcuts_and_drops()
	for stair in stair_nodes:
		if stair != null and is_instance_valid(stair) and is_in_player_sight(stair.global_position):
			stair.scouted = true
	if grand_vault != null and is_instance_valid(grand_vault) and is_in_player_sight(grand_vault.global_position):
		grand_vault.scouted = true
	for clue in clue_nodes:
		if clue != null and is_instance_valid(clue) and is_in_player_sight(clue.global_position):
			clue.scouted = true
			if not clue_intro_shown:
				clue_intro_shown = true
				_queue_toast(HeistConfig.CLUE_TOAST, HeistConfig.CLUE_TOAST_TIME)


func _apply_live_visibility() -> void:
	for guard in guards:
		guard.visible = is_in_player_sight(guard.global_position)
	for camera in cameras:
		var live := is_in_player_sight(camera.global_position)
		camera.visible = live or camera.scouted
		camera.show_cone = live and not camera.breaker_off
		camera.muted = camera.scouted and not live
		camera.queue_redraw()
	for cloud in smoke_clouds:
		if cloud != null and is_instance_valid(cloud):
			cloud.visible = is_in_player_sight(cloud.global_position)
	for container in containers:
		container.set_show_sprite(is_in_player_sight(container.global_position))
	_apply_shortcut_draw_modes()
	for stair in stair_nodes:
		if stair == null or not is_instance_valid(stair):
			continue
		if is_in_player_sight(stair.global_position):
			stair.set_draw_mode("live")
		elif stair.scouted:
			stair.set_draw_mode("memory")
		else:
			stair.set_draw_mode("hidden")
	if grand_vault != null and is_instance_valid(grand_vault):
		if is_in_player_sight(grand_vault.global_position):
			grand_vault.set_draw_mode("live")
		elif grand_vault.scouted:
			grand_vault.set_draw_mode("memory")
		else:
			grand_vault.set_draw_mode("hidden")
	for clue in clue_nodes:
		if clue == null or not is_instance_valid(clue):
			continue
		if is_in_player_sight(clue.global_position):
			clue.set_draw_mode("live")
		elif clue.scouted:
			clue.set_draw_mode("memory")
		else:
			clue.set_draw_mode("hidden")


func _draw_memory() -> void:
	if current_layout.is_empty():
		return
	var fade := HeistConfig.SCOUTED_OPACITY
	if scouted.get("cable", false) and not _cable_in_sight():
		map.draw_cable_memory(memory_layer, current_layout.get("cable", []))
	if scouted.get("dust", false) and not is_in_player_sight(current_layout.get("gold_dust", Vector2.ZERO)):
		map.draw_gold_memory(memory_layer, current_layout["gold_dust"])
	if scouted.get("junction", false) and not is_in_player_sight(current_layout.get("junction", Vector2.ZERO)):
		map.draw_junction_memory(memory_layer, current_layout["junction"])
	if map.lens_active:
		var pulse := 0.28 + 0.22 * absf(sin(map.lens_time * 2.2))
		var color := HeistConfig.COLOR_LENS_RING
		color.a = pulse
		for target in map.lens_targets():
			memory_layer.draw_arc(target, HeistConfig.LENS_RING_RADIUS, 0.0, TAU, 36, color, 2.0)
	_draw_shortcut_memory()
	_draw_drop_memory()


func _draw_fx() -> void:
	if emp_ring_radius > 0.0:
		fx_overlay.draw_arc(player.global_position, emp_ring_radius, 0.0, TAU, 48, Color(0.25, 0.65, 1.0, 0.95), 3.0)
	if vault_ping_left > 0.0 and grand_vault != null and is_instance_valid(grand_vault):
		var ping_t := 1.0 - (vault_ping_left / HeistConfig.VAULT_PING_TIME)
		fx_overlay.draw_arc(grand_vault.global_position, HeistConfig.VAULT_PING_RADIUS * ping_t, 0.0, TAU, 40, Color(0.95, 0.35, 0.25, 1.0 - ping_t), 3.0)
	var font := ThemeDB.fallback_font
	for pop in cash_pops:
		var life := float(pop["life"])
		var rise := (1.0 - life / HeistConfig.CASH_POPUP_TIME) * HeistConfig.CASH_POPUP_RISE
		var pos: Vector2 = pop["pos"] + Vector2(-28.0, -32.0 - rise)
		var alpha := clampf(life / HeistConfig.CASH_POPUP_TIME, 0.0, 1.0)
		var outline := Color(0.08, 0.06, 0.02, alpha)
		var gold := Color(1.0, 0.84, 0.22, alpha)
		var text := str(pop["text"])
		fx_overlay.draw_string(font, pos + Vector2(-1.0, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, outline)
		fx_overlay.draw_string(font, pos + Vector2(1.0, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, outline)
		fx_overlay.draw_string(font, pos + Vector2(0.0, -1.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, outline)
		fx_overlay.draw_string(font, pos + Vector2(0.0, 1.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, outline)
		fx_overlay.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, gold)


func _item_from_container(container: Node2D) -> Dictionary:
	return {
		"kind": container.kind,
		"cash": container.cash_value,
		"slots": container.slot_cost,
	}


func drop_greed() -> bool:
	if paused or not _heist_live():
		return false
	if not player.is_overloaded():
		return false
	var item: Dictionary = player.clear_overload()
	if item.is_empty():
		return false
	var drop := Node2D.new()
	drop.set_script(load("res://scripts/dropped_loot.gd"))
	drops_root.add_child(drop)
	drop.setup(player.global_position, item)
	dropped_items.append(drop)
	_play("greed_drop")
	_update_fog()
	_refresh_hud()
	return true


func try_pickup(drop: Node2D = null) -> bool:
	if paused or not _heist_live():
		return false
	if drop == null:
		drop = _nearest_drop()
	if drop == null:
		return false
	var item: Dictionary = drop.item
	var slots := int(item["slots"])
	var cash := int(item["cash"])
	if player.has_room_for(slots):
		player.add_loot(cash, slots)
	elif not player.is_overloaded():
		player.take_greed_carry(item)
		_queue_toast(HeistConfig.TOAST_OVERLOADED, HeistConfig.OVERLOAD_TOAST_TIME)
		_play("greed_overload", -3.0)
	else:
		_play("bag_full")
		return false
	_play("greed_pickup")
	_spawn_cash_pop(drop.global_position, cash)
	dropped_items.erase(drop)
	drop.queue_free()
	_refresh_hud()
	return true


func _nearest_drop() -> Node2D:
	var best: Node2D = null
	var best_dist := HeistConfig.DROP_PICKUP_RANGE
	for drop in dropped_items:
		if drop == null or not is_instance_valid(drop):
			continue
		var dist := player.global_position.distance_to(drop.global_position)
		if dist <= best_dist:
			best_dist = dist
			best = drop
	return best


func _nearest_shortcut() -> Node2D:
	var best: Node2D = null
	var best_dist := HeistConfig.SHORTCUT_RANGE
	for shortcut in shortcuts:
		if shortcut == null or not is_instance_valid(shortcut):
			continue
		if shortcut.kind != "vent" and shortcut.used:
			continue
		if shortcut.kind == "vent" and vent_cooldown_left > 0.0:
			continue
		var dist := player.global_position.distance_to(shortcut.global_position)
		if dist <= best_dist:
			best_dist = dist
			best = shortcut
	return best


func _shortcut_prompt(shortcut: Node2D) -> String:
	if shortcut.kind == "latch":
		return "[HOLD E] OPEN LATCH"
	if shortcut.kind == "breaker":
		return "[HOLD E] FLIP BREAKER"
	return "[HOLD E] CRAWL THROUGH VENT"


func _update_shortcut_hold(delta: float, shortcut: Node2D) -> void:
	if player.crack_target != null:
		player.crack_target.crack_progress = 0.0
		player.crack_target.queue_redraw()
	player.cracking = false
	player.crack_target = null
	if shortcut_hold_target != null and shortcut_hold_target != shortcut:
		shortcut_hold_target.progress = 0.0
		shortcut_hold_target.queue_redraw()
	var holding := Input.is_action_pressed("interact")
	if not holding:
		shortcut.progress = 0.0
		shortcut.queue_redraw()
		shortcut_hold_target = null
		if audio:
			audio.stop_shortcut_loop()
		return
	shortcut_hold_target = shortcut
	if audio:
		audio.start_shortcut_loop()
	shortcut.progress += delta
	shortcut.queue_redraw()
	if shortcut.progress >= shortcut.hold_time:
		_finish_shortcut(shortcut)


func _finish_shortcut(shortcut: Node2D) -> void:
	shortcut_hold_target = null
	if audio:
		audio.stop_shortcut_loop()
	if shortcut.kind == "latch":
		shortcut.mark_used()
		_rebuild_guard_nav()
		_queue_toast(HeistConfig.TOAST_LATCH_OPEN, HeistConfig.LATCH_TOAST_TIME)
		_play("latch_open")
	elif shortcut.kind == "breaker":
		shortcut.mark_used()
		cameras_disabled = true
		for camera in cameras:
			camera.set_breaker_off(true)
		_queue_toast(HeistConfig.TOAST_CAMERAS_OFF, HeistConfig.CAMERAS_OFF_TOAST_TIME)
		_play("breaker_flip")
	elif shortcut.kind == "vent":
		player.global_position = shortcut.linked_pos
		player.velocity = Vector2.ZERO
		player.reset_footsteps()
		_play("vent_crawl")
		vent_cooldown_left = HeistConfig.VENT_COOLDOWN
		shortcut.progress = 0.0
		_update_fog()
	_refresh_hud()


func _rebuild_shortcuts() -> void:
	for shortcut in shortcuts:
		if shortcut != null and is_instance_valid(shortcut):
			shortcut.queue_free()
	shortcuts.clear()
	var data: Dictionary = current_layout.get("shortcut", {})
	if data.is_empty():
		return
	var kind := str(data.get("kind", ""))
	if kind == "latch":
		_add_shortcut_latch(data["pos"])
	elif kind == "breaker":
		_add_shortcut_breaker(data["pos"])
	elif kind == "vents":
		_add_shortcut_vent(data["vent_a"], "VENT A", data["vent_b"])
		_add_shortcut_vent(data["vent_b"], "VENT B", data["vent_a"])


func _add_shortcut_latch(pos: Vector2) -> void:
	var shortcut := Node2D.new()
	shortcut.set_script(load("res://scripts/shortcut.gd"))
	shortcuts_root.add_child(shortcut)
	shortcut.setup_latch(pos)
	shortcuts.append(shortcut)


func _add_shortcut_breaker(pos: Vector2) -> void:
	var shortcut := Node2D.new()
	shortcut.set_script(load("res://scripts/shortcut.gd"))
	shortcuts_root.add_child(shortcut)
	shortcut.setup_breaker(pos)
	shortcuts.append(shortcut)


func _add_shortcut_vent(pos: Vector2, label: String, linked: Vector2) -> void:
	var shortcut := Node2D.new()
	shortcut.set_script(load("res://scripts/shortcut.gd"))
	shortcuts_root.add_child(shortcut)
	shortcut.setup_vent(pos, label, linked)
	shortcuts.append(shortcut)


func _clear_drops() -> void:
	for drop in dropped_items:
		if drop != null and is_instance_valid(drop):
			drop.queue_free()
	dropped_items.clear()


func _tick_drops(delta: float) -> void:
	for drop in dropped_items:
		if drop != null and is_instance_valid(drop):
			drop.tick_drop(delta)


func _scout_shortcuts_and_drops() -> void:
	var saw_shortcut := false
	for shortcut in shortcuts:
		if shortcut == null or not is_instance_valid(shortcut):
			continue
		if is_in_player_sight(_shortcut_sight_point(shortcut)):
			shortcut.scouted = true
			saw_shortcut = true
	if saw_shortcut:
		_check_shortcut_toast()
	for drop in dropped_items:
		if drop == null or not is_instance_valid(drop):
			continue
		if is_in_player_sight(drop.global_position):
			drop.scouted = true


func _check_shortcut_toast() -> void:
	if clue_seen.has("shortcut"):
		return
	var seen := false
	for shortcut in shortcuts:
		if shortcut != null and is_instance_valid(shortcut) and shortcut.scouted:
			seen = true
			break
	if not seen:
		return
	var kind := str(current_layout.get("shortcut", {}).get("kind", ""))
	if kind == "latch":
		_queue_clue("shortcut", HeistConfig.TOAST_SHORTCUT_LATCH)
	elif kind == "breaker":
		_queue_clue("shortcut", HeistConfig.TOAST_SHORTCUT_BREAKER)
	elif kind == "vents":
		_queue_clue("shortcut", HeistConfig.TOAST_SHORTCUT_VENT)


func _apply_shortcut_draw_modes() -> void:
	for shortcut in shortcuts:
		if shortcut == null or not is_instance_valid(shortcut):
			continue
		var live := is_in_player_sight(_shortcut_sight_point(shortcut))
		if live:
			shortcut.set_draw_mode("live")
		elif shortcut.scouted:
			shortcut.set_draw_mode("memory")
		else:
			shortcut.set_draw_mode("hidden")
	for drop in dropped_items:
		if drop == null or not is_instance_valid(drop):
			continue
		var live := is_in_player_sight(drop.global_position)
		if live:
			drop.set_draw_mode("live")
		elif drop.scouted:
			drop.set_draw_mode("memory")
		else:
			drop.set_draw_mode("hidden")


func _draw_shortcut_memory() -> void:
	var fade := HeistConfig.SCOUTED_OPACITY
	for shortcut in shortcuts:
		if shortcut == null or not is_instance_valid(shortcut):
			continue
		if not shortcut.scouted or is_in_player_sight(_shortcut_sight_point(shortcut)):
			continue
		var pos: Vector2 = shortcut.global_position
		if shortcut.kind == "latch":
			var door := Color(0.16, 0.12, 0.10, fade)
			memory_layer.draw_rect(Rect2(pos.x - 28.0, pos.y - 14.0, 56.0, 28.0), door)
			var bar := HeistConfig.COLOR_LATCH_BAR
			bar.a = fade
			if not shortcut.used:
				memory_layer.draw_line(pos + Vector2(-22.0, 0.0), pos + Vector2(22.0, 0.0), bar, 3.0)
		elif shortcut.kind == "breaker":
			var fill := HeistConfig.COLOR_BREAKER
			fill.a = fade
			memory_layer.draw_rect(Rect2(pos.x - 10.0, pos.y - 12.0, 20.0, 24.0), fill)
		elif shortcut.kind == "vent":
			var vent := HeistConfig.COLOR_VENT
			vent.a = fade
			memory_layer.draw_rect(Rect2(pos.x - 12.0, pos.y - 12.0, 24.0, 24.0), vent)


func _draw_drop_memory() -> void:
	var fade := HeistConfig.SCOUTED_OPACITY
	for drop in dropped_items:
		if drop == null or not is_instance_valid(drop):
			continue
		if not drop.scouted or is_in_player_sight(drop.global_position):
			continue
		var gold := HeistConfig.COLOR_OVERLOAD
		gold.a = fade
		memory_layer.draw_rect(Rect2(drop.global_position.x - 8.0, drop.global_position.y - 8.0, 16.0, 16.0), gold)


func _shortcut_sight_point(shortcut: Node2D) -> Vector2:
	if shortcut.kind == "latch":
		return shortcut.global_position + Vector2(0.0, -20.0)
	return shortcut.global_position


func shortcut_display_state() -> String:
	if shortcuts.is_empty():
		return "hidden"
	var shortcut = shortcuts[0]
	if is_in_player_sight(_shortcut_sight_point(shortcut)):
		return "live"
	if shortcut.scouted:
		return "memory"
	return "hidden"


func _escape_callout_visible() -> bool:
	if not _heist_live():
		return false
	if floor_number < 2:
		return false
	return player.bag_cash >= 1


func _nearest_stair() -> Node2D:
	if stair_cooldown_left > 0.0 or stair_phase != "":
		return null
	var best: Node2D = null
	var best_dist := HeistConfig.STAIR_RANGE
	for stair in stair_nodes:
		if stair == null or not is_instance_valid(stair):
			continue
		var dist := player.global_position.distance_to(stair.global_position)
		if dist <= best_dist:
			best_dist = dist
			best = stair
	return best


func _stair_prompt(stair: Node2D) -> String:
	var data: Dictionary = stair.get_meta("data")
	var dest := int(data["to_floor"])
	if str(data["dir"]) == "up":
		return "[E] UP TO FLOOR %d" % dest
	return "[E] DOWN TO FLOOR %d" % dest


func _try_use_stairs() -> bool:
	var stair := _nearest_stair()
	if stair == null:
		return false
	stair_pending = stair.get_meta("data")
	stair_phase = "out"
	stair_fade_left = HeistConfig.STAIR_FADE_TIME
	if int(stair_pending["to_floor"]) > floor_number:
		_play("stairs_up")
	else:
		_play("stairs_down")
	return true


func _tick_stairs(delta: float) -> void:
	if stair_phase == "":
		return
	stair_fade_left = maxf(0.0, stair_fade_left - delta)
	var t := 1.0 - (stair_fade_left / HeistConfig.STAIR_FADE_TIME)
	if stair_phase == "out":
		stair_fade.color.a = t
		if stair_fade_left <= 0.0:
			_arrive_from_stairs()
			stair_phase = "in"
			stair_fade_left = HeistConfig.STAIR_FADE_TIME
	elif stair_phase == "in":
		stair_fade.color.a = 1.0 - t
		if stair_fade_left <= 0.0:
			stair_phase = ""
			stair_fade.color.a = 0.0


func _arrive_from_stairs() -> void:
	_save_floor_state()
	var dest := int(stair_pending["to_floor"])
	var landing: Vector2 = stair_pending["landing"]
	_show_floor(dest, true)
	player.global_position = landing
	player.reset_footsteps()
	var away := landing - Vector2(stair_pending["pos"])
	# Face away from the stairwell we arrived beside.
	var source := _stair_on_floor(dest, floor_number)
	if source != Vector2.ZERO:
		away = landing - source
	if away.length() > 0.0:
		player.facing = away.normalized()
	stair_cooldown_left = HeistConfig.STAIR_COOLDOWN
	arrival_grace_left = HeistConfig.STAIR_GRACE
	floor_banner_left = HeistConfig.FLOOR_BANNER_TIME
	_play("floor_arrive")
	_clear_effects()
	_update_fog()
	_refresh_hud()


func _stair_on_floor(floor_n: int, from_floor: int) -> Vector2:
	var layout: Dictionary = floor_states[floor_n - 1]["layout"]
	for stair in layout.get("stairs", []):
		if int(stair["to_floor"]) == from_floor:
			return stair["pos"]
	return Vector2.ZERO


func show_floor_now(floor_n: int) -> void:
	_save_floor_state()
	_show_floor(floor_n, true)
	_update_fog()
	_refresh_hud()


func _build_floor_states(job_number: int) -> void:
	floor_states.clear()
	for floor_n in range(1, HeistConfig.FLOOR_COUNT + 1):
		var base: Dictionary = Layouts.for_floor(job_number, floor_n)
		var cameras_needed := int(HeistConfig.FLOOR_CAMERAS[job_number][floor_n - 1])
		var layout: Dictionary = JobShuffle.apply(base, job_number, run_state.floor_seed(job_number, floor_n), cameras_needed)
		if floor_n >= 3:
			for stair in layout.get("stairs", []):
				if str(stair["dir"]) == "down":
					layout["landing_buffer"] = stair["pos"]
		floor_states.append({
			"layout": layout,
			"opened": [],
			"guards": [],
			"cameras": [],
			"scouted": {},
			"drops": [],
			"shortcuts": [],
			"clue_seen": {},
		})


func _save_floor_state() -> void:
	if floor_states.is_empty() or floor_number < 1 or floor_number > floor_states.size():
		return
	var state: Dictionary = floor_states[floor_number - 1]
	var opened: Array = []
	for container in containers:
		opened.append(container.opened)
	state["opened"] = opened
	var guard_state: Array = []
	for guard in guards:
		guard_state.append({
			"pos": guard.global_position,
			"waypoint_index": guard.waypoint_index,
			"pause_left": guard.pause_left,
			"facing": guard.facing,
			"base_cursor": guard.base_cursor,
			"side_trip": guard.side_trip,
			"suspicious": guard.suspicious,
			"last_seen": guard.last_seen,
			"suspicion_return": guard.suspicion_return,
			"show_question": guard.show_question,
		})
	state["guards"] = guard_state
	var camera_state: Array = []
	for camera in cameras:
		camera_state.append({"scouted": camera.scouted, "breaker_off": camera.breaker_off})
	state["cameras"] = camera_state
	state["scouted"] = scouted.duplicate()
	state["clue_seen"] = clue_seen.duplicate()
	var drops: Array = []
	for drop in dropped_items:
		if drop != null and is_instance_valid(drop):
			drops.append({"pos": drop.global_position, "item": drop.item.duplicate(), "scouted": drop.scouted})
	state["drops"] = drops
	var shortcut_state: Array = []
	for shortcut in shortcuts:
		shortcut_state.append({"used": shortcut.used, "scouted": shortcut.scouted})
	state["shortcuts"] = shortcut_state
	var stair_state: Array = []
	for stair in stair_nodes:
		stair_state.append(stair.scouted)
	state["stairs"] = stair_state
	state["vault_scouted"] = grand_vault != null and is_instance_valid(grand_vault) and grand_vault.scouted
	var clue_scouted: Array = []
	for clue in clue_nodes:
		clue_scouted.append(clue != null and is_instance_valid(clue) and clue.scouted)
	state["clue_scouted"] = clue_scouted


func _show_floor(floor_n: int, restore: bool) -> void:
	floor_number = floor_n
	var state: Dictionary = floor_states[floor_n - 1]
	current_layout = state["layout"]
	map.load_layout(current_layout)
	if wall_layer:
		wall_layer.queue_redraw()
	scouted = state.get("scouted", {}).duplicate()
	clue_seen = state.get("clue_seen", {}).duplicate()
	if _containers_match_floor():
		_configure_containers()
	else:
		_rebuild_containers()
	if restore:
		var opened: Array = state.get("opened", [])
		for i in mini(opened.size(), containers.size()):
			containers[i].opened = bool(opened[i])
			containers[i].queue_redraw()
	_rebuild_guards()
	if restore:
		var guard_state: Array = state.get("guards", [])
		for i in mini(guard_state.size(), guards.size()):
			guards[i].global_position = guard_state[i]["pos"]
			guards[i].waypoint_index = int(guard_state[i]["waypoint_index"])
			guards[i].pause_left = float(guard_state[i]["pause_left"])
			guards[i].facing = guard_state[i]["facing"]
			guards[i].base_cursor = int(guard_state[i].get("base_cursor", 0))
			guards[i].side_trip = str(guard_state[i].get("side_trip", ""))
			if bool(guard_state[i].get("suspicious", false)):
				guards[i].begin_suspicion(guard_state[i].get("last_seen", guards[i].global_position))
				guards[i].suspicion_return = bool(guard_state[i].get("suspicion_return", false))
				guards[i].show_question = bool(guard_state[i].get("show_question", false))
	_rebuild_cameras()
	if cameras_disabled:
		for camera in cameras:
			camera.set_breaker_off(true)
	_rebuild_shortcuts()
	if restore:
		var shortcut_state: Array = state.get("shortcuts", [])
		for i in mini(shortcut_state.size(), shortcuts.size()):
			shortcuts[i].scouted = bool(shortcut_state[i]["scouted"])
			if bool(shortcut_state[i]["used"]):
				shortcuts[i].mark_used()
	_rebuild_stairs()
	if restore:
		var stair_state: Array = state.get("stairs", [])
		for i in mini(stair_state.size(), stair_nodes.size()):
			stair_nodes[i].scouted = bool(stair_state[i])
	_clear_drops()
	if restore:
		for drop_data in state.get("drops", []):
			var drop := Node2D.new()
			drop.set_script(load("res://scripts/dropped_loot.gd"))
			drops_root.add_child(drop)
			drop.setup(drop_data["pos"], drop_data["item"])
			drop.scouted = bool(drop_data["scouted"])
			dropped_items.append(drop)
	van.visible = floor_n == 1
	_rebuild_props()
	_rebuild_vault_and_clues()
	toast_queue.clear()
	toast_left = 0.0
	hud.set_toast("")
	if alarm_started:
		for guard in guards:
			guard.set_alarm_mode(true)
		for camera in cameras:
			camera.set_alarm_mode(true)
	_apply_lens()
	_rebuild_guard_nav()


func _rebuild_guard_nav() -> void:
	if guard_nav == null:
		guard_nav = GuardNav.new()
	var latch_rect: Variant = null
	if latch_is_blocking():
		var half := HeistConfig.LATCH_SIZE * 0.5
		latch_rect = Rect2(HeistConfig.LATCH_POS - half, HeistConfig.LATCH_SIZE)
	guard_nav.request_rebuild(map.get_wall_rects(), latch_rect)
	for guard in guards:
		guard.nav = guard_nav
		guard.clear_path()


func _rebuild_props() -> void:
	if props_root == null:
		return
	var building := int(current_layout.get("building", run_state.job_number))
	props_root.rebuild(building, floor_number)
	if prop_fog:
		prop_fog.set_props(props_root.props, building == 1)


func _rebuild_stairs() -> void:
	for stair in stair_nodes:
		if stair != null and is_instance_valid(stair):
			stair.queue_free()
	stair_nodes.clear()
	for data in current_layout.get("stairs", []):
		var stair := Node2D.new()
		stair.set_script(load("res://scripts/stairs.gd"))
		stairs_root.add_child(stair)
		stair.setup(str(data["dir"]), data["pos"])
		stair.set_meta("data", data)
		stair_nodes.append(stair)


func _build_vault_state(job_number: int) -> void:
	var seed := run_state.vault_seed(job_number)
	vault_code = VaultCode.code_for(seed)
	var floor1: Dictionary = Layouts.for_floor(job_number, 1)
	var floor2: Dictionary = Layouts.for_floor(job_number, 2)
	vault_clues = [VaultCode.pick_clue(seed, floor1.get("clue_spots", []), floor2.get("clue_spots", []))]
	vault_opened = false
	vault_looted = false
	code_found = false
	clue_intro_shown = false


func _rebuild_vault_and_clues() -> void:
	if grand_vault != null and is_instance_valid(grand_vault):
		grand_vault.queue_free()
	grand_vault = null
	for clue in clue_nodes:
		if clue != null and is_instance_valid(clue):
			clue.queue_free()
	clue_nodes.clear()
	if floor_number == 3 and current_layout.has("vault_pos"):
		grand_vault = Node2D.new()
		grand_vault.set_script(load("res://scripts/grand_vault.gd"))
		add_child(grand_vault)
		grand_vault.z_index = 1
		grand_vault.setup(current_layout["vault_pos"])
		grand_vault.opened = vault_opened
		if floor_states.size() >= floor_number:
			grand_vault.scouted = bool(floor_states[floor_number - 1].get("vault_scouted", false))
	var saved_clue_scouted: Array = []
	if floor_states.size() >= floor_number:
		saved_clue_scouted = floor_states[floor_number - 1].get("clue_scouted", [])
	for clue in vault_clues:
		if int(clue["floor"]) != floor_number:
			continue
		var node := Node2D.new()
		node.set_script(load("res://scripts/code_clue.gd"))
		add_child(node)
		node.z_index = 1
		node.setup(clue["pos"])
		node.read = bool(clue["read"])
		if clue_nodes.size() < saved_clue_scouted.size():
			node.scouted = bool(saved_clue_scouted[clue_nodes.size()])
		clue_nodes.append(node)


func _vault_tracker_text() -> String:
	if not _job_active():
		return ""
	if vault_opened:
		return "VAULT: OPEN"
	if code_found:
		return "VAULT CODE: %s" % VaultCode.format_code(vault_code)
	return "VAULT CODE: ???"


func _keypad_note_text() -> String:
	if _clue_was_read():
		return "VAULT CODE: %s" % VaultCode.format_code(vault_code)
	return "CODE UNKNOWN"


func _clue_was_read() -> bool:
	return vault_clues.size() == 1 and bool(vault_clues[0]["read"])


func _vault_code_complete() -> bool:
	return code_found or vault_opened


func _near_vault() -> bool:
	if grand_vault == null or not is_instance_valid(grand_vault) or vault_opened:
		return false
	return player.global_position.distance_to(grand_vault.global_position) <= HeistConfig.VAULT_RANGE


func _nearest_clue() -> Node2D:
	var best: Node2D = null
	var best_dist := HeistConfig.CLUE_RANGE
	for clue in clue_nodes:
		if clue == null or not is_instance_valid(clue):
			continue
		var dist := player.global_position.distance_to(clue.global_position)
		if dist <= best_dist:
			best_dist = dist
			best = clue
	return best


func _try_read_clue() -> bool:
	var clue := _nearest_clue()
	if clue == null:
		return false
	for data in vault_clues:
		if int(data["floor"]) == floor_number and Vector2(data["pos"]).distance_to(clue.global_position) < 1.0:
			data["read"] = true
			clue.read = true
			code_found = true
			clue.queue_redraw()
			_queue_toast("VAULT CODE FOUND: %s" % VaultCode.format_code(vault_code), HeistConfig.CLUE_TOAST_TIME)
			_play("code_clue_read")
			return true
	return false


func _try_open_keypad() -> bool:
	if phase == Phase.CASING:
		_play("denied")
		return false
	if not _near_vault():
		return false
	keypad_open = true
	keypad.open_keypad(_keypad_note_text())
	_play("keypad_open")
	return true


func close_keypad() -> void:
	keypad_open = false
	if keypad:
		keypad.close_keypad()


func submit_vault_code(code: String) -> bool:
	if code.length() < 3:
		_play("keypad_short")
		if keypad:
			keypad.show_short()
		return false
	_play("keypad_enter")
	if code == vault_code:
		_crack_vault()
		return true
	_wrong_vault_code()
	return false


func _on_keypad_digit(digit: int) -> void:
	if keypad_open:
		_type_keypad_digit(digit)


func _on_keypad_clear() -> void:
	if keypad_open:
		var before: int = keypad.entry.length()
		keypad.clear_entry()
		if keypad.entry.length() != before:
			_play("keypad_clear")


func _on_keypad_enter() -> void:
	if keypad_open:
		submit_vault_code(keypad.entry)


func _handle_keypad_input(event: InputEvent) -> bool:
	if event.is_action_pressed("restart"):
		return false
	if event.is_action_pressed("pause"):
		_play("keypad_close")
		close_keypad()
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		var key: InputEventKey = event
		var digit := _digit_from_key(key)
		if digit >= 0:
			_type_keypad_digit(digit)
			return true
		if key.keycode == KEY_BACKSPACE:
			_backspace_keypad()
			return true
		if key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
			submit_vault_code(keypad.entry)
			return true
	return true


func _digit_from_key(key: InputEventKey) -> int:
	if key.keycode >= KEY_0 and key.keycode <= KEY_9:
		return key.keycode - KEY_0
	if key.keycode >= KEY_KP_0 and key.keycode <= KEY_KP_9:
		return key.keycode - KEY_KP_0
	return -1


func _crack_vault() -> void:
	close_keypad()
	vault_opened = true
	code_found = true
	if grand_vault:
		grand_vault.opened = true
		grand_vault.queue_redraw()
	var payout := int(HeistConfig.VAULT_PAYOUTS[run_state.job_number])
	vault_banner_left = HeistConfig.VAULT_BANNER_TIME
	_play("vault_open")
	if player.has_room_for(HeistConfig.VAULT_SLOTS):
		player.add_loot(payout, HeistConfig.VAULT_SLOTS)
		_play("vault_loot")
		_spawn_cash_pop(player.global_position, payout)
	elif not player.is_overloaded():
		player.take_greed_carry({"kind": "vault", "cash": payout, "slots": HeistConfig.VAULT_SLOTS})
		_play("loot_cash", -4.0)
		_play("greed_overload", -3.0)
		_queue_toast(HeistConfig.TOAST_OVERLOADED, HeistConfig.OVERLOAD_TOAST_TIME)
		_spawn_cash_pop(player.global_position, payout)
	else:
		var drop := Node2D.new()
		drop.set_script(load("res://scripts/dropped_loot.gd"))
		drops_root.add_child(drop)
		drop.setup(player.global_position, {"kind": "vault", "cash": payout, "slots": HeistConfig.VAULT_SLOTS})
		dropped_items.append(drop)
		_queue_toast(HeistConfig.VAULT_DROP_TOAST, HeistConfig.CLUE_TOAST_TIME)
	vault_looted = true
	if not alarm_started:
		start_alarm()
	_refresh_hud()


func _wrong_vault_code() -> void:
	if keypad:
		keypad.show_wrong()
	_play("keypad_wrong")
	if audio:
		audio.play_delayed("vault_ping", 0.25)
	vault_wrong_left = HeistConfig.VAULT_WRONG_CLEAR
	vault_ping_left = HeistConfig.VAULT_PING_TIME
	if grand_vault == null:
		return
	var investigating := false
	for guard in guards:
		if guard.global_position.distance_to(grand_vault.global_position) <= HeistConfig.VAULT_PING_RADIUS:
			guard.investigate(grand_vault.global_position)
			investigating = true
	if investigating:
		_play("guard_investigate")
	_redraw_fx()


func _tick_vault_fx(delta: float) -> void:
	if vault_banner_left > 0.0:
		vault_banner_left = maxf(0.0, vault_banner_left - delta)
	if vault_ping_left > 0.0:
		vault_ping_left = maxf(0.0, vault_ping_left - delta)
		_redraw_fx()
	if grand_vault != null and is_instance_valid(grand_vault):
		grand_vault.tick_vault(delta)
	for clue in clue_nodes:
		if clue != null and is_instance_valid(clue):
			clue.tick_clue(delta)


func latch_is_blocking() -> bool:
	for shortcut in shortcuts:
		if shortcut != null and shortcut.kind == "latch":
			return shortcut.is_blocking()
	return false


func _play(cue: String, volume_db: float = 0.0) -> void:
	if audio:
		audio.play(cue, volume_db)


func _on_player_footstep(sneaking: bool) -> void:
	if audio:
		audio.play_footstep(sneaking, run_state.job_number, player.is_overloaded())


func _ambience_for_job(job_number: int) -> String:
	if job_number == 2:
		return "amb_art_gallery"
	if job_number == 3:
		return "amb_vault_hq"
	return "amb_corner_bank"


func _stop_job_audio() -> void:
	if audio == null:
		return
	audio.delayed.clear()
	audio.stop_siren()
	audio.stop_crack()
	audio.stop_polish_loops()
	audio.fade_out_ambience(0.3)


func _tick_audio(delta: float) -> void:
	if hover_cooldown > 0.0:
		hover_cooldown = maxf(0.0, hover_cooldown - delta)
	if audio:
		audio.tick(delta)


func _sync_crack_loop() -> void:
	if audio == null:
		return
	if player.cracking and player.crack_target != null and _job_active() and not paused:
		if player.crack_target.kind == LootContainer.Kind.DRAWER:
			audio.start_crack("crack_drawer_loop")
		else:
			audio.start_crack("crack_safe_loop")
	else:
		audio.stop_crack()


func _tick_countdown_audio() -> void:
	if paused or countdown_pause_left > 0.0 or not countdown_running:
		return
	var shown := int(ceil(countdown))
	if shown == last_countdown_second:
		return
	last_countdown_second = shown
	if shown >= 11 and shown <= 30:
		_play("countdown_tick")
	elif shown >= 1 and shown <= 10:
		_play("countdown_final10")


func _type_keypad_digit(digit: int) -> void:
	var before: int = keypad.entry.length()
	keypad.type_digit(digit)
	if keypad.entry.length() > before:
		_play("keypad_digit")


func _backspace_keypad() -> void:
	var before: int = keypad.entry.length()
	keypad.backspace()
	if keypad.entry.length() != before:
		_play("keypad_clear")


func _on_keypad_close_pressed() -> void:
	if keypad_open:
		_play("keypad_close")
	close_keypad()


func _on_play_again() -> void:
	if not script_run and (phase == Phase.RUN_COMPLETE or phase == Phase.BUSTED):
		start_drive_off()
		return
	start_new_run()
	_play("ui_click")


func _connect_shop_audio() -> void:
	var buttons: Array = [van_shop.smoke_button, van_shop.emp_button, van_shop.reroll_button, van_shop.next_button]
	for card in van_shop.cards:
		buttons.append(card["buy"])
	for button in buttons:
		if button == null:
			continue
		button.mouse_entered.connect(_on_shop_hover.bind(button))
		button.gui_input.connect(_on_shop_button_input.bind(button))
	for card in van_shop.cards:
		card["panel"].gui_input.connect(_on_shop_card_input.bind(card))


func _on_shop_hover(button: Button) -> void:
	if button.disabled or hover_cooldown > 0.0:
		return
	hover_cooldown = 0.1
	_play("ui_hover")


func _on_shop_button_input(event: InputEvent, button: Button) -> void:
	if not button.disabled:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_play("denied")


func _on_shop_card_input(event: InputEvent, card: Dictionary) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if card["buy"].disabled:
			_play("denied")


func _tick_polish_audio(delta: float) -> void:
	if trespass_cooldown > 0.0:
		trespass_cooldown = maxf(0.0, trespass_cooldown - delta)
	if camera_servo_cooldown > 0.0:
		camera_servo_cooldown = maxf(0.0, camera_servo_cooldown - delta)
	var trespassing := is_trespassing()
	if trespassing and not was_trespassing and trespass_cooldown <= 0.0:
		_play("trespass_warning")
		trespass_cooldown = 1.0
	was_trespassing = trespassing


func _tick_cameras(delta: float) -> void:
	var rebooted := false
	var nearest: Node2D = null
	var nearest_dist := 250.0
	for camera in cameras:
		var was_disabled: bool = camera.disabled_left > 0.0
		var was_paused: bool = camera.pause_left > 0.0
		camera.tick_camera(delta)
		if was_disabled and camera.disabled_left <= 0.0 and not camera.breaker_off:
			rebooted = true
		if camera.is_disabled() or camera.breaker_off:
			continue
		var started_sweep: bool = was_paused and camera.pause_left <= 0.0
		if not started_sweep:
			continue
		var dist: float = player.global_position.distance_to(camera.global_position)
		if dist <= nearest_dist:
			nearest = camera
			nearest_dist = dist
	if rebooted:
		_play("camera_reboot")
	if nearest != null and camera_servo_cooldown <= 0.0:
		_play("camera_servo")
		camera_servo_cooldown = 1.5


func _update_guard_suspicion(delta: float) -> void:
	if phase == Phase.ALARM or alarm_started:
		for guard in guards:
			if guard.suspicious:
				guard.clear_suspicion()
		return
	if not is_detection_allowed():
		for guard in guards:
			guard.saw_player = false
			guard.sight_time = 0.0
		return
	var suspicious_count := 0
	for guard in guards:
		if guard.suspicious:
			suspicious_count += 1
	for guard in guards:
		var sees: bool = guard.can_see(player)
		if sees:
			guard.sight_time += delta
			guard.saw_player = true
			guard.last_seen = player.global_position
			if guard.suspicious:
				guard.update_last_seen(player.global_position)
			continue
		if guard.saw_player:
			var glimpsed: bool = guard.sight_time >= 0.4
			guard.saw_player = false
			guard.sight_time = 0.0
			if not glimpsed or player.detection >= 1.0 or alarm_started:
				continue
			if guard.investigating and not guard.suspicious:
				continue
			if guard.suspicion_cooldown > 0.0 or guard.suspicious:
				continue
			if suspicious_count >= 2:
				continue
			guard.begin_suspicion(guard.last_seen)
			suspicious_count += 1
			_play("guard_investigate")


func _exit_tree() -> void:
	if audio:
		audio.shutdown()
