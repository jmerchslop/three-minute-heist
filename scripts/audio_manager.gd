extends Node

## Plays heist sound effects and building ambience. Gameplay never depends on audio.

const POOL_SIZE := 12
const HISTORY_LIMIT := 100
const LOOP_CUES := [
	"amb_corner_bank",
	"amb_art_gallery",
	"amb_vault_hq",
	"amb_alarm_siren",
	"crack_drawer_loop",
	"crack_safe_loop",
]
const POLISH_LOOP_CUES := [
	"detect_loop",
	"shortcut_hold_loop",
]
const FOOTSTEP_CUES := [
	"step_walk_1", "step_walk_2", "step_walk_3",
	"step_sneak_1", "step_sneak_2", "step_sneak_3",
	"step_marble_1", "step_marble_2", "step_marble_3",
	"step_hardwood_1", "step_hardwood_2", "step_hardwood_3",
	"step_deck_1", "step_deck_2", "step_deck_3",
	"step_overload_1", "step_overload_2",
]

const STREAMS := {
	"amb_alarm_siren": preload("res://audio/ambience/amb_alarm_siren.ogg"),
	"amb_art_gallery": preload("res://audio/ambience/amb_art_gallery.ogg"),
	"amb_corner_bank": preload("res://audio/ambience/amb_corner_bank.ogg"),
	"amb_vault_hq": preload("res://audio/ambience/amb_vault_hq.ogg"),
	"alarm_start": preload("res://audio/sfx/alarm_start.ogg"),
	"bag_full": preload("res://audio/sfx/bag_full.ogg"),
	"breaker_flip": preload("res://audio/sfx/breaker_flip.ogg"),
	"camera_disabled": preload("res://audio/sfx/camera_disabled.ogg"),
	"caught": preload("res://audio/sfx/caught.ogg"),
	"clue_found": preload("res://audio/sfx/clue_found.ogg"),
	"code_clue_read": preload("res://audio/sfx/code_clue_read.ogg"),
	"countdown_paused": preload("res://audio/sfx/countdown_paused.ogg"),
	"countdown_tick": preload("res://audio/sfx/countdown_tick.ogg"),
	"crack_drawer_loop": preload("res://audio/sfx/crack_drawer_loop.ogg"),
	"crack_safe_loop": preload("res://audio/sfx/crack_safe_loop.ogg"),
	"denied": preload("res://audio/sfx/denied.ogg"),
	"detect_start": preload("res://audio/sfx/detect_start.ogg"),
	"drawer_open": preload("res://audio/sfx/drawer_open.ogg"),
	"emp_pulse": preload("res://audio/sfx/emp_pulse.ogg"),
	"go_criminal": preload("res://audio/sfx/go_criminal.ogg"),
	"greed_drop": preload("res://audio/sfx/greed_drop.ogg"),
	"greed_overload": preload("res://audio/sfx/greed_overload.ogg"),
	"greed_pickup": preload("res://audio/sfx/greed_pickup.ogg"),
	"keypad_digit": preload("res://audio/sfx/keypad_digit.ogg"),
	"keypad_open": preload("res://audio/sfx/keypad_open.ogg"),
	"keypad_wrong": preload("res://audio/sfx/keypad_wrong.ogg"),
	"latch_open": preload("res://audio/sfx/latch_open.ogg"),
	"loot_cash": preload("res://audio/sfx/loot_cash.ogg"),
	"main_safe_open": preload("res://audio/sfx/main_safe_open.ogg"),
	"safe_open": preload("res://audio/sfx/safe_open.ogg"),
	"shop_buy": preload("res://audio/sfx/shop_buy.ogg"),
	"shop_next_heist": preload("res://audio/sfx/shop_next_heist.ogg"),
	"shop_reroll": preload("res://audio/sfx/shop_reroll.ogg"),
	"smoke_throw": preload("res://audio/sfx/smoke_throw.ogg"),
	"spotted_alarm": preload("res://audio/sfx/spotted_alarm.ogg"),
	"stairs_down": preload("res://audio/sfx/stairs_down.ogg"),
	"stairs_up": preload("res://audio/sfx/stairs_up.ogg"),
	"step_sneak_1": preload("res://audio/sfx/step_sneak_1.ogg"),
	"step_sneak_2": preload("res://audio/sfx/step_sneak_2.ogg"),
	"step_sneak_3": preload("res://audio/sfx/step_sneak_3.ogg"),
	"step_walk_1": preload("res://audio/sfx/step_walk_1.ogg"),
	"step_walk_2": preload("res://audio/sfx/step_walk_2.ogg"),
	"step_walk_3": preload("res://audio/sfx/step_walk_3.ogg"),
	"time_up": preload("res://audio/sfx/time_up.ogg"),
	"ui_click": preload("res://audio/sfx/ui_click.ogg"),
	"van_escape": preload("res://audio/sfx/van_escape.ogg"),
	"vault_open": preload("res://audio/sfx/vault_open.ogg"),
	"vault_ping": preload("res://audio/sfx/vault_ping.ogg"),
	"vent_crawl": preload("res://audio/sfx/vent_crawl.ogg"),
	"camera_reboot": preload("res://audio/sfx/camera_reboot.ogg"),
	"camera_servo": preload("res://audio/sfx/camera_servo.ogg"),
	"countdown_final10": preload("res://audio/sfx/countdown_final10.ogg"),
	"countdown_resume": preload("res://audio/sfx/countdown_resume.ogg"),
	"crack_cancel": preload("res://audio/sfx/crack_cancel.ogg"),
	"criminal_charge": preload("res://audio/sfx/criminal_charge.ogg"),
	"detect_loop": preload("res://audio/sfx/detect_loop.ogg"),
	"detect_lost": preload("res://audio/sfx/detect_lost.ogg"),
	"floor_arrive": preload("res://audio/sfx/floor_arrive.ogg"),
	"gadget_empty": preload("res://audio/sfx/gadget_empty.ogg"),
	"guard_investigate": preload("res://audio/sfx/guard_investigate.ogg"),
	"keypad_clear": preload("res://audio/sfx/keypad_clear.ogg"),
	"keypad_close": preload("res://audio/sfx/keypad_close.ogg"),
	"keypad_enter": preload("res://audio/sfx/keypad_enter.ogg"),
	"keypad_short": preload("res://audio/sfx/keypad_short.ogg"),
	"pause_close": preload("res://audio/sfx/pause_close.ogg"),
	"pause_open": preload("res://audio/sfx/pause_open.ogg"),
	"restart": preload("res://audio/sfx/restart.ogg"),
	"shortcut_hold_loop": preload("res://audio/sfx/shortcut_hold_loop.ogg"),
	"step_deck_1": preload("res://audio/sfx/step_deck_1.ogg"),
	"step_deck_2": preload("res://audio/sfx/step_deck_2.ogg"),
	"step_deck_3": preload("res://audio/sfx/step_deck_3.ogg"),
	"step_hardwood_1": preload("res://audio/sfx/step_hardwood_1.ogg"),
	"step_hardwood_2": preload("res://audio/sfx/step_hardwood_2.ogg"),
	"step_hardwood_3": preload("res://audio/sfx/step_hardwood_3.ogg"),
	"step_marble_1": preload("res://audio/sfx/step_marble_1.ogg"),
	"step_marble_2": preload("res://audio/sfx/step_marble_2.ogg"),
	"step_marble_3": preload("res://audio/sfx/step_marble_3.ogg"),
	"step_overload_1": preload("res://audio/sfx/step_overload_1.ogg"),
	"step_overload_2": preload("res://audio/sfx/step_overload_2.ogg"),
	"trespass_warning": preload("res://audio/sfx/trespass_warning.ogg"),
	"ui_hover": preload("res://audio/sfx/ui_hover.ogg"),
	"vault_loot": preload("res://audio/sfx/vault_loot.ogg"),
}

