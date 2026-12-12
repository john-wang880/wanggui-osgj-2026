extends RefCounted

# The three anchors lie on the binding below the body, the frayed end and
# the right pane. They dispatch to the same actions as the bag and keyboard.
const Ink := preload("res://town_chart_art.gd")
const Light := preload("res://room_light.gd")
const ReedMat := preload("res://cat_pounce.gd")
const TRAY := Rect2(102,63,756,361)
const EXIT := Rect2(811,21,123,46)
const ACTION := Rect2(724,457,212,62)
const SPOTS := [Vector2(441,327),Vector2(154,381),Vector2(442,228)]
const TAGS := [Rect2(635,247,126,43),Rect2(72,251,126,43),Rect2(632,114,126,43)]
const NAMES := ["灯底","绳端","灯芯"]
const SHADE := Color("#092221")
const GOLD := Color("#ffdd96")
const CREAM := Color("#fff2d2")
const MINT := Color("#caf5df")

static func seen(g, i: int) -> bool:
	match i:
		0: return g.world.identified
		1: return g.notes.has("fiber")
		2: return g.world.wick or g.world.lit
	return false

static func row_at(at: Vector2, current: int) -> int:
	if EXIT.has_point(at): return 3
	if ACTION.has_point(at): return current
	for i in 3:
		if TAGS[i].has_point(at) or SPOTS[i].distance_to(at) < 35: return i
	if Rect2(328,172,190,111).has_point(at): return 2
	if Rect2(326,74,196,255).has_point(at): return 0
	if Rect2(107,331,226,87).has_point(at): return 1
	if Rect2(320,294,277,83).has_point(at): return 0
	return -1

static func thought(g) -> String:
	match g.focus:
		0:
			if g.world.identified: return "那道月牙往左歪。爹说，这下认得出是咱家的了。"
			if g.world.get("lamp_pattern",false): return "带来的纸样，能和灯底那块补片合上吗？"
			return "我替爹修过一盏这样的灯，底下有块补片。"
		1:
			if seen(g,1): return "一面起毛，一面磨得发亮。绳子一直搭在哪儿？"
			if g.world.get("lamp_hemp",{}).get("felt",0) != 0: return "刚才摸过一面，捻过去，再摸摸另一面。"
			return "缚灯的绳子还牢牢的。托角这半截，却断了。"
		2:
			if g.world.lit: return "火苗稳稳的，映得玻璃上也有了一点亮。"
			if g.world.wick: return "灯芯还是干的，能点着。"
			return "玻璃上蒙了层雾。里面的灯芯，沾水没有？"
	return "把旧灯收好。还想看时，从行囊里取出来。"

static func mark(v, g, i: int) -> void:
	var p: Vector2 = SPOTS[i]
	var box: Rect2 = TAGS[i]
	var active: bool = i == g.focus
	var done := seen(g,i)
	var color := GOLD if active else (MINT if done else CREAM)
	var radius := 15. if active else 9.
	var tip := box.get_center() + Vector2(0,17)
	var route := PackedVector2Array([p + Vector2(0,-radius),tip])
	if i != 1:
		tip = box.get_center() - Vector2(44,0)
		var knee := Vector2(tip.x-35, tip.y)
		route = PackedVector2Array([p.move_toward(knee,radius),knee,tip])
	v.draw_polyline(route,Color(SHADE,.74),3.2,true)
	v.draw_polyline(route,color,1.35,true)
	v.draw_circle(p,radius,Color(SHADE,.83),true,-1,true)
	v.draw_arc(p,radius,0,TAU,32,color,1.65,true)
	if done:
		v.draw_polyline(PackedVector2Array([p+Vector2(-5,0),p+Vector2(-1,4),p+Vector2(5,-4)]),color,2,true)
	else:
		v.draw_circle(p,3.5,color,true,-1,true)
	if active:
		for side in 2:
			v.draw_arc(p,radius+5,side*PI-.7,side*PI+.7,16,GOLD,2,true)
	var center := box.get_center()
	Light.wash(v,center,Vector2(86,37),0,Color(SHADE,.97))
	Light.wash(v,center,Vector2(78,32),0,Color(SHADE,.9))
	v.center(center+Vector2(0,7),NAMES[i],22 if active else 19,color,true)
	if active:
		for side in [-1,1]:
			var q := center+Vector2(side*35,-1)
			v.draw_circle(q,2.4,GOLD,true,-1,true)

static func caption(v, box:Rect2, words:String, active:=false) -> void:
	var center := box.get_center()
	if active: Light.wash(v,center,Vector2(box.size.x,40),0,Color("#bd803455"))
	v.center(center+Vector2(0,7),words,19,GOLD if active else MINT,true)

static func draw(v,g) -> void:
	v.draw_texture_rect(ReedMat.MAT,Rect2(0,0,960,540),false,Color("#a1bbb0"))
	Ink.mist(v,Rect2(0,0,960,194),Color(SHADE,.96),Color(SHADE,0))
	Ink.mist(v,Rect2(0,241,960,213),Color(SHADE,0),Color(SHADE,.99))
	v.draw_rect(Rect2(0,454,960,86),SHADE)
	Light.wash(v,Vector2(444,359),Vector2(438,84),-.115,Color("#1e1814ea"))
	var shadow := TRAY
	shadow.position += Vector2(6,9)
	var trace = g.tray_trace
	v.draw_texture_rect(g.landing.FLOAT,shadow,false,Color(Color("#161e1b"),.56*(1.-trace.height)))
	v.draw_set_transform_matrix(trace.pose())
	v.draw_texture_rect(g.landing.FLOAT,TRAY,false)
	if g.world.lit:
		Light.lantern(v,SPOTS[2],152)
		Light.wash(v,SPOTS[2]-Vector2(1,12),Vector2(24,48),0,Color("#ffd27eb3"))
	v.draw_set_transform_matrix(Transform2D.IDENTITY)
	v.label_text(Vector2(36,57),"木托上的旧灯" if not g.world.identified else "爹的旧灯",31,CREAM,true)
	if trace.busy():
		trace.draw(v,g)
		return
	caption(v,EXIT,"Esc   收好",g.focus==3)
	for i in 3: mark(v,g,i)
	v.label_text(Vector2(37,458),thought(g),22,CREAM,true)
	if trace.available(g): trace.invite(v,g)
	else: v.label_text(Vector2(38,506),"点灯上的细处      /      ←  →   换一处",16,v.MINT)
	caption(v,ACTION,"E    "+str(g.menu_items()[g.focus]),true)
