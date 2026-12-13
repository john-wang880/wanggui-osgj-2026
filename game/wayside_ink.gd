extends RefCounted

const Ink := preload("res://glance_ink.gd")
const GOLD := Color("#ffdf9e")
const SILK := Color("#fff0cf")
const DEEP := Color("#102c2cf7")

static func paper(v,s,box:Rect2) -> void:
	v.draw_texture_rect(s.PAPER,Rect2(box.position+Vector2(2,5),box.size),false,Color("#08181a73"))
	v.draw_texture_rect(s.PAPER,box,false)

static func marks(v,s,route:String,n:int,comparing:bool) -> void:
	for i in 3:
		var at:Vector2=s.prints.center(i)
		if i<n and (comparing or not s.impression.in_flight(s.ROUTES[route][i])):
			s.prints.seal(v,at+s.drawn_offset,s.ROUTES[route][i],1.)
			v.draw_set_transform(s.drawn_offset)
		else:
			var tint:=Color("#7a694ca4")
			v.draw_arc(at,8.,0.,TAU,24,tint,1.,true)
			v.center(at+Vector2(0,4),str(i+1),11,tint,true)

static func tab(v,s,door:bool,label:String) -> void:
	var box:Rect2=s.THRESHOLD
	var paper:=Color("#183834") if door else Color("#66362a")
	var line:=Color("#e7c77c")
	v.draw_texture_rect(s.PAPER,Rect2(box.position+Vector2(2,4),box.size),false,Color("#2217089f"))
	v.draw_texture_rect(s.PAPER,box,false,paper)
	var at:=box.position+Vector2(25,19)
	if door:
		v.draw_arc(at,11,0.,TAU,28,line,1.3,true)
		v.center(at+Vector2(0,5),"O",14,GOLD,true)
	else:
		v.draw_arc(at,7,0.,TAU,20,line,1.2,true)
		for i in [-1.,1.]:
			v.draw_line(at+Vector2(i*4,0),at+Vector2(i*12,0),line,1.3,true)
			v.draw_line(at+Vector2(0,i*4),at+Vector2(0,i*12),line,1.3,true)
	v.center(at+Vector2(55,6),label,16,SILK,true)
	for y in [-7,7]:Ink.drop(v,box.get_center()+Vector2(55,y),line,2.8)

static func pocket(v,s,id:int)->void:
	var box:Rect2=s.POCKET
	var at:=box.position
	v.draw_set_transform(box.get_center(),-.045)
	paper(v,s,Rect2(-36,-21,72,42))
	s.vignette(v,id,Rect2(-32,-19,64,38))
	v.draw_line(Vector2(23,-20),Vector2(23,19),Color("#903b2c"),2.,true)
	var knot:=Vector2(23,11)
	v.draw_circle(knot,4.5,Color("#853827"),true,-1,true)
	Ink.drop(v,knot,Color("#ffcc75"),3.2)
	v.draw_set_transform(Vector2.ZERO)
	var pin:=at+Vector2(13,36)
	v.draw_circle(pin,12.,DEEP,true,-1,true)
	v.draw_arc(pin,10.,.1,TAU-.1,24,GOLD,1.1,true)
	v.center(pin+Vector2(0,5),"L",14,SILK,true)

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
	marks(v,s,route,n,comparing)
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
		# When comparing several landmarks, the page arrows flank the ink.
		var turns:bool=comparing and s.selected>=0 and s.nearby(g).size()>1
		var picture:Rect2=Rect2(743,174,160,95) if turns else s.Match.PICTURE
		s.vignette(v,id,picture)
		var door:String=s.doorway(g) if not comparing else ""
		v.center(Vector2(823,293),s.clue(g,id),15,s.PEN,true)
		if door!="":
			var label:="去水街" if door=="exit" else "进茶铺"
			if g.scene_walk.slip_door:label="停下"
			tab(v,s,true,label)
		elif not comparing and s.drag_tab(g):
			tab(v,s,false,"拖到景里")
		var text := "E  认这一处" if comparing else "L  举笺对照"
		if comparing and s.selected>=0:
			if g.hero.distance_to(s.GROUND[s.selected])>s.REACH:text="E  走近对照"
			if s.nearby(g).size()>1:
				for j in 2:
					var at:Vector2=s.PAGE[j].get_center()
					var dx:=4. if j==1 else -4.
					v.draw_circle(at,12.,DEEP,true,-1,true)
					v.draw_polyline(PackedVector2Array([at+Vector2(-dx,-6),at+Vector2(dx,0),at+Vector2(-dx,6)]),GOLD,1.8,true)
		if g.scene_walk.slip_site>=0:text="往回走…" if g.scene_walk.slip_return else "走近看看…"
		v.center(s.COMPARE.get_center()+Vector2(0,5),text,15,s.RUST,true)
	v.draw_line(Vector2(721,303),Vector2(924,303),Color("#97735166"),1.)
	v.center(s.FOLD.get_center()+Vector2(0,5),"Esc  放下" if comparing else "P  折起",15,s.PEN)
	v.draw_set_transform(Vector2.ZERO)

static var field:GradientTexture2D
const SHADE:=Color("#062226a3")

