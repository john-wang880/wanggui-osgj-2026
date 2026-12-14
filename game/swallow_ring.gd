extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const BUTTON:=Rect2(574,466,154,42)
const GOLD:=Color("#ffce6c")
const RED:=Color("#ff795c")
const BLUE:=Color("#182945")
const PALE:=Color("#ffeac0")
const READY:=Color("#9afbeb")
var tug:=preload("res://swallow_tug.gd").new()
var finger:=Vector2.ZERO

func available(g)->bool:
	return g.swatch.thread.made(g)

func tied(g)->bool:
	return g.world.get("swallow_on_ring",false)==true

# The handle is a separate target from the boards in the middle of the door.
const HOOK:=Vector2(268,899)
const HANDLE:=Rect2(248,879,42,50)

func nearby(g)->bool:
	return g.room=="home" and g.screen=="walk" and not g.hold and not g.minimap.expanded \
		and available(g) and g.hero.distance_squared_to(HOOK)<305.*305. \
		and Rect2(18,75,924,375).has_point((HOOK-g.cam)*g.zoom_factor)

func prompt(g)->Rect2:
	if not nearby(g) or g.scene_walk.destination.is_finite():return Rect2()
	if g.notes.has("swallow_on_ring") and not g.scene_walk.over_ring:return Rect2()
	var p:Vector2=(HOOK-g.cam)*g.zoom_factor
	return Rect2(p-Vector2(123,55),Vector2(114,35))

func hits(g,at:Vector2)->bool:
	return nearby(g) and (HANDLE.has_point(g.cam+at/g.zoom_factor) or prompt(g).has_point(at))

func lead(g)->void:
	var walk=g.scene_walk
	walk.stop();walk.hover_id=""
	walk.spot_id="exit";walk.by_wedge=true
	walk.route_to(g,g.local_spots.exit.p)

func invite(v,g)->void:
	var box:=prompt(g)
	if not box.has_area():return
	var knot:=box.end-Vector2(13,6)
	var at:Vector2=(HOOK-g.cam)*g.zoom_factor
	var cord:=PackedVector2Array([knot,knot+Vector2(6,12),at-Vector2(5,3)])
	v.draw_polyline(cord,Color("#3a1617"),4,true)
	v.draw_polyline(cord,RED,1.6,true)
	Ink.wash(v,box.get_center(),Vector2(93,32))
	Ink.action(v,box,"B","看门环" if tied(g) else "系上布燕",g.scene_walk.over_ring,PALE)
	Ink.drop(v,at,GOLD,5.)

func handle(v,g)->void:
	if not available(g):return
	v.draw_circle(HOOK+Vector2(1,2),10,Color("#43251b"),true,-1,true)
	v.draw_circle(HOOK,9,Color("#935c2d"),true,-1,true)
	v.draw_arc(HOOK,9,0,TAU,24,GOLD,1.6,true)
	v.draw_arc(HOOK+Vector2(0,4),6,.08,TAU,20,PALE,1.6,true)
	if tied(g):tag(v,g,HOOK,.35,-.23)

func change(g,d)->void:
	tug.reset()
	if tied(g):
		g.world.erase("swallow_on_ring")
		d.words="解下布燕，把线绕回指尖。"
	else:
		g.world["swallow_on_ring"]=true
		g.fact("swallow_on_ring")
		d.words="娘把红线紧了紧。两只燕子就挨在一起了。" if g.notes.has("paired_thread") and g.mother_walk.hand.joined(g) else "布燕挂上铜环。爹只要一推门，它就会飞起来。"
	g.scene_view.queue_redraw()
	g.play_foley(d.TAP)
	g.persist()

func rest(d)->Vector2:
	# Leave the wedge, its three stops and mother's paper accessible.
	var near:=Vector2(386,316)
	return Vector2(629,333) if near.distance_to(d.chip+Vector2(33,16))<103. else near

