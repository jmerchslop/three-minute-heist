# 3-Minute Heist

Top-down 2D heist slice built with Godot 4.7.

Sneak through a quiet prep phase, read loot clues, crack safes, then escape to the van before the 3-minute SWAT countdown ends.

## Run

Open the project in Godot 4.7 and play the main scene, or:

```bash
godot --path .
```

## Controls

- WASD or Arrow keys: move
- Shift (hold): sneak
- E (hold): crack a nearby container
- E in the van zone: escape
- R: restart
- Esc: pause / resume

## Headless checks

```bash
godot --headless --path . --import
godot --headless --path . --script tests/h1_tests.gd
godot --headless --path . --quit-after 300
```
