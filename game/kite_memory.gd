extends RefCounted

# Keep just the approach to the willow, in world coordinates. A later walk,
# or a restart, must not replace the flight Ma saw from her window.
const KEY:="kite_arc"
const MAX_SAMPLES:=22
const INTERVAL:=.075
const FALLBACK:=[Vector3(592,0,.05),Vector3(642,20,-.08),Vector3(723,56,-.2),Vector3(815,105,-.04)]
const ENTRY:=Rect2(365,10,215,49)
const Ink:=preload("res://glance_ink.gd")
const Sill:=preload("res://river_casement.gd")
const TIME:=3.2
var trail:=PackedVector3Array()
var delay:=0.
var active:=false
var found_at:=0.
var side:=0.
var seen:=false
var path:=PackedVector3Array()
var began:=0.

func clear()->void:
	trail.clear()
	delay=0.

func sample(x:float,height:float,tilt:float,dt:float)->void:
	delay-=dt
	if delay>0:return
	delay+=INTERVAL
	if trail.size()>=MAX_SAMPLES:trail.remove_at(0)
	trail.append(Vector3(x,height,tilt))

func save(g,height:float,tilt:float)->void:
	if trail.is_empty() or trail[-1].y<=105:trail.append(Vector3(g.hero.x,height,tilt))
	if trail.size()>=2:g.world[KEY]=trail.duplicate()
	clear()

func available(g,h)->bool:
	return g.notes.has("kite_span") and not h.signalling

func saved_path(g)->PackedVector3Array:
	var saved=g.world.get(KEY)
	if saved is PackedVector3Array and saved.size()>=2 and saved.size()<=MAX_SAMPLES+1:
		for p in saved:
			if not p.is_finite():return PackedVector3Array(FALLBACK)
		return saved
	return PackedVector3Array(FALLBACK)

func replay(g,h)->void:
	path=saved_path(g)
	began=h.age;active=true;seen=false
	h.words="";h.grip=false;h.sliding=false
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func pose(h)->Vector3:
	var f:=clampf((h.age-began)/TIME,0.,1.)*(path.size()-1)
	var i:=mini(floori(f),path.size()-2)
	var p:=path[i].lerp(path[i+1],f-i)
	var x:=692.+clampf((p.x-path[-1].x)*1.37,-500.,165.)
	return Vector3(x+h.far_shift(),282.-clampf(p.y,0.,144.)*1.2,clampf(p.z,-.3,.3))

func center(h)->Vector2:
	var p:=pose(h)
	return Vector2(p.x,p.y)

func clear_view(h)->bool:
	var p:=center(h)
	return not h.behind_wood(p) and not h.behind_wood(p-Vector2(18,0)) and not h.behind_wood(p+Vector2(18,0))

func look(g,h)->void:
	if seen or h.age-began<TIME or not clear_view(h):return
	found_at=h.age;seen=true;side=signf(h.lean)
	if not g.notes.has("kite_flower"):
		g.fact("kite_flower")
		g.play_foley(preload("res://assets/paper_rustle.wav"))
		g.persist()

func toggle(g,h)->void:
	if active:
		active=false;h.grip=false;h.sliding=false;h.words=""
	elif available(g,h):
		replay(g,h)

func line(h)->String:
	if seen:return "难怪娘一眼就认出了我。连肚子上的小花都看得清。"
	if h.age-began<TIME:return "那时候，娘一定就站在这儿。"
	if not clear_view(h):return "红尾巴停在木棂背后了。往旁边探一探。"
	return "这就是娘看见的纸燕。点一点它的肚子。"

