extends RefCounted

# The six impressions are derived from existing route progress. They never
# write to the save and only lead to places the child has identified.
const Ink:=preload("res://glance_ink.gd")
const MARKS:=["家","花","舟","桥","茶","火"]
const LINES:=[
	["晒网那天，爹抱着我钻进门，","说我也是一尾漏网的鱼。"],
	["爹浇花，我在底下接水。","风一吹，白花全落进了瓢里。"],
	["爹一敲船篷，我就敲回两下。","岸上的人只当落雨。"],
	["数到第四根石柱，爹总要停下来，","等我把水里的影子也数完。"],
	["茶伯隔着半条街也听得出壶开了。","爹跟他打赌，输过两回。"],
	["烘干了我的袖口，","爹才把自己那只湿袖子凑到炉火边。"],
]
const INK:=Color("#903b2c")
const PAPER:=Color("#fff1cf")
const CARD:=Rect2(226,48,508,444)
const BACK:=Rect2(576,422,126,48)
const GO:=Rect2(257,422,222,48)
const TURN:=[Rect2(241,185,56,73),Rect2(663,185,56,73)]
const SWIM:=Rect2(420,422,155,48)
var pear:=preload("res://pear_dipper.gd").new()
var fish:=preload("res://net_shadow.gd").new()
var bridge:=preload("res://bridge_mirror.gd").new()
var leaf:=-1

func memory(g):
	if leaf<0:return null
	match id_at(g,leaf):
		0:return fish
		1:return pear
		3:return bridge
	return null

func playing()->bool:
	return (leaf==0 and (fish.active or bridge.active)) or (leaf==1 and pear.active)

static func center(i:int)->Vector2:
	return Vector2(873+i*24,153)

static func seal(v,at:Vector2,id:int,scale_:float)->void:
	v.draw_set_transform(at,-.09+float(id%3)*.07,Vector2.ONE*scale_)
	v.draw_rect(Rect2(-10,-10,20,20),INK)
	v.draw_rect(Rect2(-8.7,-8.7,17.4,17.4),Color("#f8d598c4"),false,.8,true)
	v.center(Vector2(0,5),MARKS[id],14,PAPER,true)
	v.draw_set_transform(Vector2.ZERO)

func count_marked(g)->int:
	var s=g.wayslip
	return s.stage(g,s.route(g))

func id_at(g,i:int)->int:
	var s=g.wayslip
	return s.ROUTES[s.route(g)][i]

func earned(g,id:int)->bool:
	var s=g.wayslip
	if not s.has_paper(g) or s.secret(g).back(g):return false
	var index:int=s.ROUTES[s.route(g)].find(id)
	return index>=0 and index<count_marked(g)

func open(g,i:int)->void:
	g.scene_walk.stop()
	g.scene_walk.hover_id=""
	g.moving=false
	g.wayslip.matching.cancel()
	g.screen="wayside_look"
	leaf=i
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func close(g)->void:
	leaf=-1
	g.screen="walk"

func go(g)->void:
	var s=g.wayslip
	var id:=id_at(g,leaf)
	close(g)
	if g.room!=s.ROOMS[id]:
		g.alert("这一处在"+("茶铺里。" if s.ROOMS[id]=="tea" else "柳桥水街上。"),2.)
		return
	s.matching.approach(s,g,id,true)

func input(g,e:InputEvent)->bool:
	var s=g.wayslip
	if not s.opened(g) or g.hold or g.handoff.dragging or g.umbrella.dragging:return false
	var reading:bool=g.screen=="wayside_look" and leaf>=0
	if not reading and (g.screen!="walk" or s.secret(g).back(g)):return false
	if not reading and not (e is InputEventKey or e is InputEventMouseButton):return false
	var scene=memory(g) if reading else null
	if scene and scene.active:
		scene.input(g,e)
		return true
	var count:=count_marked(g)
	if count==0:return false
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if not reading:
			if k not in [KEY_COMMA,KEY_PERIOD]:return false
			open(g,count-1 if k==KEY_COMMA else 0)
		elif k==KEY_F and scene:scene.open(g)
		elif k in [KEY_ESCAPE,KEY_P,KEY_L]:close(g)
		elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:go(g)
		elif k in [KEY_LEFT,KEY_RIGHT,KEY_COMMA,KEY_PERIOD]:
			open(g,posmod(leaf+(-1 if k in [KEY_LEFT,KEY_COMMA] else 1),count))
		return true
	if e is InputEventMouseButton and e.pressed:
		var at:Vector2=g.renderer.make_input_local(e).position
		if not reading:
			if e.button_index!=MOUSE_BUTTON_LEFT:return false
			var here:Vector2=at-s.paper_offset(g)
			for i in count:
				if Rect2(center(i)-Vector2(12,15),Vector2(24,30)).has_point(here):
					open(g,i)
					return true
			return false
		if e.button_index==MOUSE_BUTTON_RIGHT:close(g)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if not CARD.has_point(at) or BACK.has_point(at):close(g)
			elif scene and (SWIM.has_point(at) or Rect2(299,112,362,215).has_point(at)):scene.open(g)
			elif GO.has_point(at):go(g)
			elif count>1:
				for i in 2:
					if TURN[i].has_point(at):open(g,posmod(leaf+(-1 if i==0 else 1),count))
		return true
	return reading

func draw(v,g)->void:
	var scene=memory(g)
	if scene and scene.active:
		scene.draw(v,g)
		return
	var s=g.wayslip
	var id:=id_at(g,leaf)
	var count:=count_marked(g)
	v.draw_rect(Rect2(0,0,960,540),Color("#06181cb8"))
	s.Ink.paper(v,s,CARD)
	v.center(Vector2(480,100),s.NAMES[id],24,s.PEN,true)
	for side in [-1.,1.]:
		var mid:=Vector2(480+side*110,91)
		Ink.drop(v,mid,INK,5.)
		v.draw_line(mid+Vector2(side*10,0),mid+Vector2(side*82,0),Color("#ab6c4990"),1.)
	var thread:bool=id==0 and s.carp.remembers(g) and not s.carp.found(g)
	s.vignette(v,id,Rect2(325,112,310,184) if thread else Rect2(299,112,362,215))
	seal(v,Vector2(606,269) if thread else Vector2(629,296),id,1.86)
	if thread:v.center(Vector2(480,317),"去门外的晾网架，找那根红绳。",17,INK,true)
	if count>1:
		for i in 2:
			var tip:Vector2=TURN[i].get_center()
			var d:=7. if i==0 else -7.
			v.draw_polyline(PackedVector2Array([tip+Vector2(d,-12),tip-Vector2(d,0),tip+Vector2(d,12)]),INK,2.1,true)
		for i in count:
			var x:=480.+(i-(count-1)*.5)*19.
			Ink.drop(v,Vector2(x,333),INK if i==leaf else Color("#b8835888"),5. if i==leaf else 3.)
	for i in 2:
		v.center(Vector2(480,368+29*i),LINES[id][i],19,s.PEN,true)
	v.draw_line(Vector2(265,418),Vector2(695,418),Color("#a87d565e"),1.)
	var near:bool=g.room==s.ROOMS[id]
	var action:="E  走回这一处" if near else ("在茶铺里" if s.ROOMS[id]=="tea" else "在柳桥水街")
	v.label_text(GO.position+Vector2(15,31),action,18,INK if near else s.PEN,true)
	if scene:v.center(SWIM.get_center()+Vector2(0,6),{0:"F  钻渔网",1:"F  接白花",3:"F  数倒影"}[id],18,INK,true)
	v.center(BACK.get_center()+Vector2(0,6),"Esc  收好",17,s.PEN,true)
