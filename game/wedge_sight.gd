extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const WOOD := Color("#241f1b")
const GOLD := Color("#ffda87")
const COOL := Color("#a2e8dd")

static func forecast(d) -> String:
	if d.seated or d.wind or d.paused or not d.shoulder:return ""
	if d.hand=="ring" and not d.insertable():
		return "再往下拉一点，给木楔留出地方。" if d.angle<.06 else "门撑开了。拖木楔的薄头，试着抵住门。"
	if d.insertable():return "松开肩膀，门会留"+d.breadth(d.stop_angle())+"。"
	if d.hand=="wood" or d.keys_on_wood:
		var along:Vector2=d.chip-d.HINGE
		if along.length()<=310.:return "太靠近门轴了。再往右挪些。"
		if along.length()>=d.LENGTH-20.:return "门边够不到木楔。往门轴那头挪些。"
		if d.stop_angle()<=.048:return "贴着门槛，门就要合上了。往下挪些。"
		if d.angle<.06:return "先把门环往下拉。"
		return "门会从薄头前面滑过。再往上推一点。"
	return ""

static func line(v,d) -> void:
	# Use the same pivot and stop as the closing leaf. The shadow meets the
	# thin end at the actual angle, including placements between key stops.
	var end:Vector2=d.HINGE+Vector2.from_angle(d.stop_angle())*d.LENGTH
	v.draw_line(d.HINGE,end,Color("#2112099c"),3.4,true)
	v.draw_dashed_line(d.HINGE,end,COOL,1.6,9.,true)
	Ink.drop(v,end,WOOD,9.)
	Ink.drop(v,end,COOL,6.)

static func draw(v,d) -> void:
	var aiming:bool=d.shoulder and not d.paused
	var fits:bool=aiming and d.insertable()
	if fits:line(v,d)
	if aiming:
		for p:Vector2 in d.KEY_PLACES:
			if not d.reachable(p):continue
			if d.hand not in ["wood","ring"]:
				var tint:=COOL if d.chip.distance_to(p)<2. else GOLD
				var at:=p-Vector2(51,0)
				Ink.wash(v,at,Vector2(47,18),.72)
				v.center(at+Vector2(0,5),d.breadth((p-d.HINGE).angle()),16,tint,true)
			v.draw_arc(p,7,.12,TAU-.12,20,Color(WOOD,.74),3.6,true)
			v.draw_arc(p,7,.12,TAU-.12,20,Color(GOLD,.86),1.5,true)
	d.wood(v,d.chip,1.)
	Art.mist(v,Rect2(0,0,960,92),Color(WOOD,.88),Color(WOOD,0))
	Art.mist(v,Rect2(0,388,960,92),Color(WOOD,0),Color(WOOD,.94))
	Art.mist(v,Rect2(0,480,960,60),Color(WOOD,.94),WOOD)
	if not d.wind and not d.seated:
		var at:Vector2=d.ring()
		var on_ring:bool=d.hand=="ring" or not aiming
		if on_ring:
			Ink.Light.wash(v,at,Vector2(68,58),0.,Color(GOLD,.26))
			v.draw_arc(at,35,0,TAU,48,Color(WOOD,.75),3.,true)
			v.draw_arc(at,35,0,TAU,48,GOLD,1.3,true)
			if d.angle<.27:
				for i in 3:Ink.drop(v,at+Vector2(0,49+12*i),GOLD,3.7-i*.65)
		else:
			var tone:=COOL if fits else GOLD
			Ink.Light.wash(v,d.chip,Vector2(53,29),0.,Color(tone,.45))
			Ink.drop(v,d.chip,WOOD,9.)
			Ink.drop(v,d.chip,tone,6.)
	Ink.heading(v,"替爹留门",Vector2(122,41),GOLD)
	Ink.action(v,d.CLOSE,"Esc","回屋",false,v.CREAM)
	var message:=forecast(d)
	v.label_text(Vector2(30,468),message if message!="" else d.words,19,COOL if fits else v.CREAM,true)
	var hint:="拖动铜环和木楔　·　← →  调整门扇　 Tab  换到木楔"
	if d.keys_on_wood:hint="← →  挪动木楔　 Tab  换到门环"
	elif aiming and d.hand=="" and d.reachable(d.KEY_PLACES[0]):hint="点选门缝宽窄，也可拖动木楔　·　Tab 切换"
	elif d.hand=="wood":hint="松手放下木楔，再松肩试门" if fits else "拖动木楔，等薄头亮起青光"
	elif d.seated:hint="Esc  回屋，走到门口按 E 出门"
	v.label_text(Vector2(31,508),hint,16,Color("#ead6b4"))
	Ink.action(v,d.RELEASE,"E","重新撑门" if d.seated else "松肩试门",false,COOL if fits else GOLD)
