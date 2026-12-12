extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Chart:=preload("res://town_chart_art.gd")
const Light:=preload("res://room_light.gd")
const TEA:=Color("#473222")
const RED:=Color("#873722")
const DUSK:=Color("#0c2325")
const LIT:=Color("#ffedb3")

static func thread(v,c:Vector2,span:Vector2,tint:Color)->void:
	for side in [-1.,1.]:
		var at:=c+Vector2(side*span.x,0.)
		v.draw_arc(at-Vector2(side*16.,0),16.,-.8+(PI if side<0. else 0.),.8+(PI if side<0. else 0.),14,tint,1.35,true)
		Ink.drop(v,at+Vector2(4.*side,0),tint,5.)
	Ink.drop(v,c+Vector2(0.,span.y),tint,3.4)
	for side in [-1.,1.]:
		var pt:=c+Vector2(0.,span.y)
		v.draw_line(pt+Vector2(side*5.,0),pt+Vector2(side*span.x*.51,0),Color(tint,.7),1.,true)

static func contents(v,g,b,items:Array,selected:String)->void:
	if b.loose_ticket(g,items.size()):
		var center:Vector2=b.PLACES.get_center()
		Light.wash(v,center,Vector2(190,120),0.,Color("#ffecbbae"))
		v.draw_set_transform(center+Vector2(26,9),-.21)
		b.symbol(v,g.stub.ITEM,Vector2.ZERO,Vector2(130,110))
		v.draw_set_transform(Vector2.ZERO)
		v.draw_circle(center-Vector2(39,3),67,Color("#3825184c"),true,-1,true)
		v.draw_texture_rect(g.bowl_setting.BOWL,Rect2(center-Vector2(107,74),Vector2(133,133)),false)
		thread(v,center,Vector2(130,87),RED)
		return
	var dragging:bool=b.moved and b.from_loop<0
	var companion:String=b.partner(g,selected,items)
	var over:int=b.row_at(b.finger,items.size()) if dragging else -1
	for i in items.size():
		var item:String=items[i]
		var cell:Rect2=b.cell(i,items.size())
		var center:=cell.get_center()
		var focus:bool=i==g.focus
		var accept:bool=dragging and (item==companion or b.partner(g,item,items)==selected)
		var glow:bool=accept and i==over
		var span:=Vector2(minf(164,cell.size.x*.81),minf(141,cell.size.y*.72))
		var lift:=Vector2(0,4)
		if focus or accept:
			var r:=minf(span.x,span.y)
			Light.wash(v,center,Vector2(r,r)*.98,0.,Color("#fff2baec") if glow else Color("#ffedb29e"))
			thread(v,center,Vector2(minf(span.x*.54,cell.size.x*.42),span.y*.56),Color("#295d51") if accept else RED)
		if not (dragging and focus):b.symbol(v,item,center-(lift if focus else Vector2.ZERO),span*(1. if focus or glow else .88))

static func loops(v,g,b,items:Array)->void:
	var saved:Array=b.ties(g)
	var target:int=b.keeper_at(b.finger) if b.moved else -1
	Ink.heading(v,"包边",Vector2(798,109),Ink.HONEY)
	for i in 2:
		var item:String=b.readable(saved[i],items)
		var at:Vector2=b.KEEPERS[i]
		if target==i:Light.wash(v,at,Vector2(96,73),0.,Color("#ffc86591"))
		if item!="" and not (b.moved and b.from_loop==i):
			b.symbol(v,item,at+Vector2(9,-3),Vector2(83,83))
			var strap:=Rect2(at+Vector2(-48,5),Vector2(60,8))
			v.draw_texture_rect_region(b.CLOTH,strap,Rect2(strap.position*1.5,strap.size*1.5))
		var tag:=at+Vector2(129,0)
		Ink.wash(v,tag,Vector2(99,48),.7)
		var color:Color=LIT if target==i or item!="" else v.MINT
		v.draw_arc(tag-Vector2(0,14),11,0,TAU,22,color,1.,true)
		v.center(tag-Vector2(0,9),str(i+1),14,color,true)
		v.center(tag+Vector2(0,18),item if item!="" else "空布耳",16,color,true)

