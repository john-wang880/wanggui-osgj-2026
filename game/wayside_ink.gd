extends RefCounted

const Ink := preload("res://glance_ink.gd")
const GOLD := Color("#ffdf9e")
const SILK := Color("#fff0cf")
const DEEP := Color("#102c2cf7")

static func paper(v,s,box:Rect2) -> void:
	v.draw_texture_rect(s.PAPER,Rect2(box.position+Vector2(2,5),box.size),false,Color("#08181a73"))
	v.draw_texture_rect(s.PAPER,box,false)

static func seal(v,point:Vector2,number:int,matched:bool) -> void:
	var tint:=Color("#9f412d") if matched else Color("#7a694c98")
	v.draw_arc(point,7.,0.,TAU,24,tint,1.,true)
	if matched:
		v.draw_circle(point,5.5,tint,true,-1,true)
		Ink.drop(v,point,SILK,4.)
	else:
		v.center(point+Vector2(0,4),str(number+1),10,tint,true)

static func card(v,g,s,comparing:bool) -> void:
	v.draw_set_transform(s.drawn_offset)
	if not s.opened(g):
		paper(v,s,s.TAB)
		v.center(s.TAB.get_center()+Vector2(0,5),"P  展开路笺",14,s.PEN,true)
		v.draw_set_transform(Vector2.ZERO)
		return
	var route:String=s.route(g)
	var n:int=s.stage(g,route)
	paper(v,s,s.CARD)
	v.label_text(Vector2(720,160),"娘画的路  ·  "+s.TITLES[route],16,s.PEN,true)
	for i in 3:seal(v,Vector2(882+20*i,154),i,i<n)
	v.draw_line(Vector2(721,167),Vector2(924,167),Color("#8b705855"),1.)
	if n==3:
		var clue=s.secret(g)
		if clue.back(g):clue.Paint.riddle(v,g,s)
		else:
			for i in 3:s.vignette(v,s.ROUTES[route][i],Rect2(719+68*i,190,68,51))
			var caption:="翻面看小鱼" if route=="west" else "翻面看瓷兔"
			v.center(Vector2(823,278),"PgUp   "+(caption if clue.found(g) else "背面有字"),16,s.RUST,true)
			v.center(s.COMPARE.get_center()+Vector2(0,5),"L  追白鹭" if g.room=="street" else "去水街赛跑",15,s.PEN,true)
		var a:=Vector2(926,296)
		v.draw_colored_polygon(PackedVector2Array([a,a-Vector2(18,0),a-Vector2(0,18)]),Color("#c18c51"))
		v.draw_line(a-Vector2(18,0),a-Vector2(0,18),Color("#8b653e"),1,true)
	else:
		var id:int=s.current(g)
		s.vignette(v,id,s.Match.PICTURE)
		var door:String=s.doorway(g) if not comparing else ""
		v.center(Vector2(823,293),s.clue(g,id),15,s.PEN,true)
		if door!="":
			var label:="去水街" if door=="exit" else "进茶铺"
			if g.scene_walk.slip_door:label="停下"
			v.draw_texture_rect(s.PAPER,s.THRESHOLD.grow(-3),false,DEEP)
			Ink.action(v,s.THRESHOLD.grow(-4),"O",label,false,GOLD)
		elif not comparing and g.room==s.ROOMS[id]:
			v.draw_texture_rect(s.PAPER,Rect2(859,249,72,25),false,Color("#1a3b39f3"))
			v.center(Vector2(895,266),"拖到景里",14,SILK)
		var text := "E  认这一处" if comparing else "L  举笺对照"
		if g.scene_walk.slip_site>=0:text="走近看看…"
		v.center(s.COMPARE.get_center()+Vector2(0,5),text,15,s.RUST,true)
	v.draw_line(Vector2(721,303),Vector2(924,303),Color("#97735166"),1.)
	v.center(s.FOLD.get_center()+Vector2(0,5),"Esc  放下" if comparing else "P  折起",15,s.PEN)
	v.draw_set_transform(Vector2.ZERO)

static func frame(v,g,s) -> void:
	if s.selected<0:return
	var site: Rect2=s.LOOK[s.selected]
	if s.selected==0 and s.matching.dragging and s.SIDE_NET.has_point(g.cam+s.matching.finger/g.zoom_factor):
		site=s.SIDE_NET
	var box := Rect2((site.position-g.cam)*g.zoom_factor,site.size*g.zoom_factor)
	var tint:=GOLD if s.matching.dragging else SILK
	for corner in [box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)]:
		var delta:Vector2=corner.direction_to(box.get_center()).sign()
		var stroke:=PackedVector2Array([corner+Vector2(19*delta.x,0),corner,corner+Vector2(0,19*delta.y)])
		v.draw_polyline(stroke,Color("#1a302aac"),4,true)
		v.draw_polyline(stroke,tint,1.7,true)
		Ink.drop(v,corner+delta*5,tint,3.)

static func compare(v,g,s) -> void:
	frame(v,g,s)
	var phrase:String=s.words
	if s.matching.dragging:
		var p:Vector2=s.matching.finger
		var x:=p.x+27 if p.x<721 else p.x-204
		var y:=clampf(p.y-80,16.,376.)
		var box:=Rect2(x,y,177,107)
		paper(v,s,box)
		s.vignette(v,s.current(g),box.grow(-7))
		v.draw_arc(p,13.,0.,TAU,32,Color("#273825d5"),3.,true)
		v.draw_arc(p,13.,0.,TAU,32,SILK,1.3,true)
		Ink.drop(v,p,GOLD,6.)
		phrase="把画里那一处，放回水街。"
		if s.selected>=0: phrase="松手对照  ·  "+s.NAMES[s.selected]
	elif phrase=="":
		phrase="点眼前的景物，或用方向键挑一处、按 E 对照。" if s.selected>=0 else "还没看见画里的地方，放下路笺再走几步。"
	var width:float=v.SERIF.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+84
	v.draw_texture_rect(g.pocket.WASH,Rect2(480-width*.5,468,width,48),false)
	v.center(Vector2(480,498),phrase,17,SILK,true)