func begin(g,d,p:Vector2)->bool:
	if d.wind or not available(g):return false
	if BUTTON.has_point(p):
		change(g,d)
		return true
	if tied(g):
		if tug.duet.can_listen(g,d) and tug.duet.WEST.has_point(p):
			tug.duet.listen(g,d)
			return true
		if tug.duet.offered(g,d) and tug.duet.BUTTON.has_point(p):
			tug.duet.invite(g,d)
			return true
		if not d.shoulder and d.hand.is_empty() and tug.hint(d).has_point(p):
			tug.release_tail(g,d)
			return true
		return tug.start(d,p)
	if p.distance_to(rest(d))>54.:return false
	d.hand="silk"
	finger=p
	return true

func finish(g,d,p:Vector2)->void:
	d.hand=""
	if p.distance_to(d.ring())<=54.:change(g,d)
	else:d.words="手一松，布燕落回木地上。试着把线头搭上铜环。"

# The two printed birds are cut from the same piece the player stitched.
static func tag(v,g,at:Vector2,scale:float,tilt:float)->void:
	var tex:Texture2D=preload("res://dye_rack_art.gd").FLOWER_CLOTH
	var size:=tex.get_size()
	var pair:bool=g.notes.has("paired_thread")
	var red_left:bool=pair and g.world.get("thread_right",false)
	v.draw_set_transform(at,tilt,Vector2.ONE*scale)
	var cloth:=Rect2(-41,17,82,33)
	v.draw_rect(Rect2(-39,21,82,34),Color("#1c0d0a91"))
	v.draw_rect(cloth,BLUE)
	for i in (2 if pair else 1):
		var x:float=-37.+39.*i if pair else -18.
		var bird:=Vector2(.045 if i==0 else .705,.108)
		v.draw_texture_rect_region(tex,Rect2(x,20,36,27),Rect2(bird*size,Vector2(.248,.35)*size))
	v.draw_rect(cloth,Color("#ddb875"),false,1.5,true)
	for side in [-1,1]:
		var tone:=RED if pair and (side<0)==red_left else GOLD
		var cord:=PackedVector2Array([Vector2(0,0),Vector2(side*12,10),Vector2(side*34,17)])
		v.draw_polyline(cord,Color("#421f19"),5.,true)
		v.draw_polyline(cord,tone,2.5,true)
		for i in 5:
			var a:=Vector2(side*(3+7*i),47)
			v.draw_line(a,a+Vector2(side*4,0),tone,1.5,true)
		for i in 4:
			v.draw_line(Vector2(0,50),Vector2(side*(2+i),67-2*i),tone,1.8,true)
		v.draw_arc(Vector2(side*7,1),7,0,TAU,18,tone,2.,true)
	v.draw_circle(Vector2.ZERO,4.,PALE,true,-1,true)
	v.draw_circle(Vector2(0,52),4.,GOLD,true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g,d)->void:
	if not available(g):return
	if tied(g):
		tug.draw(v,g,d,self)
	elif d.hand=="silk":
		var at:Vector2=d.ring()
		var near:=finger.distance_to(at)<=54.
		v.draw_arc(at,42,0,TAU,48,READY if near else GOLD,2.5,true)
		tag(v,g,at+Vector2(0,19) if near else finger,1.,0.)
		Ink.wash(v,Vector2(393,340),Vector2(138,34),.92)
		v.center(Vector2(393,346),"松手系紧" if near else "把线头搭上铜环",18,READY if near else PALE,true)
	else:
		var at:=rest(d)
		Ink.Light.wash(v,at,Vector2(88,67),0.,Color(GOLD,.29))
		tag(v,g,at-Vector2(10,30),1.07,-.32)
		if not d.wind and d.hand=="":
			Ink.wash(v,at+Vector2(0,65),Vector2(119,29),.86)
			v.center(at+Vector2(0,71),"拖到铜环上",17,PALE,true)
	if not d.wind and d.hand=="":
		Ink.action(v,BUTTON,"B","解下布燕" if tied(g) else "系上布燕",false,PALE)
