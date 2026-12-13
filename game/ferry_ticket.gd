extends RefCounted

static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/ferry_tickets_desk.webp")
const HOME:=preload("res://assets/ferry_ticket_home.webp")
const OTHERS:=[preload("res://assets/ferry_ticket_0.webp"),preload("res://assets/ferry_ticket_1.webp"),preload("res://assets/ferry_ticket_2.webp")]
const ID:="ferry_ticket"
const PHRASE:="西渡还有客"
const CORNER := "桌角"
const BOWL := "碗边"
const FARE := "fold_ferry_word"
var corner := preload("res://ticket_corner.gd").new()
const FOOT:=Vector2(508,521)
const PROP:=Rect2(509,433,28,17)
const SPREAD:=Rect2(226,141,466,192)
const ANCHOR:=Vector2(349.5,96)
const SEAT:=Vector2(575.5,237)
const TRAY:=[Vector2(283,402),Vector2(486,402),Vector2(689,402)]
const ROTATE := Rect2(767, 361, 160, 42)
const FIT := 17.0
var lens := preload("res://seal_lens.gd").new()
var fine := false
const ITEM:="爹留下的渡条"
var selected:=-1
var pos:=Vector2.ZERO
var upside:=[false,true,false]
var dragging:=false
var offset:=Vector2.ZERO
var words:=""
var origin:="walk"

func original(g)->bool:
	return g.screen=="talk" and g.source=="mother" and g.speaker=="阿芸" and not g.lines.is_empty() and str(g.lines[0]).contains(PHRASE)

func phrase(g) -> String:
	if original(g): return PHRASE
	if g.screen=="talk" and g.source=="boatwoman" and g.speaker=="沈娘" and g.room=="street" and not g.lines.is_empty() and BOWL in g.lines[0]:
		if not g.world.get("home_stub",false) and not g.journal_leaf.Fold.destination(g,FARE).is_empty():return BOWL
	if g.screen == "talk" and g.source == "mother" and g.speaker == "阿芸" and g.room == "home" \
			and g.local_spots.has(ID) and g.told.has("heard_stub") and not g.lines.is_empty() and CORNER in g.lines[0]:
		return CORNER
	return ""

func boxes(v,g,card:Rect2)->Array[Rect2]:
	var clue := phrase(g)
	if clue.is_empty(): return []
	return v.Voice.phrase_boxes(v,card,g.lines[0],clue)

func ask(g)->void:
	var clue:=phrase(g)
	if clue==BOWL:
		g.lines.clear()
		g.after=""
		g.journal_leaf.Fold.carry(g,FARE)
		return
	if clue==CORNER:
		g.lines.clear()
		g.after = ""
		g.screen = "walk"
		g.scene_walk.inspect_ticket(g)
		return
	g.last_action="ask_ferry_stub";g.told["heard_stub"]=true
	if g.notes.has("ferry_guest_names"):
		g.say("阿芸","是程素和豆子呀。昨晚他拿着渡条回来，还让我给孩子留块饼。")
	elif g.notes.has("ferry_guest_pair"):
		g.say("阿芸","原来真是两位。渡条上有数，人还得见着才算。")
	elif g.world.get("home_stub",false):
		g.say("阿芸","你手里那半张是你爹昨晚放在桌边的。沈娘收着存根，得合上才晓得约了几位。")
	else:
		g.say("阿芸","客人我没见过。你爹昨晚从袖里摸出半张渡条，就放在桌角。","沈娘那里有存根。江上常起雾，他俩记船，一向靠这个。")
	g.persist()

func collect(g) -> bool:
	if g.world.get("home_stub",false):return false
	g.world["home_stub"]=true;g.fact("ferry_guest_stub");g.refresh_sketch_spots()
	if not g.world.has("pocket_ties"):g.pocket.bind(g,ITEM,0)
	return true

