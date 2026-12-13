extends RefCounted

const Ink := preload("res://town_chart_art.gd")
const PARCHMENT := Color("#ffedc6")
const WATER := Color("#adede0")
const INK := Color("#092522")
const HONEY := Color("#ffda89")
const HINT := Rect2(714,478,116,48)
const CLOSE := Rect2(840,478,98,48)
const HOOK := Rect2(291,478,163,48)
const NET := Rect2(461,478,173,48)

static func key_at(lamp, p:Vector2) -> Key:
	if CLOSE.has_point(p): return KEY_ESCAPE
	if lamp.pulling or lamp.wave.aiming or lamp.wave.flight < 1: return KEY_NONE
	if HINT.has_point(p) and lamp.movement != "shore": return KEY_H
	if lamp.method == "look":
		if HOOK.has_point(p): return KEY_F
		if NET.has_point(p): return KEY_O
	return KEY_NONE

static func button(v, lamp, box: Rect2, key: String, words: String, color: Color) -> void:
	var at := box.position + Vector2(21,24)
	var hover := box.has_point(lamp.hover)
	var radius := 19 if key == "Esc" else 16
	v.draw_circle(at,radius,color if hover else Color(INK,.86),true,-1,true)
	v.draw_arc(at,radius,.18,TAU-.18,44,color,1.4,true)
	v.draw_circle(at+Vector2(radius,0),2,color,true,-1,true)
	v.center(at+Vector2(0,5),key,14 if key == "Esc" else 17,INK if hover else color)
	v.label_text(at+Vector2(29,6),words,17,PARCHMENT if hover else color)

static func mark(v, at: Vector2, selected: bool, age: float) -> void:
	if not selected:
		var p := at-Vector2(0,21+sin(age*2)*2)
		v.draw_circle(p,5,Color(INK,.7),true,-1,true)
		v.draw_circle(p,3,PARCHMENT,true,-1,true)
		return
	var r := 19. + sin(age*2.)*1.4
	for i in 2:
		var start := PI*i - .97
		v.draw_arc(at,r,start,start+1.94,24,INK,4,true)
		v.draw_arc(at,r,start,start+1.94,24,HONEY,2,true)
		var tip := at + Vector2(0,(1-2*i)*(r+6))
		v.draw_colored_polygon(PackedVector2Array([tip+Vector2(0,-5),tip+Vector2(3,0),tip+Vector2(0,5),tip-Vector2(3,0)]),HONEY)

static func draw(v,g,lamp,free:float,base:Vector2,hoop:Vector2) -> void:
	var net: bool = g.world.get("landing_in_net", false) and lamp.method == "scoop"
	var wave = lamp.wave
	wave.draw(v,g)
	if lamp.movement.is_empty() and not lamp.pulling and not wave.aiming and wave.flight >= 1:
		if net:
			mark(v,v.hoop_at(PI,hoop),true,g.age)
		else:
			for i in 3:
				if i == 0 and free > 0 and lamp.pick != 0: continue
				var at: Vector2 = wave.FORK if i == 0 and wave.available(g) else v.lamp_part(i,free,base)
				mark(v,at,lamp.pick == i,g.age)
	Ink.mist(v,Rect2(0,319,960,91),Color(INK,0),Color(INK,.85))
	Ink.mist(v,Rect2(0,410,960,48),Color(INK,.85),Color(INK,.97))
	Ink.mist(v,Rect2(0,458,960,82),Color(INK,.97),INK)
	var title: String = lamp.caption(g)
	var place := "西渡  /  低木阶" if lamp.method != "scoop" else "西渡  /  竹圈兜网"
	if lamp.pulling: title = "拨开浮枝" if lamp.pick == 0 else "往岸边拖"
	var pushing:bool=lamp.pushing()
	var ready:bool=pushing and lamp.pull_amount>=lamp.OVER_HOOP
	if pushing:title="松手入网" if ready else "往竹圈里送"
	if lamp.movement == "shore": title = "灯上岸了"
	if wave.aiming or wave.flight < 1: title = "掬一捧水"
	v.label_text(Vector2(37,409),title,25,HONEY,true)
	var x: float = v.SERIF.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x + 58
	v.draw_line(Vector2(x,400),Vector2(x+52,400),Color(HONEY,.72),1)
	v.draw_circle(Vector2(x+55,400),2,HONEY,true,-1,true)
	v.label_text(Vector2(x+69,406),place,15,Color("#c6e1cf"))
	var words: String = lamp.words if lamp.hint == 0 else lamp.clue(g)
	if wave.aiming:
		words = "松手，就在这儿！" if wave.on_fork() else "让水珠落进靠岸的枝叉，松手泼出去。"
		if wave.waiting:words = "点一下，就在这儿！" if wave.on_fork() else "水在手心里。点一下横枝靠岸的叉口。"
	elif wave.flight < 1:
		words = ""
	elif words.is_empty():
		if net: words = "网口沉下去了。沈娘在上头攥着另一截绳。"
		elif free > 0: words = "枝梢贴了岸。木托转了半圈，侧面露出一只铁环。"
		elif lamp.method == "look": words = "指尖还差半臂。浮枝卡在板边，泼一捧水试试？"
		else: words = "水一涌，枝叉就在木托边磕一下。"
	if ready:words="沈娘压低了竹圈：「就这儿，撤竿！」"
	v.label_text(Vector2(37,451),words,20,PARCHMENT)
	var controls := "A / D   换一处      R   细看      E   动手"
	if lamp.method == "hook": controls += "         或按住枝叉、侧环往左拖"
	if lamp.method=="scoop" and free>0 and not net:controls+="         或拖住右边的木板往左送"
	if net: controls = "点竹圈前沿或按 E    和沈娘一起收缆"
	if lamp.method == "look":
		controls = "A / D   换一处     R   细看"
		if wave.available(g): controls = "点或拖水圈  /  按住空格"
		if not wave.aiming and wave.flight >= 1:
			button(v,lamp,HOOK,"F","用随身长钩" if g.world.hook else "去台边借钩",HONEY)
			button(v,lamp,NET,"O","去桩边收网" if g.world.get("landing_in_net",false) else "去桩边兜网",WATER)
	if wave.aiming: controls = "松开空格   泼水" if wave.keyboard else "松开鼠标   泼水"
	if wave.waiting: controls = "再点水圈   放下"
	if wave.flight < 1: controls = ""
	if lamp.pulling: controls = "拖到岸边，松手"
	if pushing:controls="松手   撤竿" if ready else "往左送，等沈娘开口"
	if lamp.movement == "shore": controls = "E   看看上岸的灯"
	v.label_text(Vector2(37,508),controls,16,v.MINT)
	if not lamp.pulling and not wave.aiming and wave.flight >= 1 and lamp.movement != "shore":
		button(v,lamp,HINT,"H","想一想",WATER)
	button(v,lamp,CLOSE,"Esc","起身",v.MINT)