func draw(v,g,h)->void:
	var sample_pos:=pose(h)
	var p:=Vector2(sample_pos.x,sample_pos.y)
	var tilt:=sample_pos.z
	var t:float=h.age-began
	var close:=smoothstep(0.,.54,h.age-found_at) if seen else 0.
	var width:=102.+48.*close
	p.y+=12.*close
	# The wind draws the flower out from behind the nearer post.
	p.x+=side*32.*close
	# The thread disappears behind the sill. The red streamers remain
	# visible on both sides of the wood even when the flower is hidden.
	var foot:=Vector2(p.x-106,428)
	var thread:=PackedVector2Array()
	for i in 14:
		var a:=i/13.
		thread.append(p.lerp(foot,a)+Vector2(-9.*sin(a*PI),0))
	v.draw_polyline(thread,Color("#4c301eab"),2.1,true)
	v.draw_polyline(thread,Color("#ffdfab"),1.1,true)
	for side in [-1.,1.]:
		var start:=p+Vector2(side*width*.33,width*.09).rotated(tilt)
		var tail:=PackedVector2Array()
		for i in 16:
			var a:=i/15.
			tail.append(start+Vector2((sin(t*4.-a*5.+side)*7.-17.)*a,46.*a))
		v.draw_polyline(tail,Color("#70271dd9"),4.5,true)
		v.draw_polyline(tail,Color("#d64324"),2.6,true)
	g.kite.body(v,p,width,tilt)
	if seen and close>.001:
		for i in 5:
			var a:=i*TAU/5.+tilt+.15
			v.draw_circle(p+Vector2.from_angle(a)*6.*close,4.25*close,Color("#ffe8a3"),true,-1,true)
		v.draw_circle(p,3.4*close,Color("#ac452c"),true,-1,true)
	elif not seen and t>=TIME and clear_view(h):
		Ink.ring(v,p,Color("#ffedb6"))

func heading(v,h)->void:
	if active:
		Ink.wash(v,ENTRY.get_center(),Vector2(124,36),.94)
		v.center(ENTRY.get_center()+Vector2(0,7),"娘眼里的柳桥",19,Sill.GOLD,true)
	else:
		Sill.command(v,h,ENTRY,"F","窗外的纸燕",Sill.GOLD)

# This invitation belongs to the kite on the bridge. Both legs use the
# normal walking route, so a new direction or a new destination cancels it.
func offers_walk(g)->bool:
	return not g.moving and not g.kite.steering() and not g.kite.mouse_hold and g.kite.winding==0 \
		and not g.scene_walk.destination.is_finite() and not g.walking_with_father() \
		and g.notes.has("kite_span") and not g.notes.has("kite_flower") and g.kite.can_take(g)

func tag(g)->Vector2:
	return g.drawn_hero+Vector2(110,-108)

func guide(v,g)->void:
	if not offers_walk(g):return
	var at:=tag(g)
	Ink.wash(v,at,Vector2(118,34),.96)
	var key:=at-Vector2(47,0)
	v.draw_rect(Rect2(key-Vector2(24,11),Vector2(48,22)),Color("#eacc91ac"),false,1.)
	v.center(key+Vector2(0,5),"Home",14,Sill.GOLD,true)
	v.center(at+Vector2(29,6),"回家看纸燕",17,Sill.PALE,true)

func follow(g,e:InputEvent)->bool:
	if e is InputEventKey:
		if e.echo or not e.pressed or e.keycode!=KEY_HOME:return false
	elif e is InputEventMouseButton:
		if not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
		var at:Vector2=g.cam+g.renderer.make_input_local(e).position/g.zoom_factor
		if not Rect2(tag(g)-Vector2(99,23),Vector2(198,46)).has_point(at):return false
	else:return false
	if not offers_walk(g):return false
	g.scene_walk.visit(g,"home")
	g.scene_walk.kite_visit=true
	return true

func arrive(g,walk)->void:
	var target:String=walk.spot_id
	walk.stop()
	g.interact()
	if target=="home" and g.room=="home" and g.screen=="walk" and g.local_spots.has("home_window"):
		walk.visit(g,"home_window")
		walk.kite_visit=true
	elif target=="home_window" and g.screen=="home_window" and available(g,g.home_window):
		replay(g,g.home_window)
