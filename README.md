# 3-Minute Heist

Top-down 2D heist slice for Godot 4.7.

Sneak through a quiet prep phase, read the loot clues, crack safes into a 4-slot duffel, and get back to the van. Cracking the wired safe or getting fully spotted starts a 3-minute SWAT countdown.

## Run

Open the project in Godot 4.7 and play `scenes/main.tscn`.

## Controls

- WASD or Arrow keys: move
- Shift (hold): sneak
- E (hold): crack a nearby container
- E in the van zone: escape
- R: restart
- Esc: pause / resume

## Tests

```
godot --headless --path . --import
godot --headless --path . --script res://tests/h1_tests.gd
godot --headless --path . --quit-after 300
```
