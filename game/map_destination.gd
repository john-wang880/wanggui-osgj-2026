extends Node2D

# The rhombus lies on the paving and shares the small map's teal destination colour.
func _draw() -> void:
	var corners := PackedVector2Array([Vector2(0,-5),Vector2(12,0),Vector2(0,5),Vector2(-12,0)])
	for i in 4:
		var a:Vector2=corners[i].lerp(corners[(i+3)%4],0.33)
		var b:Vector2=corners[i].lerp(corners[(i+1)%4],0.33)
		var stroke:=PackedVector2Array([a,corners[i],b])
		draw_polyline(stroke,Color("#253c3be8"),4,true)
		draw_polyline(stroke,Color("#9ce4cf"),1.6,true)