var history: Array[String] = []
var pool: Array[AudioStreamPlayer] = []
var pool_cue: Array[String] = []
var pool_age: Array[int] = []
var age_counter: int = 0
var ambience_player: AudioStreamPlayer
var siren_player: AudioStreamPlayer
var crack_player: AudioStreamPlayer
var charge_player: AudioStreamPlayer
var detect_player: AudioStreamPlayer
var shortcut_player: AudioStreamPlayer
var pause_player: AudioStreamPlayer
var ambience_cue: String = ""
var crack_cue: String = ""
var overload_step: int = 0
var frame_cues: Dictionary = {}
var frame_id: int = -1
var delayed: Array = []
var fade_left: float = 0.0
var fade_time: float = 0.0
var fade_from: float = 0.0
var fade_to: float = 0.0
var walk_step: int = 0
var sneak_step: int = 0
var audio_paused: bool = false


func _ready() -> void:
	_setup_buses()
	_prepare_streams()
	for i in POOL_SIZE:
		var player := _make_player("SFX")
		pool.append(player)
		pool_cue.append("")
		pool_age.append(0)
	ambience_player = _make_player("Ambience")
	siren_player = _make_player("Ambience")
	crack_player = _make_player("SFX")
	charge_player = _make_player("SFX")
	detect_player = _make_player("SFX")
	shortcut_player = _make_player("SFX")
	pause_player = _make_player("SFX")
	_set_looping(detect_player, "detect_loop")
	_set_looping(shortcut_player, "shortcut_hold_loop")