func take(g)->void:
	if not collect(g): return
	g.say("阿澄","纸边毛毛的，一枚红印只剩半边。左头还印着「西渡」。","我把它系在包边。到渡口，把渡条从包边拖给沈娘看看。" if g.pocket.ties(g).has(ITEM) else "爹把客票的半边放在了碗旁。带到渡口，问问沈娘。")
	g.persist()

func menu(g,id:String)->void:
	if not g.world.get("home_stub",false):return
	if id=="boatwoman" and g.room=="street":
		g.options.append(["再看合起来的渡条" if g.notes.has("ferry_guest_pair") else "拿半张渡条找沈娘合存根","guest_ticket:match"])
	elif id in ["chengsu","douzi"]:
		g.options.append(["把西渡的渡条摊给她看" if id=="chengsu" else "蹲下来，让豆子看渡条","guest_ticket:guest"])
	elif id=="mother":
		g.options.append(["把合好的候船条给娘看" if g.notes.has("ferry_guest_pair") else "问娘桌边那半张渡条","guest_ticket:mother"])

func witness(g,id:String)->void:
	var mother:=id=="chengsu"
	var who:="程素" if mother else "豆子"
	if not g.notes.has("ferry_guest_pair"):
		g.say(who,"只剩这点红，西渡的条子张张都有。另一半还在沈娘那儿吧？" if mother else "少一半！字在哪儿呀？")
		return
	g.told["stub_"+id]=true
	g.say(who,"是我托沈娘留的。那天我腾不出手，叫孩子把两个船钱搁上柜。" if mother else "两枚钱都是我放的！一枚替娘，一枚替我。我踮起脚才够着。")
	if g.told.get("stub_chengsu",false) and g.told.get("stub_douzi",false):
		g.fact("ferry_guest_names")
	g.persist()

func open(g,from:String)->void:
	origin=from;dragging=false;fine=false;words=""
	var work:Dictionary=g.world.get("ticket_work",{})
	selected=clampi(int(work.get("selected",-1)),-1,2)
	pos=work.get("pos",SEAT+Vector2(86,14))
	upside=work.get("upside",[false,true,false]).duplicate()
	g.screen="ferry_tickets";g.scene_walk.stop()

func remember(g)->void:
	if origin!="counter" or g.notes.has("ferry_guest_pair"):return
	g.world["ticket_work"]={"selected":selected,"pos":pos,"upside":upside.duplicate()};g.persist()

func close(g)->void:
	dragging=false;remember(g);g.screen="bag" if origin=="bag" else "walk"

func choose(g,i:int)->void:
	selected=i;pos=SEAT+Vector2(32,9);words="";fine=false
	remember(g)

func move(at:Vector2)->void:
	pos=at.clamp(Vector2(176,119),Vector2(779,320));words=""

func turn(g)->void:
	if selected<0:return
	upside[selected]=not upside[selected];words="";remember(g)

func compare(g)->void:
	if selected<0:return
	if pos.distance_to(SEAT)>FIT:
		words="把两半纸的毛边挪到一处。";remember(g);return
	if upside[selected]:
		words="两行字一正一倒。转过一头再看。";remember(g);return
	if selected!=1:
		words="红印岔开了，纸边也有一道缺口对不上。";remember(g);return
	pos=SEAT;g.fact("ferry_guest_pair");g.world.erase("ticket_work")
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()
	words="西渡，候船二客。昨晚约了两位，谁上了船还得当面问。"

func can_ask(g) -> bool:
	return origin == "counter" and g.room == "street" and g.notes.has("ferry_guest_pair") \
		and g.testimony.can_visit(g, 1) \
		and g.local_spots.has("boatwoman") and g.hero.distance_squared_to(g.local_spots.boatwoman.p) < g.REACH_SQUARED

func ask_about_boat(g) -> void:
	if not can_ask(g): return
	g.prepare_options("boatwoman")
	for i in g.options.size():
		if g.options[i][1] == "askfloat":
			g.screen = "interact"
			g.focus = i
			g.select()
			return

