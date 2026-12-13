extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const NIGHT := Color("#0a2224")
const GOLD := Color("#ffe6a5")

# Two quiet waterlines at the bow, behind the timber and the people.
static func wake(v,b)->void:
	var base:=Vector2(752,364+b.wave()*.4)
	Ink.Light.wash(v,base,Vector2(260,57),.05,Color("#07292db8"))
	for i in 3:
		var beat:=sin(b.clock*1.48+i*1.9)
		var line:=Vector2(686+82*i+beat*6,383+i*6+b.wave()*.32)
		var span:=Vector2(58+14*beat,1.7)
		v.draw_line(line-span,line+span,Color("#fdedb47e"),1.2,true)

# Set a small footprint in the next reachable patch of wood. At the
# gunwale two separate brass pins rise and dip with the board and boat.
static func footing(v,b)->void:
	if b.resting or b.supporting:return
	var gap:float=b.daughter-b.father
	if b.father==b.JOIN.x:
		var elbow:Vector2=b.JOIN+Vector2(0,34)
		var tint:Color=Ink.GREEN if b.level() else GOLD
		Ink.Light.wash(v,elbow,Vector2(72,44),0.,Color(NIGHT,.90))
		for side in [-1,1]:
			var p:=elbow+Vector2(side*12,b.wave()*(.25 if side<0 else 1.))
			Ink.Light.wash(v,p,Vector2(23,20),0.,Color(tint,.30 if b.level() else .17))
			v.draw_line(p,p+Vector2(side*18,0),Ink.SHADOW,3.5,true)
			v.draw_line(p,p+Vector2(side*18,0),tint,1.6,true)
			Ink.drop(v,p,Ink.SHADOW,8.)
			Ink.drop(v,p,tint,6.5)
		if b.level():Ink.drop(v,elbow+Vector2(0,b.wave()*.61),Ink.GREEN,3.2)
	if gap>=35. and gap<=b.ARM:return
	var x:=minf(b.father+72.,b.FINISH+36.)
	var center:=Vector2(x,b.floor_y(x))
	Ink.Light.wash(v,center,Vector2(26,19),0.,Color("#ffb54480"))
	for side in [-1.,1.]:
		var instep:=center+Vector2(side*4.,side*3.8)
		var toe:=Vector2.from_angle(.15 if x<b.JOIN.x else 0.)
		v.draw_line(instep-toe*3.5,instep+toe*3.,Ink.SHADOW,5.5,true)
		v.draw_line(instep-toe*3.5,instep+toe*3.,GOLD,3.1,true)
		v.draw_circle(instep-toe*7.,1.7,GOLD,true,-1,true)

static func draw(v,b)->void:
	Art.mist(v,Rect2(0,0,960,106),Color(NIGHT,.9),Color(NIGHT,0.))
	Art.mist(v,Rect2(0,344,960,136),Color(NIGHT,0.),NIGHT)
	v.draw_rect(Rect2(0,480,960,60),NIGHT)
	Ink.heading(v,"搀爹走跳板",Vector2(132,45),GOLD)
	Ink.action(v,b.EXIT,"Esc","歇脚",false,v.CREAM)
	var line:String=b.words
	var gap:float=b.daughter-b.father
	var ready:bool=gap>=35. and gap<=b.ARM and not b.supporting
	var hint:="点脚印或按 ← → 走　　站稳后点爹的手"
	if ready:hint="点爹的手或按 E，接他走过来。"
	if b.father==b.JOIN.x and not b.supporting:
		hint="看板头和船边的两点金光，齐平时伸手。"
		if b.level() and ready:line="船沿齐了。爹，搭住我！"
		elif not b.level():ready=false
	if b.resting:line="两人都扶稳了。";hint="点一下，接着走。"
	if ready and not b.resting:
		var hand:=Vector2(b.father+14,b.floor_y(b.father)-44)
		Ink.Light.wash(v,hand,Vector2(24,19),0.,Color("#ffdb8399"))
		Ink.drop(v,hand,Ink.SHADOW,6.)
		Ink.drop(v,hand,GOLD,4.5)
	v.label_text(Vector2(32,467),line,21,v.CREAM,true)
	v.label_text(Vector2(34,507),hint,15,Color("#bdd5c9"))
	Ink.action(v,b.HAND,"E","接着走" if b.resting else "搭把手",ready,GOLD if ready or b.resting else Color("#b4c8bd"))
