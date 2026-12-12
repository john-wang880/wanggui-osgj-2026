extends RefCounted

const Light := preload("res://room_light.gd")
const Bench := preload("res://bench_light.gd")
const Study := preload("res://lantern_study.gd")
const WASH := preload("res://assets/bowl_wash.tres")
const RADIUS := 88.
const POWER := 1.84
const GOLD := Color("#ffe3a0")
const IVORY := Color("#fff4da")
const INK := Color("#0c2525")
const FIBRE := Color("#603a23")

static func center(page) -> Vector2:
	return Vector2(799,222) if page.source=="window" else Vector2(156,211)

static func background(v,g,page) -> void:
	if page.origin == "lamp_bench":
		v.draw_texture_rect(g.lamp_bench.BOARD,Rect2(0,0,960,540),false)
		g.lamp_bench.rag(v,g.lamp_bench.CLOTH)
		Bench.flame(v,page.light_at(),1.)
	elif page.source == "window":
		v.draw_texture_rect(page.WINDOW,Rect2(-46,-5,1050,606),false)
	else:
		v.draw_texture_rect(g.stub.DESK,Rect2(0,0,960,540),false,Color("#716353"))
		v.draw_texture_rect(page.LANTERN,Rect2(266,42,212,347),false)
		Bench.flame(v,page.light_at(),1.)
	Light.wash(v,Vector2(86,27),Vector2(315,142),0,Color(INK,.97))
	Light.wash(v,Vector2(900,15),Vector2(225,131),0,Color(INK,.96))
	v.label_text(Vector2(33,56),"迎着窗光" if page.source=="window" else "借灯看纸",27,IVORY,true)
	Study.caption(v,page.LEAVE,"放下　Esc")

# Both views use the same wire impressions. Lifting the corner alters the
# direction and amount of light, never the identity of the marks.
static func detail(v,page,p: Vector2,scale: float) -> void:
	var amount: float = page.visibility()
	var zoom := Vector2(cos(page.turn*1.2),1) * scale
	v.draw_set_transform(p,page.turn,zoom)
	if scale == 1.:
		for i in 14:
			var y := -24.+i*3.8
			v.draw_line(Vector2(-122,y),Vector2(87,y-1.5+sin(i*.61)),Color(.49,.4,.24,.08+amount*.11),.8,true)
	for stroke in page.traces:
		v.draw_polyline(stroke,Color(FIBRE,.035+amount*.92),2.1,true)
	v.draw_set_transform(p+Vector2(0,-1.5*scale),page.turn,zoom)
	for stroke in page.traces: v.draw_polyline(stroke,Color(1.,.98,.78,amount*.93),1.4,true)
	v.draw_set_transform(Vector2.ZERO)

static func glass(v,g,page) -> void:
	var p := center(page)
	var scale := Vector2(cos(page.turn*1.2),1)
	var mark: Vector2 = page.SIGNS[1]
	var aim: Vector2 = mark - Vector2(8,0)
	var poly := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 64:
		var delta := Vector2.from_angle(TAU*i/64.)*RADIUS
		poly.append(p+delta)
		var sheet: Vector2 = aim + delta.rotated(-page.turn) / (scale*POWER)
		uv.append((sheet - page.LOCAL.position)/g.stub.HOME.get_size())
	var lit: float = page.illumination(page.on_paper(mark))
	v.draw_circle(p+Vector2(2,5),RADIUS+7,Color("#392417ae"),true,-1,true)
	v.draw_circle(p,RADIUS+4,Color("#523f2a"),true,-1,true)
	v.draw_colored_polygon(poly,Color("#c4ac7b").lerp(Color("#fff7d6"),lit),uv,g.stub.HOME)
	var wire: Vector2 = p+((mark-aim)*scale*POWER).rotated(page.turn)
	detail(v,page,wire,POWER)
	v.draw_arc(p,RADIUS+1,0,TAU,64,GOLD,2.5,true)
	v.draw_arc(p,RADIUS+5,.08,TAU-.1,64,Color("#af875a"),2,true)
	v.draw_arc(p,RADIUS-6,3.65,4.7,23,Color("#fff6d079"),3,true)
	var hand := p + Vector2.from_angle(page.turn*2.1)*(RADIUS+3)
	v.draw_circle(hand,7,INK,true,-1,true)
	v.draw_circle(hand,4.6,GOLD,true,-1,true)
	Light.wash(v,p+Vector2(0,120),Vector2(170,44),0,INK)
	var prompt := "在镜里上下拖动"
	if page.visibility() >= .64:
		prompt = "纸里的鱼尾" if g.notes.has("ticket_fibre") else "点一下，辨认纸纹"
	v.center(p+Vector2(0,125),prompt,17,IVORY,true)

static func hint(g,page) -> String:
	if not page.words.is_empty(): return page.words
	if g.notes.has("ticket_fibre"): return "那截鱼尾还在。转过纸头，细丝就藏起来了。"
	if page.visibility() >= .64: return "看，两股细丝岔开了。碰一碰，认清这道纹。"
	if page.lens_visible(): return "光从纸背透过来了。慢慢斜过手腕。"
	return "把字下的薄纸移到窗户最亮的地方。" if page.source=="window" else "把字下的薄纸移到火光前，让光照在纸背上。"

static func draw(v,g,page) -> void:
	var sign: Vector2 = page.on_paper(page.SIGNS[1])
	if page.lens_visible():
		glass(v,g,page)
		Bench.accent(v,sign,32,GOLD)
	else:
		Bench.accent(v,page.light_at(),38,IVORY)
	if page.sign_index>=0:
		v.draw_arc(page.on_paper(page.SIGNS[page.sign_index]),23,.27,TAU-.35,38,FIBRE,1.5,true)
	# Mark the paper corner that can be lifted directly.
	var a: Vector2 = page.on_paper(Vector2(142,97))
	Bench.accent(v,a,15,GOLD)
	v.draw_texture_rect(WASH,Rect2(0,357,960,183),false)
	for i in 2:
		Study.caption(v,page.TILT[i],"Q  左倾" if i==0 else "R  右倾",page.turn*(-1 if i==0 else 1)>.05)
	v.wick_cursor(Vector2(39,469))
	v.label_text(Vector2(60,475),hint(g,page),19,IVORY,true)
	v.label_text(Vector2(59,514),"拖纸或按方向键移动　　 捏右下角倾斜　　 F 换位置　 E 辨认",15,Study.MINT)
	if page.may_ask(g): Study.caption(v,page.ASK,"O　去问沈娘",true)
