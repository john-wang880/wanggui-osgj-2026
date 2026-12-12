extends Node2D

const Court = preload("res://drying_court.gd")
static var CLOTH:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/swallow_cloth.png")
const WICKER = [Vector2(201,432),Vector2(203,427),Vector2(210,424),Vector2(220,422),Vector2(232,424),Vector2(239,428),Vector2(241,433),Vector2(239,452),Vector2(237,457),Vector2(229,461),Vector2(218,462),Vector2(208,460),Vector2(203,457)]
var role := ""
var side := -1
var carried := false
var fixed_at := Vector2.ZERO

func sync(g)->void:
	var hand:String=g.world.get("yard_load","")
	var next_side:int=g.world.get("court_"+role,-1)
	var held:=hand==role
	var at:=Vector2.ZERO
	if role=="cloth":
		at=Court.HEM if next_side<0 else Court.HOOKS[next_side]
		if held:at=g.drawn_hero+Vector2(9,-14)
	elif role=="basket":
		at=Court.HAMPER if next_side<0 else Court.NESTS[next_side]+Vector2(0,-5)
		if held:at=g.drawn_hero+Vector2(12,-10)
	var anchor:=Vector2(681,329)-at
	if role=="cloth" and (anchor!=fixed_at or held!=carried):queue_redraw()
	if next_side!=side or held!=carried:queue_redraw()
	position=at;side=next_side;carried=held;fixed_at=anchor

func draw_base(canvas:CanvasItem,at:Vector2)->void:
	draw_hamper(canvas,at,1.56)

func hamper(at:Vector2,factor:float)->void:
	draw_hamper(self,at,factor)

static func draw_hamper(canvas:CanvasItem,at:Vector2,factor:float)->void:
	var market := preload("res://room_paintings.gd").fetch("market")
	var verts:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for point:Vector2 in WICKER:
		verts.append(at+(point-Vector2(220,461))*factor)
		uv.append(point/market.get_size())
	canvas.draw_polygon(verts,PackedColorArray([Color.WHITE]),uv,market)

func _draw()->void:
	if role=="basket":
		if carried:
			hamper(Vector2(0,-23),.95);hamper(Vector2(0,-31),.98)
		elif side>=0:
			hamper(Vector2(0,-15),1.24);hamper(Vector2(0,-22),1.26)
		else:
			for y in [-18,61]:
				draw_set_transform(Vector2(5,y+4),0,Vector2(1,.25));draw_circle(Vector2.ZERO,33,Color("#382e326b"),true,-1,true)
			draw_set_transform(Vector2.ZERO);hamper(Vector2(0,-18),1.57);hamper(Vector2(1,61),1.68)
		return
	var a:=fixed_at+Vector2(0,-61)
	var b:=Vector2(0,-49 if side>=0 else (-80 if carried else -55))
	var verts:=PackedVector2Array()
	var uv:=PackedVector2Array()
	var tint:=PackedColorArray()
	# A row of independently lit folds keeps both the slack and the edge readable.
	for i in 10:
		var u:=i/10.0
		var v:=(i+1)/10.0
		var p:=a.lerp(b,u)+Vector2(0,sin(u*PI)*12)
		var q:=a.lerp(b,v)+Vector2(0,sin(v*PI)*12)
		var dh:=49.0 if side>=0 else 60.0
		var off1:=Vector2(-11 if side<0 else 1,dh+4*sin(u*TAU*3))
		var off2:=Vector2(-11 if side<0 else 1,dh+4*sin(v*TAU*3))
		verts=PackedVector2Array([p,q,q+off2,p+off1]);uv=PackedVector2Array([Vector2(u,.08),Vector2(v,.08),Vector2(v,.95),Vector2(u,.95)])
		var shade:=.89+.10*cos(u*TAU*3)
		tint=PackedColorArray([Color(shade,shade,shade)])
		var triangles:=[PackedInt32Array([0,1,2]),PackedInt32Array([0,2,3])]
		for ids:PackedInt32Array in triangles:
			var v0:=verts[ids[0]]
			var v1:=verts[ids[1]]
			var v2:=verts[ids[2]]
			if absf((v1-v0).cross(v2-v0))>.07:
				draw_polygon(PackedVector2Array([v0,v1,v2]),tint,PackedVector2Array([uv[ids[0]],uv[ids[1]],uv[ids[2]]]),CLOTH)
		draw_line(p,q,Color("#9ca4a2"),1.5,true)
		draw_line(p+off1,q+off2,Color("#b5c8c0"),1.6,true)
	var eye:=b+Vector2(0,-1)
	draw_arc(eye,3.8,0,TAU,16,Color("#e6cd92"),2,true)
