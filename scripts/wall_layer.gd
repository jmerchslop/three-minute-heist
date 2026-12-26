extends Node2D

## Draws tiled walls and blueprint outlines above containers.

var map: Node2D


func _draw() -> void:
	if map != null and map.has_method("draw_walls_on"):
		map.draw_walls_on(self)