func play(cue: String, volume_db: float = 0.0) -> void:
	if not STREAMS.has(cue):
		return
	var frame := Engine.get_physics_frames()
	if frame != frame_id:
		frame_id = frame
		frame_cues.clear()
	if frame_cues.has(cue):
		return
	frame_cues[cue] = true
	_remember(cue)
	var player := _claim_player(cue)
	player.stream = STREAMS[cue]
	player.volume_db = volume_db
	player.pitch_scale = 1.0
	player.stream_paused = audio_paused
	player.play()


func play_delayed(cue: String, delay: float, volume_db: float = 0.0) -> void:
	delayed.append({"cue": cue, "left": delay, "db": volume_db})


func play_footstep(sneaking: bool, job_number: int = 1, overloaded: bool = false) -> void:
	if sneaking:
		play("step_sneak_%d" % (sneak_step + 1))
		sneak_step = (sneak_step + 1) % 3
		return
	if overloaded:
		play("step_overload_%d" % (overload_step + 1))
		overload_step = (overload_step + 1) % 2
		return
	var prefix := "step_marble_"
	if job_number == 2:
		prefix = "step_hardwood_"
	elif job_number == 3:
		prefix = "step_deck_"
	play("%s%d" % [prefix, walk_step + 1])
	walk_step = (walk_step + 1) % 3


func play_unpaused(cue: String) -> void:
	if not STREAMS.has(cue):
		return
	_remember(cue)
	pause_player.stream = STREAMS[cue]
	pause_player.volume_db = 0.0
	pause_player.pitch_scale = 1.0
	pause_player.stream_paused = false
	pause_player.play()


func start_charge() -> void:
	if charge_player.playing:
		return
	charge_player.stream = STREAMS["criminal_charge"]
	charge_player.volume_db = 0.0
	charge_player.pitch_scale = 1.0
	charge_player.stream_paused = false
	charge_player.play()
	_remember("criminal_charge")


func stop_charge() -> void:
	charge_player.stop()


func start_detect_loop() -> void:
	if detect_player.playing:
		return
	detect_player.volume_db = -6.0
	detect_player.pitch_scale = 1.0
	detect_player.play()
	_remember("detect_loop")


func stop_detect_loop() -> void:
	detect_player.stop()


func start_shortcut_loop() -> void:
	if shortcut_player.playing:
		return
	shortcut_player.volume_db = 0.0
	shortcut_player.pitch_scale = 1.0
	shortcut_player.play()
	_remember("shortcut_hold_loop")


func stop_shortcut_loop() -> void:
	shortcut_player.stop()


func stop_polish_loops() -> void:
	stop_charge()
	stop_detect_loop()
	stop_shortcut_loop()


func start_ambience(cue: String) -> void:
	if ambience_cue == cue and ambience_player.playing:
		return
	ambience_cue = cue
	ambience_player.stream = STREAMS[cue]
	ambience_player.volume_db = -40.0
	ambience_player.pitch_scale = 1.0
	ambience_player.play()
	_start_fade(0.5, -40.0, 0.0)


func fade_out_ambience(seconds: float = 0.3) -> void:
	if ambience_player.playing:
		_start_fade(seconds, ambience_player.volume_db, -40.0)


func start_siren() -> void:
	if siren_player.playing and siren_player.stream == STREAMS["amb_alarm_siren"]:
		return
	siren_player.stream = STREAMS["amb_alarm_siren"]
	siren_player.volume_db = 0.0
	siren_player.pitch_scale = 1.0
	siren_player.play()
	_remember("amb_alarm_siren")


func stop_siren() -> void:
	siren_player.stop()


func start_crack(cue: String) -> void:
	if crack_cue == cue and crack_player.playing:
		return
	crack_cue = cue
	crack_player.stream = STREAMS[cue]
	crack_player.volume_db = 0.0
	crack_player.pitch_scale = 1.0
	crack_player.play()


func stop_crack() -> void:
	crack_player.stop()
	crack_cue = ""


