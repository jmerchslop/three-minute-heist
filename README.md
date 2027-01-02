# 3-Minute Heist

Top-down 2D heist slice built with Godot 4.7.

Sneak through a quiet prep phase, read loot clues, crack safes, then escape to the van before the 3-minute SWAT countdown ends. A full run is 3 jobs, with a Getaway Van shop between heists.

## Run

Open the project in Godot 4.7 and play the main scene, or:

```bash
godot --path .
```

## Controls

- WASD or Arrow keys: move
- Shift (hold): sneak
- E (hold): crack a container, open a shortcut, or crawl a vent when criminal
- E (tap): pick up dropped greed loot; in the van zone, escape
- G (tap): drop the overloaded greed item
- Space or M (hold): GO CRIMINAL
- 1 or Q: Smoke Bomb
- 2 or F: EMP Pulse
- R: restart the current job; on BUSTED or RUN COMPLETE, start a new run
- Esc: pause / resume
- Mouse: buy, reroll, next heist, and play again

## Headless checks

```bash
godot --headless --path . --import
godot --headless --path . --script tests/h1_tests.gd
godot --headless --path . --script tests/h2_tests.gd
godot --headless --path . --script tests/h3_tests.gd
godot --headless --path . --script tests/h4_tests.gd
godot --headless --path . --script tests/h5_tests.gd
godot --headless --path . --script tests/h6_tests.gd
godot --headless --path . --quit-after 300
```
