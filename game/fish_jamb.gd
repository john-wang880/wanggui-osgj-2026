extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
static var JAMB:Texture2D:
	get:return preload("res://painting_cache.gd").fetch("res://assets/fish_jamb.png")
const PHRASE:="背靠门框"
const BUTTON:=Rect2(528,17,132,42)
const EXIT:=Rect2(821,15,121,41)
const FEEL:=Rect2(742,469,188,48)
const EYES:=[Vector2(394,386),Vector2(523,306),Vector2(405,231),Vector2(545,82)]
const LENGTH:=[115.,136.,155.,180.]
const SONG:=[.75,.89,1.,1.335]
const READING:=[
	"门框上有几道浅浅的刻痕。最底下，露出一只眼睛。",
	"这么矮呀。那时我抱着门框，刚好够着门环。",
	"再长一截，就够得着爹挂在门后的笠帽了。",
	"下一尾呢？这儿只有木纹……再往上找找。",
	"一下子高了这么多？我伸直了腿，也够不到那儿。"
]
const CREAM:=Color("#fff2d4")
const WARM:=Color("#ffdd94")
const DARK:=Color("#25130d")
var memory:=preload("res://jamb_memory.gd").new()
var step:=0
var hover:=Vector2.INF
var tracing:=false
var last:=Vector2.ZERO
var source:="walk"
var focus:=-1

func available(g)->bool:
	return g.room=="home" and g.world.has("fish_height")

func invited(g)->bool:
	return available(g) and g.screen=="talk" and g.source=="mother" and g.speaker=="阿芸" and not g.lines.is_empty() and str(g.lines[0]).begins_with("你"+PHRASE)

func follow(g)->void:
	g.lines.clear();g.after="";g.screen="walk"
	g.greeting.reply.choose(g,"jamb")

func open(g)->void:
	if not available(g):return
	memory.leave(self)
	source=g.screen
	if source=="door_wedge":g.door_wedge.save(g)
	g.scene_walk.stop();g.moving=false
	step=clampi(int(g.world.get("fish_eyes",0)),0,EYES.size())
	focus=-1;tracing=false;hover=Vector2.INF
	g.screen="fish_jamb"

func leave(g)->void:
	tracing=false;g.screen=source;g.scene_view.queue_redraw()

func sound(g,i:int)->void:
	focus=i
	if step==i:
		step+=1
		g.world["fish_eyes"]=step
		g.persist()
	g.skipping.bells.chime(SONG[i],-13.)

# Sweep the fingertip, including the distance between sparse input events.
# A missed eye never takes away a mark the player has already found.
func sweep(g,a:Vector2,b:Vector2)->void:
	if step==EYES.size():
		for i in EYES.size():
			if b.distance_to(EYES[i])<26. and i!=focus:sound(g,i);break
		return
	while step<EYES.size():
		var eye:Vector2=EYES[step]
		var near:=Geometry2D.get_closest_point_to_segment(eye,a,b) if a!=b else a
		if near.distance_squared_to(eye)>31.*31.:break
		sound(g,step)
		a=near

func key(g,k:Key)->void:
	if memory.showing:memory.key(g,self,k);return
	if k==KEY_F:memory.open(g,self);return
	if k in [KEY_ESCAPE,KEY_Q]:leave(g)
	elif k in [KEY_SPACE,KEY_ENTER,KEY_E]:
		tracing=false
		sound(g,step if step<EYES.size() else (focus+1)%EYES.size())

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	hover=p
	if memory.showing:memory.pointer(g,self,e,p);return
	if e is InputEventMouseMotion:
		if tracing:sweep(g,last,p)
		last=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if tracing:sweep(g,last,p)
		tracing=false;return
	if EXIT.has_point(p):leave(g);return
	if FEEL.has_point(p):key(g,KEY_E);return
	if step==EYES.size() and memory.near_ring(p):memory.open(g,self);return
	last=p;tracing=true
	sweep(g,p,p)

# Pair a dark gutter with the sunlit lower lip of a shallow cut.
func scratch(v,a:Vector2,b:Vector2,c:Vector2,d:Vector2,weight:float,tone:Color)->void:
	var groove:=PackedVector2Array()
	var lip:=PackedVector2Array()
	for i in 21:
		var p:=a.bezier_interpolate(b,c,d,i*.05)
		p.y+=sin(i*2.4+a.x)*.29
		groove.append(p);lip.append(p+Vector2(0,weight*.82))
	v.draw_polyline(lip,Color("#ffda89",tone.a*.86),weight,true)
	v.draw_polyline(groove,tone,weight,true)