func counter(g)->bool:return origin=="counter" and not g.notes.has("ferry_guest_pair")
func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if dragging:move(offset + (at / lens.ZOOM if fine else at))
		return
	if not e is InputEventMouseButton:return
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed and counter(g):turn(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if dragging:
			dragging=false
			if pos.distance_to(SEAT)<=FIT:compare(g)
			else:remember(g)
		return
	if g.ticket_light.ENTRY.has_point(at) and g.ticket_light.source_at(g)!="":g.ticket_light.open(g);return
	if g.seeds.BACK.has_point(at):close(g);return
	if lens.ASK.has_point(at) and can_ask(g): ask_about_boat(g);return
	if not counter(g):return
	fine = false
	if selected >= 0:
		if ROTATE.has_point(at):turn(g);return
		if lens.TRY.has_point(at):compare(g);return
		if lens.inside(at):
			fine = true
			dragging = true
			offset = pos - at / lens.ZOOM
			return
	for i in 3:
		if Rect2(TRAY[i]-Vector2(65,45),Vector2(130,90)).has_point(at):
			choose(g,i);dragging=true;offset=Vector2.ZERO;return
	if selected>=0 and Rect2(pos-Vector2(129,106),Vector2(258,212)).has_point(at):
		dragging=true;offset=pos-at

func key(g,k:Key)->void:
	if k==KEY_F:ask_about_boat(g);return
	if k==KEY_L:g.ticket_light.open(g);return
	if k==KEY_ESCAPE or (not counter(g) and k in [KEY_ENTER,KEY_E,KEY_Q]):close(g);return
	if not counter(g):return
	if k in [KEY_1,KEY_2,KEY_3]:choose(g,k-KEY_1);return
	if selected<0:return
	match k:
		KEY_R:turn(g)
		KEY_ENTER,KEY_E:compare(g)
		KEY_A,KEY_LEFT:move(pos+Vector2.LEFT*12);remember(g)
		KEY_D,KEY_RIGHT:move(pos+Vector2.RIGHT*12);remember(g)
		KEY_W,KEY_UP:move(pos+Vector2.UP*12);remember(g)
		KEY_S,KEY_DOWN:move(pos+Vector2.DOWN*12);remember(g)

func right(v,i:int,where:Vector2,scale_:float,turned:bool)->void:
	v.draw_set_transform(where,PI if turned else 0.,Vector2.ONE*scale_)
	v.draw_texture_rect(OTHERS[i],Rect2(-ANCHOR+Vector2(2,3),SPREAD.size),false,Color("#44392b75"))
	v.draw_texture_rect(OTHERS[i],Rect2(-ANCHOR,SPREAD.size),false)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	v.draw_texture_rect(DESK,Rect2(0,0,960,540),false)
	g.testimony.button(v,g.seeds.BACK,"Esc  收起")
	g.ticket_light.button(v,g)
	var solved:bool=g.notes.has("ferry_guest_pair")
	var waiting:=not counter(g) and not solved
	var left:=SPREAD
	if waiting:left.position.x+=112
	v.draw_texture_rect(HOME,Rect2(left.position+Vector2(3,4),left.size),false,Color("#3e352976"))
	v.draw_texture_rect(HOME,left,false)
	if solved:right(v,1,SEAT,1.,false)
	elif not waiting:
		for i in 3:
			if i!=selected:right(v,i,TRAY[i],.47,upside[i])
		if selected>=0:
			right(v,selected,pos,1.,upside[selected])
	if origin == "counter": lens.draw(v, self, solved)
	var help:=words
	if help=="":
		if solved:help="候船二客。两边的印和纸纤都合在一处。"
		elif waiting:help="西渡的半枚红印。沈娘那里收着另一半。"
		elif selected >= 0:help="看看纸茬上的缺口，再看朱印能不能合成一个圆。"
		else:help="沈娘解开了存根绳。哪张的断口和红印能合上？"
	lens.footer(v, g, self, help, counter(g))
