extends RefCounted

const Seams:=preload("res://channel_seams.gd")
const WASH:=preload("res://room_light.gd")
const NOTE:="singing_stones"
const STEPS:="channel_steps"
const SONG:="channel_song"
const TEMPO:="channel_tempo"
const TIMES:="channel_times"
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
		var times:Array=g.world.get(TIMES,[])
		while times.size()<5:times.append(-1.)
		times[i]=t
		g.world[TIMES]=times
		g.skipping.bells.chime(SCALE[i],-12.)
		var n:=count(hits)
		if n>=3 and n>count(int(g.world.get(SONG,0))):
			g.world[SONG]=hits
			g.world[TEMPO]=times.duplicate()
			if not g.notes.has(NOTE):
				g.fact(NOTE)
				g.alert("爹补鞋时也这么敲。再往前，就是石嘴了。",2.)
			g.persist()
		return

static func bloom(v,p:Vector2,scale_:float)->void:
	# At the end of the ripple, subpixel petals around x=1000 can
	# collapse to identical float coordinates in the canvas triangulator.
	if scale_<.14:return
	v.draw_texture_rect(WASH.wash_texture(),Rect2(p-Vector2(19,14)*scale_,Vector2(38,28)*scale_),false,Color("#ffd97c9a"))
	for i in 5:
		var a:=Vector2.RIGHT.rotated(i*TAU/5.-.5)
		var b:=a.orthogonal()
		var petal:=PackedVector2Array()
		for xy in [Vector2(1,0),Vector2(5,2.8),Vector2(9,1.3),Vector2(8,0),Vector2(9,-1.3),Vector2(5,-2.8)]:
			petal.append(p+((a*xy.x+b*xy.y)*Vector2(1,.77))*scale_)
		v.draw_colored_polygon(petal,Color("#ffdf99") if i%2==0 else Color("#fff4cf"))
	v.draw_circle(p,2.*scale_,Color("#c45b38"),true,-1,true)

# The wet rim shrinks towards the drip at the moment it can be heard.
# The same cue gates the picture, Space, and the hit on the paving.
static func rim(v,i:int,t:float)->void:
	var p:Vector2=Seams.JOINTS[i]
	var dt:=t-Seams.time_at(i)
	var r:=17.+12.*(1.-smoothstep(-.61,.02,dt))+5.*smoothstep(.02,.46,dt)
	v.draw_texture_rect(WASH.wash_texture(),Rect2(p-Vector2(41,24),Vector2(82,48)),false,Color("#78fdecbb"))
	v.draw_set_transform(p,0.,Vector2(1.,.48))
	for start in [.11,PI+.11]:
		v.draw_arc(Vector2(0,1.2),r,start,start+PI-.22,18,Color("#113537bd"),4.,true)
		v.draw_arc(Vector2.ZERO,r,start,start+PI-.22,18,Color("#fffad2"),2.5,true)
	v.draw_set_transform(Vector2.ZERO)
	var drop:=p+Vector2(0,-14.+11.*smoothstep(-.48,.03,dt))
	v.draw_circle(drop,5.,Color("#1c4646"),true,-1,true)
	v.draw_circle(drop,3.6,Color("#f8fff0"),true,-1,true)
	v.draw_circle(drop+Vector2(0,1),2.,Color("#5ee9cf"),true,-1,true)
	v.draw_line(p-Vector2(12,0),p+Vector2(12,0),Color("#fff9cb"),2.,true)

static func aim(g,at:Vector2,i:int)->bool:
	if i<0:return false
	var pin:Vector2=(Seams.JOINTS[i]-g.cam)*g.zoom_factor
	return ((at-pin)/Vector2(32,23)).length_squared()<=1.

static func draw(v,g,t:float)->void:
	if t<g.Channel.MOUTH_TIME:
		var i:=cue(g)
		if i>=0:rim(v,i,t)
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

const OFF:=-2
const WAIT:=-1

# "Step" is a single footfall. Even if the button is held, this cannot
# cross the next joint. The normal walk is still interruptible.
static func cue(g)->int:
	if g.active!="float" or not chasing(g) or not g.scene_walk.pin_id.is_empty():return OFF
	if g.hold or g.handoff.dragging or g.punt.aboard(g) or g.greeting.reply.opened:return OFF
	if not Rect2(968,383,154,289).has_point(g.hero):return OFF
	var t:float=g.Channel.duration(g.Channel.NORTH)-g.float_left
	if t>=g.Channel.MOUTH_TIME:return OFF
	var hits:=int(g.world.get(STEPS,0))
	for i in Seams.JOINTS.size():
		var dt:=t-Seams.time_at(i)
		if dt<-.61:break
		if dt>.46 or hits&(1<<i):continue
		if g.hero.distance_to(foot(i))<118:return i
	return WAIT

static func foot(index:int)->Vector2:
	return Seams.JOINTS[index]+Vector2(10,0)

static func step(g)->bool:
	var i:=cue(g)
	if i==OFF:return false
	if i>=0:
		g.scene_walk.stop()
		g.scene_walk.route_to(g,foot(i))
	return true