func set_audio_paused(paused: bool) -> void:
	audio_paused = paused
	for player in pool:
		player.stream_paused = paused
	ambience_player.stream_paused = paused
	siren_player.stream_paused = paused
	detect_player.stream_paused = paused
	shortcut_player.stream_paused = paused
	charge_player.stream_paused = paused
	pause_player.stream_paused = false
	if paused:
		stop_crack()
		stop_charge()
		stop_shortcut_loop()
	else:
		crack_player.stream_paused = false


func stop_all() -> void:
	delayed.clear()
	fade_left = 0.0
	ambience_cue = ""
	stop_crack()
	stop_siren()
	stop_polish_loops()
	ambience_player.stop()
	pause_player.stop()
	for player in pool:
		player.stop()
	walk_step = 0
	sneak_step = 0
	overload_step = 0
	frame_cues.clear()


func tick(delta: float) -> void:
	if audio_paused:
		return
	var remain: Array = []
	for item in delayed:
		item["left"] = float(item["left"]) - delta
		if float(item["left"]) <= 0.0:
			play(str(item["cue"]), float(item["db"]))
		else:
			remain.append(item)
	delayed = remain
	if fade_left > 0.0:
		fade_left = maxf(0.0, fade_left - delta)
		var t := 1.0 if fade_time <= 0.0 else 1.0 - (fade_left / fade_time)
		ambience_player.volume_db = lerpf(fade_from, fade_to, t)
		if fade_left <= 0.0 and fade_to <= -39.0:
			ambience_player.stop()
			ambience_cue = ""


func heard(cue: String) -> bool:
	return history.has(cue)


func count_cue(cue: String) -> int:
	var total := 0
	for item in history:
		if item == cue:
			total += 1
	return total


func shutdown() -> void:
	stop_all()
	for player in pool:
		player.stop()
		player.stream = null
	if ambience_player:
		ambience_player.stop()
		ambience_player.stream = null
	if siren_player:
		siren_player.stop()
		siren_player.stream = null
	if crack_player:
		crack_player.stop()
		crack_player.stream = null
	for extra in [charge_player, detect_player, shortcut_player, pause_player]:
		if extra:
			extra.stop()
			extra.stream = null
	OS.delay_msec(50)


func _exit_tree() -> void:
	shutdown()


func all_players() -> Array[AudioStreamPlayer]:
	var players: Array[AudioStreamPlayer] = []
	players.append_array(pool)
	players.append(ambience_player)
	players.append(siren_player)
	players.append(crack_player)
	players.append(charge_player)
	players.append(detect_player)
	players.append(shortcut_player)
	players.append(pause_player)
	return players


func _setup_buses() -> void:
	for bus_name in ["Music", "Ambience", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus_name), 0.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), -3.0)
	var master := AudioServer.get_bus_index("Master")
	var has_limiter := false
	for i in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master, i) is AudioEffectHardLimiter:
			has_limiter = true
	if not has_limiter:
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(master, limiter)


func _prepare_streams() -> void:
	for cue in STREAMS.keys():
		var stream: AudioStream = STREAMS[cue]
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = LOOP_CUES.has(cue)


func _set_looping(player: AudioStreamPlayer, cue: String) -> void:
	var stream: AudioStream = STREAMS[cue].duplicate()
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	player.stream = stream


func _make_player(bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	player.pitch_scale = 1.0
	add_child(player)
	return player


func _claim_player(cue: String) -> AudioStreamPlayer:
	for i in pool.size():
		if not pool[i].playing:
			_mark_used(i, cue)
			return pool[i]
	var pick := 0
	var best_age := pool_age[0]
	var found_step := false
	for i in pool.size():
		var is_step := FOOTSTEP_CUES.has(pool_cue[i])
		if is_step and (not found_step or pool_age[i] < best_age):
			pick = i
			best_age = pool_age[i]
			found_step = true
		elif not found_step and pool_age[i] < best_age:
			pick = i
			best_age = pool_age[i]
	pool[pick].stop()
	_mark_used(pick, cue)
	return pool[pick]


func _mark_used(index: int, cue: String) -> void:
	age_counter += 1
	pool_age[index] = age_counter
	pool_cue[index] = cue


func _remember(cue: String) -> void:
	history.append(cue)
	if history.size() > HISTORY_LIMIT:
		history.pop_front()


func _start_fade(seconds: float, from_db: float, to_db: float) -> void:
	fade_time = seconds
	fade_left = seconds
	fade_from = from_db
	fade_to = to_db
