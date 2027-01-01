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
						{"kind": "caption", "text": "Three days of rain.", "delay": 0.35},
						{"kind": "caption", "text": "Rent was already two weeks late.", "delay": 2.2},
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
						{"kind": "speech", "text": "You're out by morning.", "delay": 0.3},
						{"kind": "speech", "text": "I don't carry anyone twice.", "delay": 2.1},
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
						{"kind": "caption", "text": "A steady job would've covered it.", "delay": 0.3},
						{"kind": "caption", "text": "That was never going to happen.", "delay": 2.1},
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
						{"kind": "caption", "text": "Then the burner phone buzzed.", "delay": 0.3},
						{"kind": "sfx", "text": "BZZT BZZT", "delay": 0.7},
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
						{"kind": "speech", "text": "It's Sal. You still drive like you used to?", "delay": 0.3},
						{"kind": "speech", "text": "Corner Bank. Tonight. I'll be in the van.", "delay": 2.3},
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
						{"kind": "caption", "text": "No 9-to-5. No second notice.", "delay": 0.35},
						{"kind": "caption", "text": "One job.", "delay": 2.2},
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
