extends RefCounted

const Study := preload("res://lantern_study.gd")
const Ink := preload("res://town_chart_art.gd")
const Light := preload("res://room_light.gd")
const LAMP := Rect2(300,-252,522,856)
const PANE := Rect2(551,89,205,360)
const WICK := Vector2(589,302)
const BACK := Rect2(31,460,184,57)
const BENCH := Rect2(220,460,201,57)
const GRAIN := 5.
const RADIUS := 30.
const HAZE := Color("#c0d6d9")
const BAND := Rect2i(2,36,21,14)
var mist: Image
var pane: ImageTexture
var rubbing := false
var key_held := false
var at := Vector2.ZERO
var sweep := 0.
var cleared := 0
var words := ""
var fading := 0.

func open(g) -> void:
	release()
	g.screen = "wick_glass"
	g.moving = false
	cleared = 0
	sweep = 0
	fading = 0
	words = ""
	if known(g): return
	# A small mask in pane coordinates. Dirty only the pixels swept by this
	# stroke. Keep the original metalwork visible around the beveled edges.
	var size := Vector2i(PANE.size / GRAIN)
	mist = Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var edge := mini(x,size.x-1-x)
			var top := mini(y,size.y-1-y)
			if edge < 6 and top < 6 and (edge < 2 or top < 2): continue
			var c := HAZE
			var fog := .64 + .055*sin(x*.19+y*.39) + .03*cos(x*.72-y*.16)
			var center := 1.-smoothstep(4.,16.,Vector2(x,y).distance_to(Vector2(8,42)))
			var rim := smoothstep(-.45,4.,float(mini(edge,top)))
			c.a = (fog + center*.24) * (.32 + rim*.68)
			c = c.lerp(Color("#91abbc",c.a),.47*(1.-float(x)/size.x))
			mist.set_pixel(x,y,c)
	pane = ImageTexture.create_from_image(mist)

func known(g) -> bool:
	return g.world.wick or g.world.lit

func can_visit(g) -> bool:
	return known(g) and not g.world.lit and g.room == "street" and g.local_spots.has("rack") and g.fit.carried(g.world)

func release() -> void:
	key_held = false
	rubbing = false

func close(g) -> void:
	release()
	g.choices("lamp_detail")
	g.focus = 2

func visit(g) -> void:
	if not can_visit(g): return
	release()
	g.screen = "walk"
	g.scene_walk.visit(g,"rack")

func wipe(g, point: Vector2) -> void:
	if known(g) or point.is_equal_approx(at): return
	var patch := Rect2(at,Vector2.ZERO).expand(point).grow(RADIUS).intersection(PANE)
	if not patch.has_area():
		at = point
		return
	var start := Vector2i(((patch.position-PANE.position)/GRAIN).floor())
	var end := Vector2i(((patch.end-PANE.position)/GRAIN).ceil())
	for y in range(start.y,end.y):
		for x in range(start.x,end.x):
			var c := mist.get_pixel(x,y)
			if c.a < .01: continue
			var p := PANE.position + (Vector2(x,y)+Vector2(.5,.5))*GRAIN
			var nearest := Geometry2D.get_closest_point_to_segment(p,at,point)
			var d := p.distance_to(nearest)
			if d >= RADIUS: continue
			var factor := smoothstep(17.,RADIUS,d)
			if factor >= c.a: continue
			if c.a >= .25 and factor < .25 and BAND.has_point(Vector2i(x,y)): cleared += 1
			c.a = factor
			mist.set_pixel(x,y,c)
	at = point
	pane.update(mist)
	# Reveal both the black fibres and the top of the socket. A tap or
	# polishing the sky reflected in the top pane can't settle this question.
	if cleared >= 166 and mist.get_pixel(8,42).a < .25:
		release()
		fading = 1.
		g.world.wick = true
		g.play_foley(g.landing.GLASS)
		g.persist()
	elif cleared > 18: words = "有一小撮黑线……再擦开些。"
	else: words = "上头映着天光。顺着灯罩，往下摸。"

