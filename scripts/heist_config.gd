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
const DETECT_DRAIN_TIME := 1.5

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
