extends RefCounted

static var SCENE:Texture2D:
	get:return preload("res://painting_cache.gd").fetch("res://assets/fish_shoulders.png")
const KNOCK:=preload("res://assets/knock.wav")
const Ink:=preload("res://glance_ink.gd")
const TINT:=Color("#ffc875")
const RING:=Vector2(143,289)
const MOMENT:=Rect2(570,470,163,48)
const TIP:=Vector2(298,68)
const END:=Vector2(210,68)
const NOTE:="on_shoulders"
var showing:=false
var progress:=0.
var quiet:=false

func open(g,j)->void:
	if j.step<j.EYES.size():return
	showing=true;quiet=false;j.tracing=false
	progress=1. if g.world.get(NOTE,false) else 0.
	g.play_foley(KNOCK)

func leave(j)->void:
	showing=false;quiet=false;j.tracing=false

func near_ring(at:Vector2)->bool:
	return MOMENT.has_point(at) or at.distance_squared_to(RING)<=59.*59.

func prompt(v,j)->void:
	var hot:=near_ring(j.hover)
	Ink.Light.wash(v,RING,Vector2(76,81),0,Color(TINT,.42 if hot else .17))
	v.draw_arc(RING,53.,.4,TAU-.4,42,Color("#532015"),2.8,true)
	v.draw_arc(RING,53.,.4,TAU-.4,42,j.CREAM if hot else j.WARM,1.3,true)
	Ink.drop(v,RING+Vector2(53,0),j.CREAM,6.)
	Ink.action(v,MOMENT,"F","叩门环",hot,j.WARM)

func mark(g,j,t:float)->void:
	if progress==1.:return
	progress=clampf(t,progress,1.)
	if progress==1.:
		j.tracing=false
		g.world[NOTE]=true
		g.skipping.bells.chime(j.SONG.back(),-10.)
		g.persist()

func key(g,j,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q,KEY_F]:leave(j)
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		if progress<1.:mark(g,j,1.)
		else:quiet=not quiet

func slide(g,j,p:Vector2)->void:
	if absf(p.y-TIP.y)>36.:j.tracing=false;return
	mark(g,j,(TIP.x-p.x)/(TIP.x-END.x))

func pointer(g,j,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if j.tracing:slide(g,j,p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if j.tracing:slide(g,j,p)
		j.tracing=false
		return
	if quiet:quiet=false
	elif j.EXIT.has_point(p):leave(j)
	elif j.FEEL.has_point(p):key(g,j,KEY_E)
	elif progress==1.:quiet=true
	elif p.distance_to(TIP.lerp(END,progress))<32. or p.distance_to(TIP)<29.:j.tracing=true

func draw(v,j)->void:
	v.draw_texture_rect(SCENE,Rect2(0,0,960,540),false)
	var tip:=TIP.lerp(END,progress)
	if progress==1.:
		j.carve(v,3,Vector2(285,66),.47)
	else:
		if progress>0.:
			v.draw_line(TIP+Vector2.DOWN,tip+Vector2.DOWN,Color("#ffce7d"),2.,true)
			v.draw_line(TIP,tip,Color("#562404"),1.6,true)
		Ink.Light.wash(v,tip,Vector2(33,31),0.,Color(TINT,.46))
		v.draw_arc(tip,10.,.24,TAU-.24,24,Color("#45250f"),2.7,true)
		v.draw_arc(tip,10.,.24,TAU-.24,24,j.CREAM,1.3,true)
		if not j.tracing:
			for i in 3:Ink.drop(v,tip.lerp(END,(i+1)*.24),j.CREAM,4.-i*.55)
	if quiet:return
	j.Mist.mist(v,Rect2(0,413,960,115),Color(j.DARK,0),Color(j.DARK,.96))
	j.Mist.mist(v,Rect2(0,528,960,12),Color(j.DARK,.96),j.DARK)
	Ink.wash(v,Vector2(915,29),Vector2(159,69),.92)
	Ink.action(v,j.EXIT,"Esc","回去",j.EXIT.has_point(j.hover),j.CREAM)
	var done:=progress==1.
	v.label_text(Vector2(34,474),"「高了。高出爹整整一个阿澄。」" if done else "「爹，我比你高了吧？就画在这儿！」",21,j.CREAM,true)
	v.label_text(Vector2(36,511),"爹那天一直笑。我坐在他肩上，一颠一颠的。" if done else "从阿澄指尖往左划，给她量一次身高。",16,j.WARM,true)
	Ink.action(v,j.FEEL,"E","静静看" if done else "画一道",j.FEEL.has_point(j.hover),j.WARM)
