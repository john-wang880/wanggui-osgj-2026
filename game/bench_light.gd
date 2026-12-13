extends RefCounted

const Light := preload("res://room_light.gd")
const Ink := preload("res://town_chart_art.gd")
const Study := preload("res://lantern_study.gd")
const MIST := preload("res://assets/bowl_wash.tres")
const HONEY := Color("#ffe1a0")
const CREAM := Color("#fff6de")

static func accent(v, p: Vector2, radius: float, tint: Color) -> void:
	for a in [-.5*PI,.5*PI]:
		v.draw_arc(p, radius, a-.72, a+.72, 18, Color("#142c2abd"), 3.6, true)
		v.draw_arc(p, radius, a-.72, a+.72, 18, tint, 1.45, true)

static func bead(v, p: Vector2) -> void:
	Light.wash(v,p,Vector2(19,20),0,Color("#9de8f29c"))
	v.draw_colored_polygon(PackedVector2Array([
		p+Vector2(0,-11), p+Vector2(5,-2), p+Vector2(5,4), p+Vector2(1,7),
		p+Vector2(-4,5), p+Vector2(-5,1)
	]),Color("#326077f1"))
	v.draw_circle(p,4,Color("#a1d8e4"),true,-1,true)
	v.draw_circle(p-Vector2(1.4,1.7),2,CREAM,true,-1,true)

# A brief flare warms the open door, the inside of the glass and the wet
# tabletop at different rates. No redraw is needed once the flame settles.
static func flame(v, tip: Vector2, t: float) -> void:
	var spring := sin(t*PI)
	var radius := 148. + t*48 + spring*65
	var lean := spring * cos(t*14) * 5
	Light.lantern(v,tip,radius)
	Light.wash(v,tip-Vector2(0,33),Vector2(91,126),0,Color(1,.55,.09,.35+.18*spring))
	Light.wash(v,tip+Vector2(132,-10),Vector2(48,110),-.12,Color(1,.72,.25,.18+t*.14))
	Light.wash(v,tip+Vector2(11,126),Vector2(263,34),.01,Color(.99,.58,.16,.23*t))
	Light.wash(v,tip-Vector2(1,12),Vector2(34,48),0,Color("#ffbc4cdb"))
	v.draw_set_transform(tip,0,Vector2(1.,.75+.25*t+.34*spring))
	v.draw_colored_polygon(PackedVector2Array([
		Vector2(-3,2), Vector2(-8,-5), Vector2(-7,-15), Vector2(-2,-24),
		Vector2(lean,-38), Vector2(6,-21), Vector2(8,-11), Vector2(5,1)
	]),Color("#ffb62e"))
	v.draw_colored_polygon(PackedVector2Array([
		Vector2(-3,1), Vector2(-5,-7), Vector2(lean*.36,-25),
		Vector2(5,-9), Vector2(3,1)
	]),Color("#fff6b3"))
	v.draw_set_transform(Vector2.ZERO)
	v.draw_line(tip+Vector2(125,0),tip+Vector2(125,-14),Color(1,.89,.55,.56),2.4,true)

static func ticket(v,g,b) -> void:
	var lifting: bool = b.held == "ticket"
	var p: Vector2 = b.TICKET + b.at - b.start if lifting else b.TICKET
	if lifting: accent(v,b.WICK,46,HONEY)
	v.draw_set_transform(p,-.16,Vector2.ONE * (.47 if lifting else .4))
	v.draw_texture_rect(g.stub.HOME,Rect2(-164,-113,645,255),false,Color("#351d177f"))
	v.draw_texture_rect(g.stub.HOME,Rect2(-173,-127,645,255),false,Color("#fff3c9"))
	v.draw_set_transform(Vector2.ZERO)

static func cloth(v,b,p:Vector2,mask:int)->void:
	b.rag(v,p)
	for i in 3:
		if mask & (1<<i):
			var dot:=p+Vector2(-27+26*i,-3+7*(i%2))
			Light.wash(v,dot,Vector2(24,16),-.34,Color("#00161fd9"))
			Light.wash(v,dot+Vector2(5,9),Vector2(12,8),-.5,Color("#04121d91"))

static func shine(v,p:Vector2,t:float)->void:
	var size:=sin(sqrt(t)*PI)
	var tint:=Color(CREAM,size)
	Light.wash(v,p,Vector2(42,27),-.26,Color(HONEY,size*.7))
	for d in [Vector2(11,1),Vector2(-1,16)]:
		v.draw_line(p-d*size,p+d*size,tint,1.5,true)