func key(g,k:Key,down:bool) -> void:
	if not down:
		if key_held and k in [KEY_E,KEY_ENTER,KEY_SPACE]: release()
		return
	if k in [KEY_ESCAPE,KEY_Q]:
		close(g)
	elif k == KEY_F:
		visit(g)
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE] and not rubbing:
		if known(g):
			close(g)
			return
		key_held = true
		rubbing = true
		at = hand_at(sweep)

func hand_at(t:float) -> Vector2:
	return Vector2(735. - pingpong(t*212,171), 281. + 19.*sin(t*3.4+.1) + 31.*minf(t,1.))

func tick(g,dt:float) -> void:
	if fading > 0: fading = move_toward(fading,0.,dt*1.65)
	if not key_held: return
	sweep += minf(dt,.12)
	wipe(g,hand_at(sweep))

func pointer(g,event:InputEventMouse,p:Vector2) -> void:
	if event is InputEventMouseMotion:
		if rubbing and not key_held: wipe(g,p)
		return
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT: return
	if not event.pressed:
		if rubbing and not key_held:
			wipe(g,p)
			release()
		return
	if BACK.has_point(p):
		close(g)
	elif BENCH.has_point(p) and can_visit(g):
		visit(g)
	elif not known(g) and not key_held and PANE.grow(22).has_point(p):
		rubbing = true
		at = p

func draw(v,g) -> void:
	v.draw_texture_rect(g.landing.WATER,Rect2(0,0,960,540),false,Color("#9dbfbe"))
	Ink.mist(v,Rect2(0,0,864,540),Study.SHADE,Color(Study.SHADE,.21),true)
	v.draw_texture_rect(g.lamp_marks.BODY,LAMP,false)
	if not known(g) or fading > 0:
		var alpha := fading if known(g) else 1.
		v.draw_texture_rect(pane,PANE,false,Color(1,1,1,alpha))
		for i in 24:
			var spot := Vector2i(4+(i*i*109+3*i)%33,6+(i*i*5+i*7)%59)
			if mist.get_pixelv(spot).a < .5: continue
			var p := PANE.position + Vector2(spot)*GRAIN
			var r := 1.8 + (i % 4)*.84
			v.draw_arc(p,r,.2,2.86,13,Color("#345361",.64*alpha),1.3,true)
			v.draw_circle(p-Vector2(r*.31,r*.38),r*.39,Color("#fafff2",.94*alpha),true,-1,true)
		if rubbing:
			v.draw_arc(at,25,0,TAU,36,Study.CREAM,1.6,true)
	elif g.world.lit:
		Light.lantern(v,WICK,185)
		Light.wash(v,WICK-Vector2(0,18),Vector2(24,48),0,Color("#fff395e8"))
	else:
		for end in [-1,1]:
			v.draw_arc(WICK-Vector2(2,0),26,PI*.5*end-.71,PI*.5*end+.71,21,Study.GOLD,2,true)
	Ink.mist(v,Rect2(0,0,524,540),Color(Study.SHADE,.95),Color(Study.SHADE,0),true)
	Ink.mist(v,Rect2(0,385,960,155),Color(Study.SHADE,0),Study.SHADE)
	var title := "灯罩上的雾"
	var lines := "雾蒙蒙的。灯芯湿了吗？" if words.is_empty() else words
	if g.world.lit:
		title = "一豆灯火"
		lines = "灯芯结了个小花，火苗烧得正好。"
	elif g.world.wick:
		title = "干燥的灯芯"
		lines = "只有玻璃外面沾了水。里面的棉线还蓬着，能点。"
	v.label_text(Vector2(43,123),title,33,Study.GOLD,true)
	v.draw_line(Vector2(46,149),Vector2(150,149),Color(Study.GOLD,.65),1.3)
	v.draw_circle(Vector2(154,149),2.5,Study.GOLD,true,-1,true)
	var y := 201.
	for line in v.Voice.spoken_rows(v,lines,"",252,21):
		v.label_text(Vector2(44,y),line,21,Study.CREAM)
		y += 36
	if not known(g):
		v.label_text(Vector2(44,345),"在玻璃上拖动，擦开雾气",18,Study.MINT)
		v.label_text(Vector2(44,382),"或按住 E 擦拭",17,Study.MINT)
	Study.caption(v,BACK,"Esc   放回木托")
	if can_visit(g): Study.caption(v,BENCH,"F    去借用台",true)
