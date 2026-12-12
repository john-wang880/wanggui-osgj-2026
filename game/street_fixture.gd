extends "res://mill_art.gd"

# Godot can discard each group using its actual canvas bounds. Keep the
# painting order, including the pair of footprints under the returned boat.
enum Part { BANK, SIGN, NET, BOARD, LANDING, DRAIN, BRANCH, INLET, STEPS, GATE, PRINTS, BOAT, SHED_SIGN, SOUTH_W, SOUTH_E }
var part: Part

func _draw() -> void:
	if g == null or g.room != "street": return
	if g.egret_run.active():
		if part==Part.BANK:preload("res://egret_flags.gd").dress(self)
		if part not in [Part.NET,Part.GATE,Part.BOAT]:return
	var w: Dictionary = g.world
	match part:
		Part.BANK:
			g.fog_ferry.prop(self,g)
			g.fish_pen.prop(self)
			g.fishing.prop(self)
			shade(g.skipping.PROP.get_center()+Vector2(3,4),Vector2(24,6))
			g.skipping.prop(self)
			g.skiff.shore(self,g)
			Waypost.draw(self,"to_quay")
		Part.SIGN:
			var board:Rect2=g.lost_scoop.SIGN_BOX
			shade(board.get_center()+Vector2(5,35),Vector2(42,9))
			for foot in [-19.,19.]:
				shade(board.get_center()+Vector2(foot,36),Vector2(9,4))
			g.lost_scoop.prop(self,g)
		Part.NET: net_shed()
		Part.BOARD: ferry_board()
		Part.LANDING:
			for i in 3:timber(Vector2(498,703+i*9),Vector2(541+i*3,699+i*9),7)
			timber(Vector2(446,626),Vector2(483,624),8)
			timber(Vector2(451,626),Vector2(452,639),4);timber(Vector2(478,625),Vector2(479,637),4)
			if not w.hook:
				var trip = g.scene_walk.lamp_trip
				draw_line(trip.HANDLE+Vector2.DOWN*2,trip.TIP+Vector2.DOWN*2,Color("#372215b0"),4,true)
				g.bank_hook.paint(self,trip.HANDLE,trip.TIP)
				draw_line(trip.HANDLE+Vector2(3,-4),trip.HANDLE+Vector2(9,-7),Color("#edd295"),1.5,true)
			var duck:Rect2=g.duck_course.world_box(g)
			shade(duck.get_center()+Vector2(2,duck.size.y*.42),Vector2(duck.size.x*.64,5))
			g.duck_course.duck(self,duck)
			draw_rect(Rect2(467,616,10,5),Color("#d9cbb0"))
		Part.DRAIN:
			draw_arc(Vector2(971,657),17,PI,TAU,16,Color("#766f57"),8,true)
			draw_arc(Vector2(971,657),12,PI,TAU,16,Color("#263d3e"),7,true)
			for stone in [Vector2(1050,470),Vector2(1029,511),Vector2(1007,548),Vector2(997,592),Vector2(982,628)]:
				draw_colored_polygon(PackedVector2Array([stone+Vector2(-8,1),stone+Vector2(8,-3),stone+Vector2(11,1),stone+Vector2(-6,4)]),Color("#706e5e"))
				draw_line(stone+Vector2(-8,1),stone+Vector2(8,-3),Color("#aaa68a"),1.4,true)
		Part.BRANCH:
			timber(Vector2(530,680),Vector2(564,672),3.5)
			timber(Vector2(546,676),Vector2(558,665),2)
			timber(Vector2(548,676),Vector2(564,679),2)
		Part.INLET:
			var inlet:=Vector2(1047,429)
			timber(inlet-Vector2(25,2),inlet+Vector2(22,1),10)
			draw_rect(Rect2(1064,416,13,6),Color("#b24e40"))
		Part.STEPS:
			# A short descent from the existing wooden dock keeps the two southern flows in view.
			draw_rect(Rect2(975,780,29,28),Color("#857e68"))
			for row in 3:draw_line(Vector2(976,782+row*9),Vector2(1004,781+row*9),Color("#aaa384"),1.6,true)
			draw_rect(Rect2(945,782,34,81),Color("#444b43"))
			for j in 7:
				var top:=783+j*11
				var stone:=PackedVector2Array([Vector2(946,top),Vector2(978,top-2),Vector2(978,top+7),Vector2(946,top+9)])
				draw_colored_polygon(stone,Color("#a29e81").darkened(.032*j))
				draw_line(stone[0],stone[1],Color("#c2b99c"),1.1,true)
				draw_line(stone[3],stone[2],Color("#676957"),1.6,true)
			timber(Vector2(978,783),Vector2(978,803),3)
			timber(Vector2(978,821),Vector2(978,840),3)
			timber(Vector2(978,782),Vector2(978,821),2)
			var gutter:=Vector2(1005,786)
			for i in 2:draw_line(gutter+Vector2(7,i*4),gutter+Vector2(-26,6+i*4),Color("#768d80"),2,true)
		Part.GATE: g.scene_walk.Front.paint(self,w.gate_open)
		Part.PRINTS: g.heel_walk.ground(self,g)
		Part.BOAT:
			if w.get("rescued",false):
				board_between(Vector2(521,708),Vector2(556,696),15)
				if g.screen!="arriving": boat_at(quay_boat(1))
		Part.SHED_SIGN:
			Waypost.draw(self,"into_shed")
			Waypost.draw(self,"net_pass")
		Part.SOUTH_W: Waypost.draw(self,"south_w")
		Part.SOUTH_E: Waypost.draw(self,"south_e")
