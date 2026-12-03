extends Node2D

func _draw() -> void:
	# Open in the middle so the player can see the actual patch of road.
	var outline := Color("#213c3e")
	var paper := Color("#fff2c7")
	for ray in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_line(ray*4.0,ray*10.0,outline,3.8,true)
		draw_line(ray*4.0,ray*9.0,paper,1.6,true)
	draw_circle(Vector2.ZERO,1.4,outline,true,-1,true)