# Draw the scene once. A single cached soft aperture is shared by all
# six subjects. Fill out to the edges with the same last gradient stop.
static func aperture(v,box:Rect2)->void:
	if not field:
		var ramp:=Gradient.new()
		ramp.offsets=PackedFloat32Array([0.,.44,.59,.82,1.])
		ramp.colors=PackedColorArray([Color(SHADE,0.),Color(SHADE,0.),Color(SHADE,.075),Color(SHADE,.47),SHADE])
		field=GradientTexture2D.new()
		field.gradient=ramp
		field.width=256
		field.height=256
		field.fill=GradientTexture2D.FILL_RADIAL
		field.fill_from=Vector2(.5,.5)
		field.fill_to=Vector2(1.,.5)
	var span:Vector2=(box.size*.87+Vector2(100,94)).round()
	var area:=Rect2(box.get_center().round()-span,span*2.)
	var viewport:=Rect2(0,0,960,540)
	for edge in [Rect2(0,0,960,area.position.y),Rect2(0,area.end.y,960,540-area.end.y),
			Rect2(0,area.position.y,area.position.x,area.size.y),Rect2(area.end.x,area.position.y,960-area.end.x,area.size.y)]:
		if edge.has_area() and viewport.intersects(edge):v.draw_rect(edge.intersection(viewport),SHADE)
	v.draw_texture_rect(field,area,false)

static func sight(g,s)->Rect2:
	if s.selected<0:return Rect2()
	if s.selected==0 and s.matching.dragging and s.SIDE_NET.has_point(g.cam+s.matching.finger/g.zoom_factor):
		var net:Rect2=s.SIDE_NET
		return Rect2((net.position-g.cam)*g.zoom_factor,net.size*g.zoom_factor).intersection(Rect2(8,8,944,514))
	return s.view_box(g,s.selected)

# Rest the paper beside the entire framed subject, not beside the cursor.
# The long bridge can span both side margins, so leave a berth above/below.
static func beside(box:Rect2)->Rect2:
	var span:=Vector2(208,145)
	var mid:=box.get_center()
	var right:=mid.x<=480.
	var pos:=Vector2(box.end.x+27. if right else box.position.x-27.-span.x,clampf(mid.y-span.y*.5,67.,371.))
	if pos.x<14. or pos.x+span.x>946.:
		pos.x=clampf(mid.x-span.x*.5,14.,946.-span.x)
		pos.y=box.end.y+20. if mid.y<270. else box.position.y-span.y-20.
		pos.y=clampf(pos.y,10.,529.-span.y)
	return Rect2(pos.round(),span)

static func pair(v,g,s,box:Rect2)->void:
	var sheet:=beside(box)
	var left:=sheet.position
	paper(v,s,sheet)
	s.vignette(v,s.current(g),Rect2(left+Vector2(10,8),Vector2(188,105)))
	v.draw_line(left+Vector2(14,114),left+Vector2(194,114),Color("#87583566"),1.,true)
	v.center(left+Vector2(104,134),"松手对照  ·  "+s.NAMES[s.selected],15,s.PEN,true)
	var tie:=left+Vector2(14,14)
	v.draw_line(tie-Vector2(6,-7),tie+Vector2(12,-11),Color("#963023b0"),4.,true)
	v.draw_circle(tie,3.,Color("#903a2b"),true,-1,true)

static func frame(v,g,s) -> void:
	var box:=sight(g,s)
	if not box.has_area():return
	aperture(v,box)
	var tint:=GOLD if s.matching.dragging else SILK
	for corner in [box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)]:
		var delta:Vector2=corner.direction_to(box.get_center()).sign()
		var stroke:=PackedVector2Array([corner+Vector2(19*delta.x,0),corner,corner+Vector2(0,19*delta.y)])
		v.draw_polyline(stroke,Color("#1a302aac"),4,true)
		v.draw_polyline(stroke,tint,1.7,true)
		Ink.drop(v,corner+delta*5,tint,3.)

static func compare(v,g,s) -> void:
	var phrase:String=s.words
	if s.matching.dragging:
		var p:Vector2=s.matching.finger
		var site:=sight(g,s)
		if site.has_area():
			pair(v,g,s,site)
		else:
			var x:=p.x+27 if p.x<721 else p.x-204
			var y:=clampf(p.y-80,16.,376.)
			var box:=Rect2(x,y,177,107)
			paper(v,s,box)
			s.vignette(v,s.current(g),box.grow(-7))
		v.draw_arc(p,13.,0.,TAU,32,Color("#273825d5"),3.,true)
		v.draw_arc(p,13.,0.,TAU,32,SILK,1.3,true)
		Ink.drop(v,p,GOLD,6.)
		phrase="把画里那一处，放回水街。"
		if site.has_area():return
	elif phrase=="":
		phrase="还没看见画里的地方，放下路笺再走几步。"
		if s.selected>=0:
			var choices:Array=s.nearby(g)
			if choices.size()<=1 or not choices.has(s.selected):return
			phrase="←    换一处    →"
	var width:float=v.SERIF.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	var mid:Vector2=s.switch_center(g)
	Ink.wash(v,mid,Vector2(64+width*.68,36),.96)
	v.center(mid+Vector2(0,6),phrase,17,SILK,true)
	for side in [-1,1]:Ink.drop(v,mid+Vector2(side*(width*.5+17),0),GOLD,4.)