static func tools(v,g,b) -> void:
	var mask: int = b.dry(g)
	var drying: bool = mask != b.ALL_DRY
	if not g.world.lit:
		for i in 3:
			if (mask & (1<<i)) != 0: continue
			bead(v,b.DROPS[i])
			if b.picked=="cloth" or b.held=="cloth": accent(v,b.DROPS[i],16,Study.MINT)
	if b.held!="cloth":cloth(v,b,b.CLOTH,b.ALL_DRY if g.world.lit else mask)
	if b.glint>0.:shine(v,b.polished,b.glint)
	if g.world.lit:
		flame(v,b.WICK,b.glow)
		if b.has_ticket(g): ticket(v,g,b)
		return
	var target: Vector2 = b.CLOTH if drying else b.EMBER
	if b.held=="ember" or b.picked=="ember": target=b.WICK
	if b.held=="" and b.picked=="": accent(v,target,41,HONEY)
	if target==b.WICK: accent(v,target,24,HONEY)
	if not drying: Light.wash(v,b.EMBER,Vector2(61,42),0,Color("#ff933e88"))
	if b.held=="ember":
		v.draw_line(b.at+Vector2(32,28),b.at,Color("#71482e"),6,true)
		v.draw_line(b.at+Vector2(32,26),b.at,Color("#e2c384"),2,true)
		Light.wash(v,b.at,Vector2(31,34),0,Color("#ff963ddd"))
		v.draw_circle(b.at,3.4,Color("#fff3aa"),true,-1,true)
	if b.held=="cloth":
		var p:Vector2=b.at+Vector2(-18,33)
		# The high fold touches the contact point, leaving the bead visible.
		cloth(v,b,p,mask)
	if b.focus>=0 and b.held=="" and b.picked=="":
		var p: Vector2 = b.position_of(b.focus)
		accent(v,p,17,CREAM)
		var text: String = b.NAMES[b.focus]
		var center := p+Vector2(0,44 if p.y<50 else -44)
		Light.wash(v,center,Vector2(144,36),0,Color("#091b1af9"))
		v.center(center+Vector2(0,6),text,17,CREAM,true)

static func draw(v,g,b) -> void:
	v.draw_texture_rect(b.BOARD,Rect2(0,0,960,540),false)
	var lit: bool = g.world.lit
	var shade := Color("#061d20")
	Ink.mist(v,Rect2(0,0,320,540),Color(shade,.47),Color(shade,0),true)
	Ink.mist(v,Rect2(660,0,300,540),Color(shade,0),Color(shade,.43),true)
	Light.wash(v,Vector2(58,43),Vector2(312,185),-.14,Color(shade,.96))
	Light.wash(v,Vector2(904,12),Vector2(213,116),0,Color(shade,.89))
	v.label_text(Vector2(37,47),"西渡　·　借用台",16,Study.MINT,true)
	v.label_text(Vector2(35,90),"一豆灯火" if lit else "借一星火",31,CREAM,true)
	Study.caption(v,b.CLOSE,"起身　Esc")
	b.hemp.draw(v,g)
	tools(v,g,b)
	v.draw_texture_rect(MIST,Rect2(0,369,960,171),false)
	var words: String = b.message
	if lit and b.has_ticket(g):
		if g.notes.has("ticket_fibre"): words = "纸里的两股细丝，分出一截鱼尾来。"
		elif b.held=="ticket": words = "再近些，让灯光照在纸背上。"
		else: words = "爹的渡条。举到灯前，会透出什么来？"
		Study.caption(v,b.READ,"L　举起渡条",true)
	if b.hemp.available(g):
		Study.caption(v,b.hemp.GRASP,"按住 R　牵出绳头",b.hemp.key_down)
		if b.hemp.grabbed or b.hemp.key_down:words="绳头动了。再往右牵一点。"
		elif not b.has_ticket(g):words="火一亮，才看清托底压着半截绳。"
	if words=="":
		if lit: words="一豆灯火，照得见回去的路。"
		elif b.dry(g)==b.ALL_DRY: words="提梁干了。纸包里的火种还亮着。"
		else: words="手一提，水从灯把上滴下来。"
	v.wick_cursor(Vector2(36,457))
	v.label_text(Vector2(58,463),words,21,CREAM,true)
	if lit:
		Study.caption(v,b.TAKE,"E　提灯起身",true)
		if b.has_ticket(g): v.label_text(Vector2(58,504),"把左手边的渡条拖到灯前",16,Study.MINT)
	else:
		var tip := "把火种引到棉芯上" if b.dry(g)==b.ALL_DRY else "拖动干布或按住 E，沿提梁擦去水珠"
		v.label_text(Vector2(58,504),tip,17,Study.MINT)
		v.label_text(Vector2(639,504),"← →  选物　　 E  动手",15,Study.MINT)
