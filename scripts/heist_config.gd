class_name HeistConfig
extends Object

## Every tunable number for the H1 heist slice lives here.

# Screen and map
const WINDOW_WIDTH := 1280
const WINDOW_HEIGHT := 720
const WALL_THICKNESS := 16.0
const INTERIOR_WALL_THICKNESS := 14.0
const DOOR_WIDTH := 64.0

const BLDG_LEFT := 180.0
const BLDG_TOP := 70.0
const BLDG_RIGHT := 1100.0
const BLDG_BOTTOM := 580.0
const SPLIT_X1 := 500.0
const SPLIT_X2 := 780.0
const SPLIT_Y1 := 270.0
const SPLIT_Y2 := 460.0
const ENTRANCE_LEFT := 608.0
const ENTRANCE_RIGHT := 672.0

# Player
const PLAYER_SPEED := 220.0
const SNEAK_SPEED := 120.0
const PLAYER_RADIUS := 12.0
const CRACK_RANGE := 40.0
const PLAYER_SPAWN := Vector2(400.0, 515.0)

# Guards
const GUARD_COUNT := 3
const GUARD_SPEED := 90.0
const GUARD_ALARM_SPEED_MULT := 1.3
const GUARD_ALARM_SPEED := 117.0
const GUARD_WAYPOINT_PAUSE := 0.6
const GUARD_WATCH_PAUSE := 2.5
const GUARD_RADIUS := 11.0
const VISION_CONE_DEGREES := 70.0
const VISION_CONE_LENGTH := 260.0
const DETECT_FILL_NORMAL := 1.2
const DETECT_FILL_SNEAK := 2.4
const DETECT_DRAIN := 1.5

# Bag and cracking
const BAG_CAPACITY := 4
const BAG_FULL_LABEL_TIME := 1.0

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

const WIRED_CASH := 2500
const WIRED_SLOTS := 2
const WIRED_HOLD := 2.5

# Alarm and countdown
const COUNTDOWN_SECONDS := 180.0
const COUNTDOWN_PULSE_AT := 30.0
const ALARM_BANNER_TIME := 1.5

# Van
const VAN_ZONE := Rect2(592.0, 620.0, 96.0, 64.0)
const VAN_MIN_CASH := 1

# Layout positions used by the map, clues, and tests
const WIRED_SAFE_POS := Vector2(640.0, 175.0)
const JUNCTION_BOX_POS := Vector2(545.0, 118.0)
const HIGH_TIER_WATCH_POS := Vector2(340.0, 165.0)
const HIGH_TIER_GOLD_POS := Vector2(340.0, 355.0)
const GOLD_DUST_POS := Vector2(340.0, 398.0)
const WATCH_POST_POS := Vector2(340.0, 210.0)
const DECOY_A_POS := Vector2(940.0, 165.0)
const DECOY_B_POS := Vector2(640.0, 355.0)
const DRAWER_A_POS := Vector2(940.0, 230.0)
const DRAWER_B_POS := Vector2(250.0, 400.0)
const DRAWER_C_POS := Vector2(940.0, 400.0)

# Colors
const COLOR_OUTSIDE := Color(0.28, 0.34, 0.32)
const COLOR_FLOOR := Color(0.72, 0.78, 0.84)
const COLOR_WALL := Color(0.08, 0.12, 0.22)
const COLOR_WALL_EDGE := Color(0.04, 0.06, 0.12)
const COLOR_PLAYER := Color(0.18, 0.90, 0.86)
const COLOR_GUARD := Color(0.55, 0.08, 0.10)
const COLOR_CONE_YELLOW := Color(1.0, 0.92, 0.20, 0.28)
const COLOR_CONE_ORANGE := Color(1.0, 0.55, 0.10, 0.34)
const COLOR_CONE_RED := Color(0.95, 0.12, 0.12, 0.40)
const COLOR_DRAWER := Color(0.55, 0.35, 0.18)
const COLOR_DRAWER_OPEN := Color(0.32, 0.20, 0.10)
const COLOR_SAFE := Color(0.55, 0.58, 0.62)
const COLOR_SAFE_OPEN := Color(0.32, 0.34, 0.38)
const COLOR_VAN := Color(0.22, 0.70, 0.32)
const COLOR_VAN_ZONE := Color(0.30, 0.85, 0.40, 0.90)
const COLOR_CABLE := Color(0.95, 0.82, 0.12)
const COLOR_CABLE_DASH := Color(0.08, 0.08, 0.08)
const COLOR_GOLD := Color(0.95, 0.78, 0.18)
const COLOR_SCUFF := Color(0.22, 0.20, 0.18)
const COLOR_ALARM_TINT := Color(1.0, 0.72, 0.72)