func carve(v,i:int,spot:=Vector2.INF,factor:=1.)->void:
	var p:Vector2=EYES[i] if not spot.is_finite() else spot
	var found:=i<step
	var waiting:=i==step
	var bright:=not spot.is_finite() and (i==focus or hover.distance_to(p)<31.)
	var wood:=Color("#492110",.87 if found else (.44 if waiting else .19))
	var size_:float=LENGTH[i]/150.*factor
	var dir:=1. if i%2==0 else -1.
	v.draw_set_transform(p,0.,Vector2(dir*size_,size_))
	scratch(v,Vector2(-43,4),Vector2(1,2),Vector2(82,6),Vector2(139,4),2.7,Color("#502105",.66 if found else .48))
	scratch(v,Vector2(-17,4),Vector2(23,-37),Vector2(79,-16),Vector2(104,4),2.2,wood)
	scratch(v,Vector2(-17,5),Vector2(10,34),Vector2(58,41),Vector2(104,4),2.4,wood)
	var tail:=Vector2(102,5)
	scratch(v,tail,Vector2(113,-5),Vector2(125,-11),Vector2(135,-12),2.,wood)
	scratch(v,tail,Vector2(112,17),Vector2(120,20),Vector2(133,23),1.9,wood)
	scratch(v,Vector2(135,-12),Vector2(121,7),Vector2(123,2),Vector2(133,23),2.,wood)
	if found:
		scratch(v,Vector2(7,-10),Vector2(29,-2),Vector2(20,17),Vector2(6,19),1.8,wood)
		scratch(v,Vector2(30,-15),Vector2(44,-34),Vector2(50,-24),Vector2(71,-12),1.7,wood)
		scratch(v,Vector2(39,9),Vector2(50,9),Vector2(57,15),Vector2(62,20),1.9,wood)
		for j in 4:
			v.draw_arc(Vector2(29+12*j,-3+j),6.,-.8,1.,8,wood,1.5,true)
		for j in 2:
			v.draw_arc(Vector2(69+11*j,10),5.,-.85,1.,8,wood,1.4,true)
	v.draw_set_transform(Vector2.ZERO)
	if waiting or (found and bright):
		Ink.Light.wash(v,p,Vector2(42,34),0,Color("#ffe7987c"))
		v.draw_arc(p,12.,.4,TAU-.4,26,Color("#4f2306"),2.8,true)
		v.draw_arc(p,12.,.4,TAU-.4,26,CREAM,1.2,true)
	if found or waiting:
		v.draw_circle(p,5.4*factor,Color("#371a0d"),true,-1,true)
		v.draw_circle(p-Vector2(1,1)*factor,2.1*factor,CREAM if bright or waiting else WARM,true,-1,true)
		if waiting:Ink.drop(v,p-Vector2(0,24),CREAM,5.)

func draw(v,g)->void:
	if memory.showing:memory.draw(v,self);return
	v.draw_texture_rect(JAMB,Rect2(0,0,960,540),false)
	for i in EYES.size():carve(v,i)
	if tracing and hover.is_finite():
		Ink.Light.wash(v,hover,Vector2(72,52),.3,Color("#ffe5a955"))
		v.draw_arc(hover,21.,.15,TAU-.55,32,Color(CREAM,.7),1.5,true)
	Mist.mist(v,Rect2(0,397,960,98),Color(DARK,0),Color(DARK,.94))
	Mist.mist(v,Rect2(0,495,960,45),Color(DARK,.94),DARK)
	Ink.wash(v,Vector2(923,30),Vector2(172,74),.93)
	Ink.action(v,EXIT,"Esc","退开",EXIT.has_point(hover),CREAM)
	Ink.wash(v,Vector2(52,25),Vector2(214,81),.94)
	v.label_text(Vector2(30,43),"门框上的鱼",23,CREAM,true)
	var all_found:=step==EYES.size()
	Ink.drop(v,Vector2(34,462),WARM,5.)
	var words:String=READING[step]
	if all_found:
		memory.prompt(v,self)
		if g.world.get(memory.NOTE,false):words="原来我比爹高过一回。"
	v.label_text(Vector2(51,470),words,20,CREAM,true)
	v.label_text(Vector2(33,512),"点一只鱼眼，听它的声音。" if all_found else "从下往上，顺着木纹摸一摸鱼眼。",16,WARM,true)
	Ink.action(v,FEEL,"E","再听一遍" if all_found else "摸一摸",FEEL.has_point(hover),WARM)
