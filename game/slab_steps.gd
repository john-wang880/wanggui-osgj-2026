extends RefCounted

const Seams:=preload("res://channel_seams.gd")
const WASH:=preload("res://room_light.gd")
const NOTE:="singing_stones"
const STEPS:="channel_steps"
const SONG:="channel_song"
const SCALE:=[.75,.84185,1.,1.123,1.26]

static func chasing(g)->bool:
	return g.room=="street" and g.screen=="walk" and g.world.drift=="moving" \
		and g.Channel.course(g)==g.Channel.NORTH and not g.minimap.expanded

static func count(steps:int)->int:
	var n:=0
	for i in Seams.JOINTS.size():
		if steps&(1<<i):n+=1
	return n

static func tick(g)->void:
	if not chasing(g):return
	var t:float=g.Channel.duration(g.Channel.NORTH)-g.float_left
	if t<g.Channel.ENTRY_TIME or t>=g.Channel.MOUTH_TIME:return
	var hits:=int(g.world.get(STEPS,0))
	for i in Seams.JOINTS.size():
		if hits&(1<<i):continue
		var dt:=t-Seams.time_at(i)
		if dt<-.33 or dt>.73:continue
		var gap:Vector2=(g.hero-Seams.JOINTS[i])/Vector2(31,21)
		if gap.length_squared()>1.:continue
		hits|=1<<i
		g.world[STEPS]=hits
		g.skipping.bells.chime(SCALE[i],-12.)
		var n:=count(hits)
		if n>=3 and n>count(int(g.world.get(SONG,0))):
			g.world[SONG]=hits
			if not g.notes.has(NOTE):
				g.fact(NOTE)
				g.alert("爹补鞋时也这么敲。再往前，就是石嘴了。",2.)
			g.persist()
		return

static func bloom(v,p:Vector2,scale_:float)->void:
	v.draw_texture_rect(WASH.wash_texture(),Rect2(p-Vector2(19,14)*scale_,Vector2(38,28)*scale_),false,Color("#ffd97c9a"))
	for i in 5:
		var a:=Vector2.RIGHT.rotated(i*TAU/5.-.5)
		var b:=a.orthogonal()
		var petal:=PackedVector2Array()
		for xy in [Vector2(1,0),Vector2(5,2.8),Vector2(9,1.3),Vector2(8,0),Vector2(9,-1.3),Vector2(5,-2.8)]:
			petal.append(p+((a*xy.x+b*xy.y)*Vector2(1,.77))*scale_)
		v.draw_colored_polygon(petal,Color("#ffdf99") if i%2==0 else Color("#fff4cf"))
	v.draw_circle(p,2.*scale_,Color("#c45b38"),true,-1,true)

static func draw(v,g,t:float)->void:
	var hits:=int(g.world.get(STEPS,0))
	if hits==0 or t>=9.:return
	for i in Seams.JOINTS.size():
		if (hits&(1<<i))==0:continue
		var at:Vector2=Seams.JOINTS[i]
		var age:=t-Seams.time_at(i)
		var side:=-1. if i%2==0 else 1.
		var offset:=Vector2(side*24,-3)
		var size_:=(1.-smoothstep(7.76,9.,t))*(1.+.36*(1.-smoothstep(.0,.91,age)))
		var foot:=at+offset
		bloom(v,foot,size_)
		if age<1.:
			var wave:=smoothstep(-.33,1.,age)
			v.draw_arc(at,16.+wave*17,.2,2.94,22,Color("#fffbd1",1.-wave),1.8,true)

static func sketch(v,g,r:Rect2)->void:
	v.draw_texture_rect(g.piling.PAPER,r,false)
	var best:=int(g.world.get(SONG,0))
	for i in 5:
		var p:=r.position+r.size*Vector2(.16+.17*i,.66-.08*i)
		var slab:=Rect2(p-r.size*Vector2(.08,.16),r.size*Vector2(.16,.32))
		v.draw_texture_rect_region(v.STREET,slab,Rect2(644+i*40,482,38,52),Color("#86a9a6"))
		if best&(1<<i):bloom(v,p,r.size.x*.007)
