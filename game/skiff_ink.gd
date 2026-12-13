extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Chart := preload("res://town_chart_art.gd")
const WATER := Color("#0a2425")
const MOON := Color("#fff4cb")
const ATLAS := Rect2(232,16,127,36)
const HOLD := Rect2(683,16,116,36)
const PASS := 4
const SITES := [0,1,PASS,2]
const CANAL := [PASS,3]
const NUDGE := [Vector2(-69,-18),Vector2(-9,-48),Vector2(50,-54),Vector2(-91,1)]

const TIE := ["西渡靠岸","南市靠岸","芦湾靠岸","纸坊靠岸"]
var bend := preload("res://skiff_bend.gd").new()
var shoal := Vector2.INF
var focus := -1
var showing := false
var pointer := Vector2.INF

func clear() -> void:
	bend.reset()
	showing = false
	shoal = Vector2.INF
	focus = -1
	pointer = Vector2.INF

func toggle(g,b) -> void:
	if b.deck.grip!=0 or b.sail.dragging or b.course.tracing or b.post.dragging or b.post.pulling: return
	if b.deck.close: b.deck.switch(g)
	bend.reset()
	shoal = Vector2.INF
	showing = not showing
	focus = -1
	pointer = Vector2.INF
	if showing and b.fetching_shen:focus = PASS if b.inside_reach else 0

func sites(b) -> Array:
	return CANAL if b.inside_reach else SITES

func name_of(b,site:int) -> String:
	if site==PASS: return "回三岔水" if b.inside_reach else "碎纸汊口"
	return b.NAMES[site]

func target(b,site:int) -> Vector2:
	return b.gate() if site==PASS else b.BERTHS[site]

func pin(b,site:int) -> Vector2:
	if site==PASS: return b.gate()
	return b.PIER_ART[site].get_center()

func tag(b,site:int) -> Rect2:
	var delta:Vector2 = (Vector2(26,-49) if b.inside_reach else Vector2(-75,0)) if site==PASS else NUDGE[site]
	return Rect2(pin(b,site)+delta-Vector2(56,17),Vector2(112,34))

func site_at(b,at:Vector2) -> int:
	if not at.is_finite() or at.y<55 or at.y>450: return -1
	if showing and b.deck.scale_factor==1.:
		for i in sites(b):
			if tag(b,i).has_point(at): return i
	var wet:Vector2=b.deck.camera(b).affine_inverse()*at
	if wet.distance_squared_to(b.gate())<33*33: return PASS
	for i in b.visible_berths():
		if b.PIER_ART[i].has_point(wet) or wet.distance_squared_to(b.BERTHS[i])<52*52: return i
	return -1

func choose(g,b,site:int) -> void:
	if site==PASS and b.at_gate():
		b.enter_channel(g)
		return
	if site==b.nearby():
		clear()
		b.land(g)
		return
	var goal := target(b,site)
	if not b.inside_reach:
		clear()
		b.head_for(goal)
		return
	var distance:float = b.pos.distance_to(goal)
	# Only a course chosen on the chart is previewed. Free rowing and the
	# player's traced strokes keep their existing shallow-water behaviour.
	for i in range(1,ceili(distance/4.)):
		var step:Vector2 = b.pos.move_toward(goal,i*4.)
		if Geometry2D.is_point_in_polygon(step,b.Reach.shoal):
			b.brake(g)
			if b.sail.raised:
				b.words="风会把帆推向浅滩。按 F 收帆，再用双桨绕个弯。"
				return
			showing = true
			focus = site
			shoal = step
			return
	clear()
	b.head_for(goal)

func navigate(g,b,k:Key) -> bool:
	if not showing: return false
	if shoal.is_finite():
		if bend.shift(b,k):return true
		if k in [KEY_ENTER,KEY_E] and bend.clear_path:
			if not bend.dragging:bend.start(b)
			return true
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		shoal = Vector2.INF
		var options := sites(b)
		var prev := options.find(focus)
		var direction := -1 if k in [KEY_LEFT,KEY_A] else 1
		if prev<0: prev = maxi(0,options.find(b.nearby()))
		focus = options[posmod(prev+direction,options.size())]
		pointer=Vector2.INF
		return true
	if k in [KEY_ENTER,KEY_E] and focus>=0:
		if shoal.is_finite():clear()
		else:choose(g,b,focus)
		return true
	return false

func map_click(g,b,at:Vector2) -> bool:
	if ATLAS.has_point(at):
		toggle(g,b)
		return true
	if showing and focus>=0 and b.LAND.has_point(at):
		if shoal.is_finite():clear()
		else:choose(g,b,focus)
		return true
	if not showing or b.deck.scale_factor!=1. or at.y<55 or at.y>450: return false
	var site := site_at(b,at)
	if site<0:
		clear()
		return false
	if site==b.nearby() or (site==PASS and b.at_gate()):
		clear()
		b.words="船已经到了。按 E 就能进汊。" if site==PASS else "船已经到了。按 E 就能靠岸。"
	else: choose(g,b,site)
	return true

