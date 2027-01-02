class_name CutsceneData
extends RefCounted

## Intro comic pages, panel rects, timing, and text. Easy to edit later.

const PAGE_FADE := 0.4
const END_FADE := 0.4
const SLIDE_TIME := 0.35
const POP_TIME := 0.25
const CAMERA_TIME := 0.8
const TEXT_FADE := 0.2

# Sketchbook brief rectangles on the 1280x720 page.
const INTRO_DIR := "res://assets/sprites/intro/"

const PANEL_LAYERS := {
	1: ["intro_p1_bg", "intro_p1_mid", "intro_p1_lamp_glow", "intro_p1_fg"],
	2: ["intro_p2_bg", "intro_p2_notice", "intro_p2_mid", "intro_p2_fg"],
	3: ["intro_p3_bg", "intro_p3_mid", "intro_p3_fg"],
	4: ["intro_p4_bg", "intro_p4_mid", "intro_p4_phone_lit", "intro_p4_buzz_lines"],
	5: ["intro_p5_bg", "intro_p5_mid", "intro_p5_fg"],
	6: ["intro_p6_bg", "intro_p6_headlights", "intro_p6_mid", "intro_p6_fg"],
}

const ART_FILES := [
	"comic_page_bg", "comic_rain_far", "comic_rain_near",
	"comic_caption_box", "comic_bubble", "comic_bubble_tail", "comic_sfx_burst",
	"intro_p1_bg", "intro_p1_mid", "intro_p1_lamp_glow", "intro_p1_fg",
	"intro_p2_bg", "intro_p2_notice", "intro_p2_mid", "intro_p2_fg",
	"intro_p3_bg", "intro_p3_mid", "intro_p3_fg",
	"intro_p4_bg", "intro_p4_mid", "intro_p4_phone_lit", "intro_p4_buzz_lines",
	"intro_p5_bg", "intro_p5_mid", "intro_p5_fg",
	"intro_p6_bg", "intro_p6_headlights", "intro_p6_mid", "intro_p6_fg",
]

const PANEL_RECTS := {
	1: Rect2(24, 24, 1232, 380),
	2: Rect2(24, 420, 608, 276),
	3: Rect2(648, 420, 608, 276),
	4: Rect2(24, 24, 520, 330),
	5: Rect2(560, 24, 696, 330),
	6: Rect2(24, 370, 1232, 326),
}

const INTRO := {
	"id": "rock_bottom",
	"pages": [
		{
			"panels": [
				{
					"id": 1,
					"enter": "slide_left",
					"hold": 5.0,
					"zoom_from": 1.0,
					"zoom": 1.15,
					"shake": 0.0,
					"texts": [
						{"kind": "caption", "text": "Three days of rain.", "delay": 0.35, "anchor": Vector2(48, 48)},
						{"kind": "caption", "text": "Rent was already two weeks late.", "delay": 2.2, "anchor": Vector2(860, 340)},
					],
				},
				{
					"id": 2,
					"enter": "pop",
					"hold": 4.5,
					"zoom_from": 1.15,
					"zoom": 1.5,
					"shake": 0.0,
					"texts": [
						{"kind": "speech", "text": "You're out by morning.", "delay": 0.3, "anchor": Vector2(48, 450), "speaker": "right"},
						{"kind": "speech", "text": "I don't carry anyone twice.", "delay": 2.1, "anchor": Vector2(48, 530), "speaker": "right"},
					],
				},
				{
					"id": 3,
					"enter": "slide_right",
					"hold": 4.5,
					"zoom_from": 1.5,
					"zoom": 1.5,
					"shake": 0.3,
					"texts": [
						{"kind": "caption", "text": "A steady job would've covered it.", "delay": 0.3, "anchor": Vector2(672, 444)},
						{"kind": "caption", "text": "That was never going to happen.", "delay": 2.1, "anchor": Vector2(860, 630)},
					],
				},
			],
		},
		{
			"panels": [
				{
					"id": 4,
					"enter": "pop",
					"hold": 3.5,
					"zoom_from": 1.0,
					"zoom": 1.5,
					"shake": 0.3,
					"texts": [
						{"kind": "caption", "text": "Then the burner phone buzzed.", "delay": 0.3, "anchor": Vector2(48, 48)},
						{"kind": "sfx", "text": "BZZT BZZT", "delay": 0.7, "anchor": Vector2(150, 150)},
					],
				},
				{
					"id": 5,
					"enter": "slide_right",
					"hold": 5.0,
					"zoom_from": 1.5,
					"zoom": 1.5,
					"shake": 0.0,
					"texts": [
						{"kind": "speech", "text": "It's Sal. You still drive like you used to?", "delay": 0.3, "anchor": Vector2(580, 48), "speaker": "right"},
						{"kind": "speech", "text": "Corner Bank. Tonight. I'll be in the van.", "delay": 2.3, "anchor": Vector2(980, 48), "speaker": "left"},
					],
				},
				{
					"id": 6,
					"enter": "slide_bottom",
					"hold": 4.5,
					"zoom_from": 1.0,
					"zoom": 1.2,
					"shake": 0.0,
					"texts": [
						{"kind": "caption", "text": "No 9-to-5. No second notice.", "delay": 0.35, "anchor": Vector2(48, 394)},
						{"kind": "caption", "text": "One job.", "delay": 2.2, "anchor": Vector2(1080, 630)},
					],
				},
			],
		},
	],
}


static func intro_length() -> float:
	var total := END_FADE
	var pages: Array = INTRO["pages"]
	for p in pages.size():
		if p > 0:
			total += PAGE_FADE
		for panel in pages[p]["panels"]:
			total += float(panel["hold"])
	return total
