class_name HeistConfig
extends RefCounted

## Every tunable number for the H1 heist slice lives here.

# Screen
const VIEW_WIDTH := 1280.0
const VIEW_HEIGHT := 720.0

# Player
const PLAYER_SPEED := 220.0
const SNEAK_SPEED := 120.0
const PLAYER_RADIUS := 12.0
const CRACK_RANGE := 40.0
const PLAYER_SPAWN := Vector2(640.0, 545.0)

# Guards
const GUARD_COUNT := 3
const GUARD_SPEED := 90.0
const GUARD_ALARM_SPEED_MULT := 1.3
const GUARD_ALARM_SPEED := 117.0
const GUARD_WAYPOINT_PAUSE := 0.6
const GUARD_WATCH_PAUSE := 2.5
const GUARD_RADIUS := 12.0
const VISION_CONE_DEGREES := 70.0
const VISION_CONE_LENGTH := 260.0
const DETECT_FILL_TIME := 1.2
const DETECT_FILL_TIME_SNEAK := 2.4
const DETECT_DRAIN_DELAY := 1.0
const DETECT_DRAIN_TIME := 6.0

# Bag and loot
const BAG_CAPACITY := 4
const BAG_FULL_TIME := 1.0

const DRAWER_COUNT := 3
const DRAWER_CASH := 200
const DRAWER_SLOTS := 1
const DRAWER_HOLD := 0.6

const DECOY_COUNT := 2
const DECOY_CASH := 150
const DECOY_SLOTS := 1
const DECOY_HOLD := 1.0

const HIGH_TIER_COUNT := 2
const HIGH_TIER_CASH := 1200
const HIGH_TIER_SLOTS := 1
const HIGH_TIER_HOLD := 1.5

const MAIN_SAFE_COUNT := 1
const MAIN_SAFE_CASH := 2500
const MAIN_SAFE_SLOTS := 2
const MAIN_SAFE_HOLD := 2.5

# Alarm and countdown
const COUNTDOWN_START := 180.0
const COUNTDOWN_RED_AT := 30.0
const ALARM_BANNER_TIME := 1.5

# Van
const VAN_ZONE_SIZE := Vector2(96.0, 64.0)
const VAN_ZONE_RECT := Rect2(592.0, 636.0, 96.0, 64.0)
const VAN_CENTER := Vector2(640.0, 668.0)

# Map
const WALL_THICKNESS := 16.0
const BUILDING_LEFT := 40.0
const BUILDING_TOP := 48.0
const BUILDING_RIGHT := 1240.0
const BUILDING_BOTTOM := 600.0
const DOOR_WIDTH := 72.0

# Containers
const MAIN_SAFE_POS := Vector2(180.0, 130.0)
const HIGH_TIER_WATCH_POS := Vector2(640.0, 120.0)
const HIGH_TIER_DUST_POS := Vector2(1040.0, 300.0)
const DECOY_POS_A := Vector2(1040.0, 130.0)
const DECOY_POS_B := Vector2(200.0, 500.0)
const DRAWER_POS_A := Vector2(160.0, 330.0)
const DRAWER_POS_B := Vector2(520.0, 330.0)
const DRAWER_POS_C := Vector2(1000.0, 520.0)

# Clues
const JUNCTION_BOX_POS := Vector2(120.0, 300.0)
const CABLE_PATH: Array[Vector2] = [
	Vector2(120.0, 300.0),
	Vector2(240.0, 300.0),
	Vector2(240.0, 200.0),
	Vector2(180.0, 200.0),
	Vector2(180.0, 130.0),
]
const GOLD_DUST_POS := Vector2(1040.0, 348.0)
const WATCH_WAYPOINT := Vector2(640.0, 176.0)
const CLUE_NEAR_DISTANCE := 56.0

