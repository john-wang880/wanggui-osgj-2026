extends "res://dye_rack_art.gd"

const LOFT=preload("res://assets/dye_loft.png")

# Origin at the front wheels lets the same depth sort place the player on
# either side of the measuring table.
func _draw()->void:
	var walnut:=Color("#664731")
	draw_set_transform(Vector2(0,-4),0,Vector2(1,.13))
	draw_circle(Vector2.ZERO,103,Color("#382d2f58"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
	for x in [-84,82]:
		for y in [-34,-5]:
			draw_circle(Vector2(x,y),6,Color("#38312a"),true,-1,true)
			draw_circle(Vector2(x,y),3,Color("#ae8c57"),true,-1,true)
			rack_timber(Vector2(x,y-4),Vector2(x,y-36),7)
	rack_timber(Vector2(-84,-18),Vector2(82,-18),5)
	var face:=Rect2(-98,-78,196,37)
	draw_texture_rect_region(LOFT,face,Rect2(454,660,197,35))
	draw_rect(face,walnut,false,2)
	rack_timber(Vector2(-98,-41),Vector2(98,-41),7)
	var ruler:=Rect2(-86,-67,159,10)
	draw_rect(ruler,Color("#d3ad6b"));draw_rect(ruler,walnut,false,1.5)
	for i in 32:
		var x:float=ruler.position.x+4+i*4.8
		draw_line(Vector2(x,-66),Vector2(x,-60 if i%5==0 else -63),walnut,1)
	draw_texture_rect_region(LOFT,Rect2(60,-80,28,20),Rect2(849,248,85,28))
