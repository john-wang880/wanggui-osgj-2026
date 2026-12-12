extends Node2D

const TABLE=preload("res://assets/supper_table.webp")
var piece:String
var bowl_state:=""
var ticket:=true

func set_ticket(value:bool)->void:
	if value!=ticket:ticket=value;queue_redraw()

func set_bowl(state:String)->void:
	if bowl_state!=state:
		bowl_state=state
		queue_redraw()

static func oval(canvas:CanvasItem,p:Vector2,rx:float,ry:float,color:Color)->void:
	var points:=PackedVector2Array()
	for i in 28:
		var angle:=TAU*i/28
		points.append(p+Vector2(rx*cos(angle),ry*sin(angle)))
	canvas.draw_colored_polygon(points,color)

static func bowl(canvas:CanvasItem,at:Vector2,upturned:bool,filled:=false)->void:
	var side:=Color("#637775")
	var glaze:=Color("#b8c9b3")
	oval(canvas,at+Vector2(1,3),12,5,Color("#31342f66"))
	if upturned:
		canvas.draw_texture_rect(preload("res://assets/mended_rice_bowl.webp"),Rect2(at-Vector2(14,10),Vector2(28,16)),false)
	else:
		oval(canvas,at+Vector2(0,2),8,5,side)
		oval(canvas,at,11,5,glaze)
		oval(canvas,at-Vector2(0,1.2),8.8,3.4,Color("#e5d3a5") if filled else Color("#819586"))

static func paint_table(canvas:CanvasItem,at:Vector2,state:String,crop:=Rect2())->void:
	var whole:=Rect2(at+Vector2(-65,-108),Vector2(130,109))
	if crop.has_area():
		var visible:=whole.intersection(crop)
		if not visible.has_area():return
		var pixels:=TABLE.get_size()/whole.size
		canvas.draw_texture_rect_region(TABLE,visible,Rect2((visible.position-whole.position)*pixels,visible.size*pixels))
	else:canvas.draw_texture_rect(TABLE,whole,false,Color("#fff1dd"))
	if state=="table" or state=="served":
		bowl(canvas,at+Vector2(32,-77),state=="table",state=="served")
	for dx in [0,3]:canvas.draw_line(at+Vector2(46+dx,-84),at+Vector2(43+dx,-65),Color("#cd9a60"),1.6,true)

func _draw()->void:
	match piece:
		"table":
			paint_table(self,Vector2.ZERO,bowl_state)
			var rice:=preload("res://rice_wrap.gd")
			var box:=Rect2(rice.PROP.position-Vector2(552,511),rice.PROP.size)
			var top:=box.get_center()-Vector2(0,3)
			oval(self,top+Vector2(0,5),16,7,Color("#6d462a"))
			oval(self,top+Vector2(0,3),16,7,Color("#b48148"))
			oval(self,top,16,7,Color("#d2a269"))
			draw_texture_rect(rice.BITS[0],Rect2(top-Vector2(15,6),Vector2(30,12)),false)
			if ticket:
				var stub:=preload("res://ferry_ticket.gd")
				draw_texture_rect_region(stub.HOME,Rect2(stub.PROP.position-Vector2(552,511),stub.PROP.size),Rect2(0,0,340,255))
		"bench":
			draw_texture_rect(preload("res://assets/rice_bench.webp"),Rect2(-28,-42,56,43),false,Color("#ffeed9"))
			if bowl_state == "bench":
				oval(self, Vector2(1, -28), 17, 6, Color("#29282180"))
				draw_texture_rect(preload("res://assets/mended_rice_bowl.webp"), Rect2(-17, -45, 34, 23), false)
		"carried":bowl(self,Vector2.ZERO,false)
