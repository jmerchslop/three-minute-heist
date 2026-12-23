extends Node2D

## Floor 3 Grand Vault drawn over the Main Wired Safe art.

var opened: bool = false
var scouted: bool = false
var draw_mode: String = "hidden"
var pulse: float = 0.0


func setup(pos: Vector2) -> void:
	global_position = pos
	opened = false
	scouted = false
	draw_mode = "hidden"
	queue_redraw()


func set_draw_mode(mode: String) -> void:
	draw_mode = mode
	visible = mode != "hidden"
	queue_redraw()


func tick_vault(delta: float) -> void:
	pulse += delta
	if draw_mode != "hidden":
		queue_redraw()


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	var tex := ArtPack.MAIN_SAFE_OPEN if opened else ArtPack.MAIN_SAFE_CLOSED
	ArtPack.draw_centered(self, tex, HeistConfig.VAULT_DISPLAY, 0.0, Color(1, 1, 1, fade))
	var trim := HeistConfig.COLOR_VAULT_TRIM
	trim.a = fade
	draw_rect(Rect2(-38.0, -38.0, 76.0, 76.0), trim, false, 3.0)
	draw_rect(Rect2(-38.0, -38.0, 76.0, 76.0), Color(0.05, 0.04, 0.02, fade), false, 1.0)
	if not opened:
		var badge_a := (0.65 + 0.35 * absf(sin(pulse * 5.0))) * fade
		draw_rect(Rect2(-22.0, -58.0, 44.0, 16.0), Color(0.12, 0.08, 0.02, badge_a))
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(-18.0, -46.0), "VAULT", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.98, 0.84, 0.32, badge_a))