# Guard patrols. Watch-post guard is index 1.
const GUARD_PATROLS: Array = [
	[
		{"pos": Vector2(180.0, 200.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(360.0, 200.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(240.0, 250.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(180.0, 340.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(360.0, 340.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(240.0, 250.0), "pause": 0.6, "watch": false},
	],
	[
		{"pos": Vector2(540.0, 180.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(640.0, 176.0), "pause": 2.5, "watch": true},
		{"pos": Vector2(740.0, 180.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(640.0, 250.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(740.0, 340.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(540.0, 340.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(640.0, 250.0), "pause": 0.6, "watch": false},
	],
	[
		{"pos": Vector2(1000.0, 190.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1140.0, 190.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1040.0, 250.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1140.0, 340.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1040.0, 450.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1000.0, 520.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(760.0, 530.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(900.0, 450.0), "pause": 0.6, "watch": false},
	],
]

const WATCH_GUARD_INDEX := 1
const WATCH_SAFE_POS := HIGH_TIER_WATCH_POS

# Colors
const COLOR_FLOOR := Color(0.72, 0.78, 0.84)
const COLOR_OUTSIDE := Color(0.28, 0.34, 0.40)
const COLOR_WALL := Color(0.08, 0.14, 0.28)
const COLOR_WALL_OUTLINE := Color(0.04, 0.07, 0.16)
const COLOR_PLAYER := Color(0.20, 0.88, 0.84)
const COLOR_GUARD := Color(0.45, 0.08, 0.10)
const COLOR_CONE_YELLOW := Color(1.0, 0.92, 0.20, 0.28)
const COLOR_CONE_ORANGE := Color(1.0, 0.55, 0.12, 0.34)
const COLOR_CONE_RED := Color(0.95, 0.15, 0.12, 0.40)
const COLOR_DRAWER := Color(0.55, 0.34, 0.18)
const COLOR_SAFE := Color(0.55, 0.58, 0.62)
const COLOR_SAFE_OPEN := Color(0.32, 0.34, 0.38)
const COLOR_DRAWER_OPEN := Color(0.32, 0.20, 0.10)
const COLOR_VAN := Color(0.22, 0.72, 0.32)
const COLOR_VAN_ZONE := Color(0.30, 0.90, 0.40, 0.85)
const COLOR_CABLE := Color(0.95, 0.82, 0.12)
const COLOR_CABLE_DASH := Color(0.08, 0.08, 0.08)
const COLOR_GOLD := Color(0.92, 0.76, 0.18)
const COLOR_SCUFF := Color(0.22, 0.20, 0.18)
const COLOR_JUNCTION := Color(0.25, 0.25, 0.28)

# Run and jobs
const JOB_COUNT := 3
const ESCAPE_BANNER_TIME := 1.5
const REROLL_COST := 500
const SHOP_OFFER_COUNT := 3
const PAYOUT_ROUND_TO := 10

const JOBS: Array = [
	{},
	{
		"name": "CORNER BANK",
		"guards": 3,
		"patrol_speed": 90.0,
		"payout": 1.0,
		"preview": "3 guards - standard patrols - loot pays 1.0x",
		"layout": "corner_bank",
		"cameras": 1,
	},
	{
		"name": "ART GALLERY",
		"guards": 4,
		"patrol_speed": 100.0,
		"payout": 1.25,
		"preview": "4 guards - faster patrols - loot pays 1.25x",
		"layout": "art_gallery",
		"cameras": 2,
	},
	{
		"name": "VAULT HQ",
		"guards": 5,
		"patrol_speed": 110.0,
		"payout": 1.5,
		"preview": "5 guards - fastest patrols - loot pays 1.5x",
		"layout": "vault_hq",
		"cameras": 3,
	},
]

# Extra guards for Jobs 2 and 3. They stay off the player start and doorways.
const EXTRA_GUARD_PATROLS: Array = [
	[
		{"pos": Vector2(160.0, 470.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(320.0, 470.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(320.0, 530.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(160.0, 530.0), "pause": 0.6, "watch": false},
	],
	[
		{"pos": Vector2(960.0, 150.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1140.0, 150.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(1140.0, 200.0), "pause": 0.6, "watch": false},
		{"pos": Vector2(960.0, 200.0), "pause": 0.6, "watch": false},
	],
]

# Upgrades
const UPGRADE_BIGGER_DUFFEL := "bigger_duffel"
const UPGRADE_SOFT_SOLES := "soft_soles"
const UPGRADE_LOCKPICK_RIG := "lockpick_rig"
const UPGRADE_ADRENALINE := "adrenaline_rush"
const UPGRADE_SIGNAL_JAMMER := "signal_jammer"
const UPGRADE_BLUEPRINT_LENS := "blueprint_lens"
const UPGRADE_PRO_DUFFEL := "pro_duffel"

const UPGRADE_IDS: Array[String] = [
	UPGRADE_BIGGER_DUFFEL,
	UPGRADE_PRO_DUFFEL,
	UPGRADE_SOFT_SOLES,
	UPGRADE_LOCKPICK_RIG,
	UPGRADE_ADRENALINE,
	UPGRADE_SIGNAL_JAMMER,
	UPGRADE_BLUEPRINT_LENS,
]

const UPGRADE_DEFS := {
	UPGRADE_BIGGER_DUFFEL: {
		"name": "Gym Bag",
		"desc": "Bag capacity 6 slots (+2)",
		"price": 8000,
	},
	UPGRADE_PRO_DUFFEL: {
		"name": "Pro Duffel",
		"desc": "Bag capacity 8 slots (+2)",
		"price": 12000,
	},
	UPGRADE_SOFT_SOLES: {
		"name": "Soft Soles",
		"desc": "Sneak speed +35%. Sneak detection fills 35% slower.",
		"price": 8000,
	},
	UPGRADE_LOCKPICK_RIG: {
		"name": "Lockpick Rig",
		"desc": "All crack times are 40% shorter.",
		"price": 7000,
	},
	UPGRADE_ADRENALINE: {
		"name": "Adrenaline Rush",
		"desc": "During the alarm, move speed +25%.",
		"price": 7000,
	},
	UPGRADE_SIGNAL_JAMMER: {
		"name": "Signal Jammer",
		"desc": "Alarm countdown starts at 210 seconds.",
		"price": 10000,
	},
	UPGRADE_BLUEPRINT_LENS: {
		"name": "Blueprint Lens",
		"desc": "Prep rings mark the real high-value safes.",
		"price": 6000,
	},
}

const BAG_CAPACITY_BONUS := 2
const BAG_TIER_STANDARD := 1
const BAG_TIER_GYM := 2
const BAG_TIER_PRO := 3
const BAG_SLOTS_GYM := 6
const BAG_SLOTS_PRO := 8
const GYM_BAG_PRICE := 8000
const PRO_DUFFEL_PRICE := 12000
const OVERLOAD_SPEED_MULT := 0.65
const GREED_BONUS_RATE := 0.20
const DROP_PICKUP_RANGE := 40.0
const SHORTCUT_RANGE := 40.0
const OVERLOAD_TOAST_TIME := 2.0
const LATCH_HOLD_TIME := 1.0
const BREAKER_HOLD_TIME := 1.0
const VENT_HOLD_TIME := 0.8
const VENT_COOLDOWN := 1.0
const LATCH_TOAST_TIME := 1.5
const CAMERAS_OFF_TOAST_TIME := 2.0
const LATCH_POS := Vector2(500.0, 592.0)
const LATCH_SIZE := Vector2(56.0, 16.0)
const BREAKER_POS := Vector2(100.0, 250.0)
const VENT_A_POS := Vector2(160.0, 200.0)
const VENT_B_POS := Vector2(560.0, 500.0)
const COLOR_OVERLOAD := Color(0.95, 0.78, 0.18)
const COLOR_LATCH_BAR := Color(0.95, 0.48, 0.12)
const COLOR_BREAKER := Color(0.95, 0.84, 0.18)
const COLOR_VENT := Color(0.38, 0.55, 0.72)
const TOAST_SHORTCUT_LATCH := "SHORTCUT: Back-Alley Latch - go criminal, then hold E to open a fast way to the van!"
const TOAST_SHORTCUT_BREAKER := "SABOTAGE: Camera Breaker Box - go criminal, then hold E to shut off every camera!"
const TOAST_SHORTCUT_VENT := "SHORTCUT: Air Vents - go criminal, then hold E on a vent to slip to the other one!"
const TOAST_OVERLOADED := "OVERLOADED! -35% SPEED"
const TOAST_LATCH_OPEN := "LATCH OPEN!"
const TOAST_CAMERAS_OFF := "CAMERAS DISABLED!"
const BADGE_OVERLOADED := "OVERLOADED -35% SPD - [G] DROP"
const PROMPT_GREED := "[HOLD E] GREED CARRY (OVERLOAD)"
const PROMPT_OVERLOADED := "OVERLOADED - DROP WITH [G] FIRST"
const PROMPT_PICKUP := "[E] PICK UP"
const CONTROLS_DROP := " - G Drop Greed"
const SOFT_SOLES_SPEED_MULT := 1.35
const SOFT_SOLES_DETECT_RATE := 0.65
const LOCKPICK_HOLD_MULT := 0.6
const ADRENALINE_SPEED_MULT := 1.25
const JAMMER_COUNTDOWN := 210.0
const LENS_RING_RADIUS := 28.0

const COLOR_LENS_RING := Color(0.92, 0.76, 0.18, 0.45)
const COLOR_SHOP_BG := Color(0.08, 0.10, 0.12, 0.94)
const COLOR_SHOP_TITLE := Color(0.30, 0.90, 0.40)
const COLOR_CARD := Color(0.86, 0.88, 0.90)
const COLOR_CARD_GREY := Color(0.55, 0.57, 0.60)
const COLOR_CARD_SOLD := Color(0.40, 0.42, 0.45)

# Cameras
const CAMERA_CONE_DEGREES := 60.0
const CAMERA_CONE_LENGTH := 240.0
const CAMERA_SWEEP_DEGREES := 45.0
const CAMERA_SWEEP_TIME := 2.0
const CAMERA_END_PAUSE := 0.5
const CAMERA_ALARM_SPEED_MULT := 1.3
const COLOR_CAMERA_CONE := Color(0.25, 0.75, 0.95, 0.28)
const COLOR_CAMERA_DETECT := Color(1.0, 0.92, 0.20, 0.34)
const COLOR_CAMERA_ALARM := Color(0.95, 0.15, 0.12, 0.40)

# Gadgets
const SMOKE_PRICE := 3000
const EMP_PRICE := 3500
const GADGET_MAX_CHARGES := 3
const SMOKE_RADIUS := 110.0
const SMOKE_DURATION := 6.0
const SMOKE_FADE_TIME := 0.5
const SMOKE_FADE_IN_TIME := 0.2
const EMP_RADIUS := 220.0
const EMP_EXPAND_TIME := 0.3
const EMP_DISABLE_TIME := 8.0
const EMP_COUNTDOWN_PAUSE := 10.0

# Casing and Go Criminal
const MASK_HOLD_TIME := 0.8
const GO_CRIMINAL_BANNER_TIME := 1.0
const GO_CRIMINAL_FLASH_TIME := 0.2
const CASING_PROMPT_TIME := 1.5
const CLUE_TOAST_TIME := 3.0
const CLUE_CABLE_RANGE := 80.0
const CLUE_DUST_RANGE := 80.0
const CLUE_CAMERA_RANGE := 80.0
const CLUE_WATCH_RANGE := 220.0
const CASH_POPUP_RISE := 40.0
const CASH_POPUP_TIME := 1.0
const CONE_CALM_ALPHA := 0.5
const COLOR_PLAYER_CASING := Color(0.42, 0.52, 0.64)
const COLOR_PLAYER_CASING_OUTLINE := Color(0.82, 0.88, 0.94)
const COLOR_RESTRICTED_FILL := Color(0.75, 0.12, 0.12, 0.16)
const COLOR_RESTRICTED_HATCH := Color(0.70, 0.10, 0.10, 0.28)
const COLOR_RESTRICTED_EDGE := Color(0.85, 0.12, 0.12, 0.9)
const BANNER_CASING := "CASING - SCOUT CLUES - HOLD [SPACE] TO GO CRIMINAL"
const BANNER_MASKED := "CRIMINAL - CRACK SAFES - AVOID CONES"
const CONTROLS_CASING := "WASD Move - Shift Sneak - Hold SPACE Go Criminal - E Stairs"
const CONTROLS_HEIST := "WASD Move - Shift Sneak - Hold E Crack - 1 Smoke - 2 EMP - E Van - E Stairs"

# Blueprint fog of war
const VISION_RADIUS := 270.0
const VISION_RAY_STEP_DEG := 5.0
const MAX_POLY_POINTS := 512
const VISION_ANGLE_EPSILON := 0.004
const FOG_EDGE_FADE := 12.0
const SCOUTED_OPACITY := 0.6
const COLOR_FOG := Color(0.05, 0.10, 0.20, 0.62)
const COLOR_BLUEPRINT_WALL := Color(0.55, 0.70, 0.90)
const COLOR_BLUEPRINT_OUTLINE := Color(0.62, 0.70, 0.80)

# Floors and stairs
const FLOOR_COUNT := 3
const STAIR_ZONE := Vector2(64.0, 64.0)
const STAIR_RANGE := 40.0
const STAIR_FADE_TIME := 0.15
const STAIR_COOLDOWN := 0.5
const STAIR_GRACE := 0.8
const STAIR_LANDING_BUFFER := 90.0
const FLOOR_BANNER_TIME := 1.2
const STAIR_MIN_SEPARATION := 350.0
const STAIR_CLEARANCE := 80.0
const COLOR_STAIR_BASE := Color(0.08, 0.12, 0.22)
const COLOR_STAIR_INK := Color(0.04, 0.05, 0.08)
const COLOR_STAIR_STEP := Color(0.30, 0.70, 0.70)
const COLOR_STAIR_ARROW := Color(0.95, 0.70, 0.25)
const ESCAPE_CALLOUT := "ESCAPE: HEAD DOWN TO FLOOR 1 VAN"

# Grand Vault and code clues
const VAULT_RANGE := 40.0
const CLUE_RANGE := 40.0
const VAULT_DISPLAY := Vector2(70.0, 70.0)
const VAULT_SLOTS := 1
const VAULT_PAYOUTS := [0, 7500, 12000, 18000]
const FLOOR_LOOT_MULT := [1.0, 1.0, 1.5, 2.0]
const VAULT_PING_RADIUS := 220.0
const VAULT_PING_TIME := 0.8
const VAULT_WRONG_CLEAR := 0.6
const VAULT_BANNER_TIME := 3.0
const GUARD_INVESTIGATE_TIME := 3.0
const CLUE_TOAST := "CLUE: The Vault Code Clue reveals the Floor 3 Vault code!"
const VAULT_NOTE_GAP := 8.0
const VAULT_NOTE_SIZE := Vector2(320.0, 112.0)
const HUD_VAULT_FONT := 12
const KEYPAD_NOTE_FONT := 28
const VAULT_DROP_TOAST := "BAG FULL - VAULT LOOT DROPPED"
const COLOR_VAULT_TRIM := Color(0.90, 0.72, 0.25)
const COLOR_CLUE := Color(0.98, 0.76, 0.30)
const COLOR_KEYPAD_NAVY := Color(0.08, 0.12, 0.22)
const COLOR_KEYPAD_BAD := Color(0.90, 0.25, 0.25)

# Pack 3 props and floors
const PROP_LAYER := 16
const PROP_INSET := 2.0
const PROP_DOOR_CLEAR := 24.0
const PROP_STAIR_CLEAR := 48.0
const PROP_CONTAINER_FRONT := 40.0
const PROP_SHORTCUT_CLEAR := 40.0
const PROP_CLUE_CLEAR := 32.0
const PROP_PATROL_CLEAR := 20.0
const PROP_WALK_GAP := 40.0
const PROP_GREY_BRIGHTNESS := 0.80
const PROP_GREY_BANK_BRIGHTNESS := 0.62
const MARBLE_BACKING := Color(0.0, 0.0, 0.0, 0.35)

const FLOOR_GUARDS := [
	[],
	[1, 1, 1],
	[1, 1, 2],
	[1, 2, 2],
]
const FLOOR_CAMERAS := [
	[],
	[0, 0, 1],
	[0, 1, 1],
	[1, 1, 1],
]


static func job_data(job_number: int) -> Dictionary:
	var index := clampi(job_number, 1, JOB_COUNT)
	return JOBS[index]


static func floor_loot_mult(floor_number: int) -> float:
	var index := clampi(floor_number, 1, 3)
	return float(FLOOR_LOOT_MULT[index])


static func round_payout(base_cash: int, multiplier: float) -> int:
	return int(round(float(base_cash) * multiplier / float(PAYOUT_ROUND_TO)) * PAYOUT_ROUND_TO)


static func greed_bonus(payout: int) -> int:
	return int(round(float(payout) * GREED_BONUS_RATE / float(PAYOUT_ROUND_TO)) * PAYOUT_ROUND_TO)


static func patrols_for_job(job_number: int) -> Array:
	return Layouts.for_job(job_number)["patrols"]