func marks(v,b) -> void:
	if b.deck.scale_factor!=1. or b.course.tracing or b.post.dragging or b.sail.dragging: return
	if shoal.is_finite():
		bend.draw(v,b,target(b,focus))
	var over := site_at(b,pointer)
	for site in sites(b):
		var going:bool = b.aim==target(b,site)
		var hot:bool = site==over or going or site==focus
		if not showing and not hot: continue
		var label := tag(b,site)
		var mark := pin(b,site)
		var col := Ink.HONEY if hot else MOON
		var end := mark.clamp(label.position,label.end)
		v.draw_line(mark,end,Ink.SHADOW,3.,true)
		v.draw_line(mark,end,col,1.2,true)
		Ink.drop(v,mark,Ink.SHADOW,8.)
		Ink.drop(v,mark,col,5.5)
		var span := Vector2(69,21) if not hot else Vector2(77,23)
		Ink.wash(v,label.get_center(),span,.73 if not hot else .87)
		if hot:
			for side in [-1.,1.]: Ink.drop(v,label.get_center()+Vector2(side*51,0),col,4.)
		v.center(label.get_center()+Vector2(1,7),name_of(b,site),17,Ink.SHADOW,true)
		v.center(label.get_center()+Vector2(0,6),name_of(b,site),17,col,true)

func draw(v,g,b,line:String,help:String) -> void:
	var owned:bool = g.world.get("skiff_sail",false)
	var pier:int = b.nearby()
	var reach:bool = b.at_gate()
	var ready:bool = reach or pier>=0
	marks(v,b)
	Chart.mist(v,Rect2(0,0,960,91),Color(WATER,.92),Color(WATER,0.))
	Ink.heading(v,"纸 渠" if b.inside_reach else "三岔水",Vector2(112,41),MOON)
	Ink.action(v,ATLAS,"Tab","收起" if showing else "认岸",showing or ATLAS.has_point(pointer),Ink.HONEY)
	if not b.inside_reach: Ink.action(v,g.fieldbook.READY,"V","举画框",g.fieldbook.READY.has_point(pointer),v.CREAM)
	Ink.action(v,b.deck.SWITCH,"C","望两岸" if b.deck.close else "坐船边",b.deck.SWITCH.has_point(pointer),v.CREAM)
	Ink.action(v,b.PAUSE,"Esc","歇桨",b.PAUSE.has_point(pointer),v.CREAM)
	Chart.mist(v,Rect2(0,393,960,58),Color(WATER,0.),WATER)
	v.draw_rect(Rect2(0,451,960,89),WATER)
	if showing:
		line="点岸边的地名，或用左右键挑一处，按 E 出发。"
		if focus>=0:
			line="看见"+name_of(b,focus)+"了。"
			if focus==PASS and reach:line="汊口就在船头。"
			elif b.fetching_shen and b.inside_reach and focus==PASS:line="先出纸渠，回三岔水。"
			elif b.fetching_shen and not b.inside_reach and focus==0:line="沈娘在西渡。往红桩下靠。"
		if shoal.is_finite():
			line=bend.hint()
			help="拖动或点水面选转弯处　方向键微调　Esc 取消" if not owned else "方向键微调　Esc 取消"
	elif b.inside_reach and b.course.marks.size()>1 and b.words.is_empty():
		line="顺着水纹绕过心滩。"
	elif b.aim.is_finite() and not b.sail.raised and b.post.hint(g,b).is_empty():
		for i in sites(b):
			if target(b,i)==b.aim:
				line="正向"+name_of(b,i)+"划去。到了再按 E。"
				break
	v.label_text(Vector2(31,479),line,18,v.CREAM,true)
	v.label_text(Vector2(32,516),help,14,v.MINT)
	var stop:Rect2=HOLD if owned else b.BRAKE
	Ink.action(v,stop,"R","稳船",stop.has_point(pointer),v.CREAM)
	if owned:
		Ink.action(v,b.sail.TOGGLE,"F","收帆" if b.sail.raised else "升靛帆",b.sail.TOGGLE.has_point(pointer),v.CREAM)
		if not b.deck.close and b.sail.raised: b.sail.trim_line(v,b)
	var land: String = "靠岸"
	if reach: land="回三岔水" if b.inside_reach else "循纸入汊"
	elif pier>=0: land=TIE[pier]
	if showing and focus>=0 and focus!=pier and not (focus==PASS and reach):
		land="划过去" if not shoal.is_finite() or bend.clear_path else "收起"
		ready=true
	Ink.action(v,b.LAND,"E",land,ready or b.LAND.has_point(pointer),Ink.HONEY if ready else v.MINT)
