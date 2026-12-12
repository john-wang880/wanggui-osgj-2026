extends "res://art_base.gd"

static var FLOWER_CLOTH:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/swallow_cloth.png")

func fabric_face(r:Rect2,front:bool)->void:
	if front:draw_texture_rect(FLOWER_CLOTH,r,false)
	else:
		draw_set_transform(r.position+Vector2(r.size.x,0),0,Vector2(-1,1))
		draw_texture_rect(FLOWER_CLOTH,Rect2(Vector2.ZERO,r.size),false)
		draw_set_transform(Vector2.ZERO)
		draw_rect(r,Color("#8e9393ae"))
		var seam_x:=r.position.x+r.size.x*.06
		draw_line(Vector2(seam_x,r.position.y),Vector2(seam_x,r.end.y),Color("#cec7b5"),maxf(1,r.size.x*.008),true)
		for i in 12:
			var p:=Vector2(seam_x,r.position.y+r.size.y*(i+.2)/12)
			draw_line(p,p+Vector2(r.size.x*.012,r.size.y*.036),Color("#615c58"),maxf(.7,r.size.x*.003),true)

func gauze(r:Rect2)->void:
	var rim:=PackedVector2Array([r.position,Vector2(r.end.x,r.position.y)])
	for i in range(16,-1,-1):
		var t:=i/16.0
		rim.append(Vector2(r.position.x+r.size.x*t,r.end.y-r.size.y*(.013*cos(t*13)+.009*t)))
	draw_colored_polygon(rim,Color("#d9d2bbe0"))
	for i in 15:
		var t:=(i+.35)/15
		var x:=r.position.x+r.size.x*t
		var fold:=r.size.x*.018*sin(t*14)
		draw_polyline(PackedVector2Array([Vector2(x,r.position.y),Vector2(x+fold*.3,r.get_center().y),Vector2(x+fold,r.end.y-2)]),Color("#f4edda55") if i%3!=1 else Color("#9a907b44"),maxf(.6,r.size.x*.012),true)
	for i in 17:
		var y:=r.position.y+r.size.y*(i+.5)/17
		draw_line(Vector2(r.position.x,y),Vector2(r.end.x,y+r.size.y*.003),Color("#f3eed247"),maxf(.4,r.size.x*.006),true)
	var hem:=r.end.y-r.size.y*.047
	draw_line(Vector2(r.position.x,hem),Vector2(r.end.x,hem-r.size.y*.011),Color("#ac9d7d99"),maxf(.8,r.size.x*.015),true)

func rack_timber(a:Vector2,b:Vector2,width:float)->void:
	draw_set_transform(a,(b-a).angle(),Vector2.ONE)
	var span:=a.distance_to(b)
	draw_texture_rect_region(ROOMS,Rect2(0,-width*.5,span,width),Rect2(67,24,219,17))
	draw_line(Vector2(0,-width*.45),Vector2(span,-width*.45),Color("#ceb287a8"),maxf(.8,width*.12),true)
	draw_set_transform(Vector2.ZERO)

func draw_rack(r:Rect2,front:bool,where:String)->void:
	var w:=r.size.x
	var rail_y:=r.position.y-w*.035
	var lo:=r.position.x-w*.06
	var hi:=r.end.x+w*.38
	rack_timber(Vector2(lo,rail_y),Vector2(hi,rail_y),maxf(3,w*.022))
	draw_line(Vector2(lo,rail_y-w*.005),Vector2(hi,rail_y-w*.005),Color("#c79d60"),maxf(1,w*.008),true)
	fabric_face(r,front)
	for fraction in [.09,.9]:
		var p:=Vector2(r.position.x+w*fraction,rail_y-w*.014)
		draw_line(p,p+Vector2(-w*.004,w*.068),Color("#775034"),maxf(1.5,w*.018),true)
	rack_timber(Vector2(lo+w*.021,rail_y+w*.037),Vector2(hi+w*.01,rail_y+w*.037),maxf(2,w*.016))
	if where=="table":return
	var left:=r.position.x+w*(.405 if where=="middle" else 1.08)
	var layer:=Rect2(left,r.position.y+w*.017,w*.225,r.size.y+w*.013)
	draw_rect(Rect2(layer.position+Vector2(w*.01,w*.006),layer.size),Color("#1830393a"))
	gauze(layer)
	var clip:=Vector2(layer.get_center().x,rail_y+w*.012)
	draw_line(clip,clip+Vector2(w*.005,w*.074),Color("#725539"),maxf(1.9,w*.022),true)
	draw_circle(clip+Vector2(w*.001,w*.029),maxf(1,w*.009),Color("#debb79"),true,-1,true)
