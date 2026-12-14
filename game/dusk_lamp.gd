extends Node2D

const EMBER := preload("res://assets/ember.tres")
const TITLE_LAMP := preload("res://assets/lamp_title.webp")
const FerryView := preload("res://home_window.gd")
const AMBER := Color("#ffdc8b")
const COLD := Color("#b2e8d8")
const HOME := Vector2(600,370)
var notes:=preload("res://water_notes.gd").new()
var tow:=preload("res://lamplight.gd").new()
var age := 0.
var last := -1
var touch := Vector2.ZERO
var ripple := 2.
var surge := 0.

func _init() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func advance(g,dt:float) -> void:
	if g.screen!="title":
		if visible:tow.reset()
		visible=false
		return
	visible=true
	age+=minf(dt,.1)
	if notes.open:notes.echo.advance(g,notes,minf(dt,.1))
	else:tow.tick(g,self,minf(dt,.1))
	ripple+=dt
	surge=maxf(0.,surge-dt)
	var frame:=floori(age*24.)
	if frame!=last:
		last=frame
		queue_redraw()

func float_at() -> Vector2:
	if notes.open:return Vector2(731.+3.*cos(age),397.+1.3*sin(age*1.3))
	if tow.position==Vector2.ZERO:return idle_at()
	return tow.position+Vector2(0,1.2*sin(age*1.57))

func idle_at() -> Vector2:
	return HOME+Vector2(11.*sin(age*.43),2.1*sin(age*1.57)-surge*3.)

func splash(g,at:Vector2) -> void:
	if at.x<404 or at.y<maxf(202,278-at.x*.068):return
	if at.distance_to(float_at()-Vector2(0,24))<65:
		surge=1.6
		touch=float_at()
		g.play_foley(preload("res://assets/lamp_glass.wav"))
	else:
		touch=at
		if ripple>.24:g.play_foley(preload("res://assets/water_dip.wav"))
	ripple=0.
	queue_redraw()

static func halo(v,at:Vector2,size:Vector2,alpha:float) -> void:
	v.draw_texture_rect(EMBER,Rect2(at-size*.5,size),false,Color(1.,1.,1.,alpha))

func ring(at:Vector2,radius:float,alpha:float,hue:Color) -> void:
	draw_set_transform(at,0,Vector2(1.,.24))
	draw_arc(Vector2.ZERO,radius,.23,PI-.09,29,Color(hue,alpha),1.7,true)
	draw_arc(Vector2.ZERO,radius,PI+.47,TAU-.2,23,Color(hue,alpha*.7),1.4,true)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var point:=float_at()
	var glow:=.78+.05*sin(age*6.7)+.03*cos(age*13.)+surge*.13
	for i in 3:
		var t:=fposmod(age*.26+i/3.,1.)
		ring(point+Vector2(-13.*t,1),53.+74.*t,(1.-t)*.63,AMBER)
	if ripple<1.6:
		for i in 2:
			var t:=clampf((ripple-.18*i)/1.35,0,1)
			if t>0:ring(touch,6+80.*sqrt(t),(1.-t)*.87,COLD)
	# Follow the lamp with a broken, inverted reflection. Only the narrow
	# strip beneath the raft moves, the rest of the painted water is static.
	var size_:=TITLE_LAMP.get_size()
	for i in 11:
		var t:=float(i)/11.
		var drift:=sin(age*2.+i*.75)*(2.+9.*t)
		var source:=Rect2(0,(800.-70.*i)*size_.y/867.,size_.x,70.*size_.y/867.)
		var band:=Rect2(point+Vector2(-74.+drift,4.+i*4.4),Vector2(148,-4.))
		draw_texture_rect_region(TITLE_LAMP,band,source,Color(.56,.61,.64,.65-.48*t))
	halo(self,point+Vector2(-6,39),Vector2(111,158),glow*.47)
	var glints:=PackedVector2Array()
	for i in 32:
		var u:=i/32.
		var p:=point+Vector2(-5.+sin(i*31.+age)*(.5+u)*16.+7.*cos(i*15.+age*.8),9.+u*115.+4.*sin(i*11.+age*2.))
		var length:=(1.-u*.64)*(1.+sin(i*14.+age*2.))*6.+1.
		glints.append(p-Vector2(length,.43*cos(i)))
		glints.append(p+Vector2(length,.43*cos(i)))
		if i%8==7:
			draw_multiline(glints,Color(AMBER,glow*(.89-.8*u)),1.15,true)
			glints.clear()
	draw_set_transform(point,sin(age*1.63)*.025)
	draw_texture_rect(TITLE_LAMP,Rect2(-74,-65,148,71),false,Color("#dad6c6"))
	halo(self,Vector2(-7,-35),Vector2(157,147),glow*.57)
	halo(self,Vector2(-7,-35),Vector2(47,56),glow)
	halo(self,Vector2(-7,-34),Vector2(17,35),1.)
	draw_set_transform(Vector2.ZERO)
	var motes:=PackedVector2Array()
	for i in 18:
		var phase:=fposmod(age*.086+i*.38196,1.)
		var p:=Vector2(415.+fposmod(i*213.,510.),125.+fposmod(137.*i,303.))
		p+=Vector2(19.*sin(age*.56+i*4.),-phase*43.)
		var light:=sin(PI*phase)
		halo(self,p,Vector2(11,11),light*.55)
		if light>.36:motes.append(p)
	for p in motes:draw_circle(p,1.,AMBER,true,-1,true)
	if notes.open:
		notes.draw(self)
		return
	preload("res://moon_leaf.gd").water(self)
	tow.draw(self)
