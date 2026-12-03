extends RefCounted

const Art = preload("res://tide_rubbing_art.gd")
const Rubbing = preload("res://tide_rubbing.gd")
const PAPER := Rect2(122,145,716,230)
const TURN := Rect2(75,456,221,40)
const ASK := Rect2(341,456,277,40)
const CLOSE := Rect2(678,456,204,40)
const NAIL := 1
const MUD := 2
const WATER := 4
const VOICE := {
	NAIL:"这边磕掉了一小块。夜里摸到这个缺口，我就知道缆绳该绕哪一级。",
	MUD:"这一线泥留得齐。昨夜我往上抬船桨，桨叶就碰在这道泥边。",
	WATER:"这点墨洇开了，是你拓纸时蘸着的水。你走到石尺边时，河面已经在这儿了。"
}
const NOTES := {
	NAIL:"沈娘夜里凭钉帽的缺口找系缆的石阶。",
	MUD:"昨夜她抬桨时，桨叶碰到了泥线。",
	WATER:"下边洇开的墨记的是我拓纸时的水面。"
}

var in_book := false
var point := Vector2(.5,.5)
var reply := ""

func open(g) -> void:
	if Rubbing.tide_letter(g.world).is_empty():return
	in_book=false
	point=Vector2(.5,.5)
	reply=""
	g.screen="tide_inquiry"
	g.moving=false

func slip(g) -> Dictionary:
	var letter:=Rubbing.tide_letter(g.world)
	return letter.get("book" if in_book else "cabinet",{})

static func trace_at(sheet:Dictionary,uv:Vector2) -> int:
	if sheet.is_empty() or uv.x<0 or uv.x>1 or uv.y<0 or uv.y>1:return 0
	var site:=Art.sheet_rect(sheet.slot)
	var p:=site.position+uv*site.size
	var band:=clampi(floori(uv.x*8),0,7)
	if (sheet.mask & (1<<band))==0:return 0
	if Rubbing.nail_seen(sheet.slot,sheet.mask) and p.distance_to(Art.NAIL)<=13:return NAIL
	var neighbours:int=((sheet.mask << 1) | (sheet.mask >> 1)) & (1<<band)
	if sheet.slot>0 and neighbours!=0 and absf(p.y-Art.mud_y(p.x))<=9:return MUD
	if sheet.slot==2 and p.y>=Art.WATER_HEIGHT-3 and p.y<=Art.WATER_HEIGHT+11:return WATER
	return 0

func ask(g) -> void:
	var sheet:=slip(g)
	var trace:=trace_at(sheet,point)
	if trace==0:
		var band:=clampi(floori(point.x*8),0,7)
		reply="这块纸上都没落墨。你想问的是旁边那一处吧？" if (sheet.mask & (1<<band))==0 else "我这眼睛得认个形：圆边、毛边，或是洇开的一笔。你指近些。"
		return
	reply=VOICE[trace]
	var known:int=g.world.get("tide_questions",0)
	if (known & trace)==0:
		g.world["tide_questions"]=known | trace
		g.fact("tide_witness")
		g.persist()

static func journal(world:Dictionary) -> String:
	var lines:=PackedStringArray()
	var known:int=world.get("tide_questions",0)
	for mark:int in [NAIL,MUD,WATER]:
		if (known & mark)!=0:lines.append(NOTES[mark])
	return "".join(lines)

func turn() -> void:
	in_book=not in_book
	point=Vector2(.5,.5)
	reply=""

func key(g,k:Key) -> void:
	match k:
		KEY_Q:turn()
		KEY_ESCAPE:g.screen="walk"
		KEY_E,KEY_ENTER,KEY_SPACE:ask(g)
		KEY_W,KEY_UP:point.y=maxf(0,point.y-.08)
		KEY_S,KEY_DOWN:point.y=minf(1,point.y+.08)
		KEY_A,KEY_LEFT:point.x=maxf(0,point.x-.04)
		KEY_D,KEY_RIGHT:point.x=minf(1,point.x+.04)

func click(g,at:Vector2) -> void:
	if PAPER.has_point(at):
		point=(at-PAPER.position)/PAPER.size
		ask(g)
	elif TURN.has_point(at):turn()
	elif ASK.has_point(at):ask(g)
	elif CLOSE.has_point(at):g.screen="walk"

func draw(view,g) -> void:
	var sheet:=slip(g)
	if sheet.is_empty():return
	view.draw_rect(Rect2(35,26,890,494),Color("#203731fa"))
	view.label_text(Vector2(72,71),"指给沈娘看",28,Art.PAPER,true)
	view.label_text(Vector2(72,116),"手记里那张" if in_book else "茶柜边那张",19,Art.GOLD,true)
	view.label_text(Vector2(528,115),"点一处印子，或用方向键移指",18,Art.PALE)
	Art.impression(view,PAPER,sheet.slot,sheet.mask)
	var at:=PAPER.position+point*PAPER.size
	view.draw_arc(at,13,0,TAU,32,Color("#f9e9ba"),4,true)
	view.draw_arc(at,13,0,TAU,32,Color("#8e481e"),2,true)
	view.wrapped_text(Vector2(77,408),"沈娘：「"+("哪一笔？指来给我瞧瞧。" if reply=="" else reply)+"」",805,19,Art.PAPER,25)
	view.chart_button(TURN,"Q　换一张拓样")
	view.chart_button(ASK,"E　问指着的这处",true)
	view.chart_button(CLOSE,"Esc　收起水尺笺")