static func margin(v,g,b,items:Array,item:String)->void:
	var partner:String=b.partner(g,item,items)
	var clue:bool=b.loose_ticket(g,items.size())
	var words:String=b.words
	if words.is_empty():
		words=b.NOTES.get(item,"纸边毛毛的，只剩半边红印。拿到西渡，问问沈娘。")
		if item==g.stub.ITEM and g.notes.has("ferry_guest_pair"):words="红印合上了。那天，爹留的是两个人的位子。"
		if items.size()==1:words="我记得碗旁露着半角纸，像是爹落下的。" if clue else "行囊还是空的。"
		elif item==b.LAMP and g.world.lit:words="小火苗烧得正稳。把薄纸举到灯前，能照见纸里的细丝。"
		if b.moved and b.from_loop<0:
			var over:int=b.row_at(b.finger,items.size())
			if over>=0 and b.partner(g,items[over],items)==item:partner=items[over]
			if partner!="":words="试着把"+item+"和"+partner+"放到一起。"
			if b.keeper_at(b.finger)>=0:words="松手，系在包边。"
	var name:="碗边的纸角" if clue else ("空行囊" if items.size()==1 else item)
	v.label_text(Vector2(78,410),name,23,TEA,true)
	var end:float=78.+v.SERIF.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+16
	var action:=""
	if partner!="":
		action="对一对纸样" if g.repair_drawer.ITEM in [item,partner] else "把渡条举到灯前"
	if action!="":
		var key:=Vector2(457,402)
		v.draw_arc(key,12,0,TAU,26,RED,1.45,true)
		v.center(key+Vector2(0,5),"F",15,RED,true)
		v.label_text(key+Vector2(20,6),action,17,RED,true)
	var last:=420. if action!="" else 598.
	Ink.drop(v,Vector2(end,402),RED,4.)
	v.draw_line(Vector2(end+6,402),Vector2(last,402),Color(TEA,.55),1.,true)
	v.label_text(Vector2(78,447),words,16,TEA,true)

static func draw(v,g,b)->void:
	v.draw_texture_rect(b.CLOTH,Rect2(0,0,960,540),false)
	var items:Array=g.carried_items()
	var selected:String=items[g.focus]
	Ink.heading(v,"随身行囊",Vector2(340,97),TEA)
	if items.size()>1:v.center(Vector2(554,95),str(items.size()-1)+" 件",16,TEA,true)
	Chart.mist(v,Rect2(658,0,302,79),Color(DUSK,.84),Color(DUSK,0.))
	Ink.action(v,b.EXIT,"Q","合上",false,v.MINT)
	contents(v,g,b,items,selected)
	loops(v,g,b,items)
	margin(v,g,b,items,selected)
	Chart.mist(v,Rect2(0,455,960,35),Color(DUSK,0.),Color(DUSK,.99))
	v.draw_rect(Rect2(0,490,960,50),DUSK)
	if items.size()==1:
		v.label_text(Vector2(35,511),"还没带上东西。",16,v.MINT,true)
		if b.loose_ticket(g,1):Ink.action(v,b.TAKE,"E","去看看",false,Ink.HONEY)
		return
	v.label_text(Vector2(35,511),"拖到包边系好，出门可以直接递给人。",16,v.MINT,true)
	Ink.action(v,b.TAKE,"E","取用" if selected!="空手" else "放回",false,Ink.HONEY)
	if b.has_detail(selected):Ink.action(v,b.EXAMINE,"R","细看",false,Ink.HONEY)
	Ink.action(v,Rect2(716,485,192,50),"1 / 2","系在包边" if selected!="空手" else "松开布耳",false,v.MINT)
	if b.moved and b.held!="":
		var over:int=b.row_at(b.finger,items.size())
		var aim:bool=over>=0 and (b.partner(g,b.held,items)==items[over] or b.partner(g,items[over],items)==b.held)
		b.symbol(v,b.held,b.finger-(Vector2(23,18) if aim else Vector2.ZERO),Vector2(80,70) if aim else Vector2(94,86))
