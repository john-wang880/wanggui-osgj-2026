extends RefCounted

const POST:="那根桩"
const NOTE:="two_empty_places"
const VISIT:=Rect2(105,365,272,44)
const KNOT:=Rect2(448,249,49,48)
const SKETCHES:=Rect2(617,109,220,102)
const SMALL:=[Rect2(625,118,112,59),Rect2(714,142,112,59)]
const CARDS:=[Rect2(102,228,324,70),Rect2(518,228,324,70)]
const PINS:=[Vector2(399,263),Vector2(545,263)]
const CORD:=Color("#a53b23")
const INK:=Color("#293a35")
var first:=-1
var drag:=-1
var cord:Node2D
var tip:=Vector2.ZERO

func spoken(g)->bool:
	if g.screen!="talk" or g.source!="boatwoman" or g.landing.trip not in ["eddy","caught"]:return false
	if g.notes.has(NOTE) or not g.notes.has("mooring") or not g.notes.has("departure"):return false
	return not g.landing.phrase(g).is_empty() and POST in g.lines[0]

func compare(g)->void:
	g.lines.clear()
	g.landing.trip=""
	g.after=""
	g.again.person=""
	g.screen="walk"
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find("mooring")
	g.pair_index=0
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func facing(g)->bool:
	if g.screen!="journal" or g.journal_page!=0 or g.pair_index>=0 or g.reading_hint:return false
	return g.current_note() in ["departure","mooring"] and g.notes.has("departure") and g.notes.has("mooring")

func available(g)->bool:
	if g.screen!="journal" or g.journal_page!=0 or g.pair_index<0 or g.reading_hint:return false
	var pairs:Array=g.Notebook.related(g.notes,g.current_note())
	return g.pair_index<pairs.size() and pairs[g.pair_index][0]=="departure" and pairs[g.pair_index][1]=="mooring"

func can_visit(g)->bool:
	if not g.notes.has(NOTE) or g.notes.has("fold_ferry_word") or g.notes.has("ferry_guest_pair"):return false
	return available(g) and g.journal_leaf.can_ask(g,NOTE)

func visit(g)->void:
	if not can_visit(g):return
	g.note_scroll=g.notes.size()-1-g.notes.find(NOTE)
	g.pair_index=-1
	g.journal_leaf.Fold.begin(g)

func reset()->void:
	first=-1
	release()

func release()->void:
	drag=-1
	if is_instance_valid(cord):cord.hide()

func draw_cord()->void:
	if drag<0:return
	line(cord,PINS[drag],tip)
	for i in 2:
		pin_at(cord,PINS[i],9.,CORD if first==i else Color("#99643c"))

# While dragging, keep the typeset book and two illustrations on their
# retained canvas. Only the cord and the two pins above it follow the hand.
func move(e:InputEventMouseMotion,p:Vector2)->bool:
	if (e.button_mask&MOUSE_BUTTON_MASK_LEFT)==0:
		release()
		return true
	var next:=p.clamp(Vector2(101,227),Vector2(840,298))
	if tip.distance_squared_to(next)>=1.:
		tip=next
		cord.queue_redraw()
	return false

func choose(g,side:int)->void:
	if g.notes.has(NOTE):return
	release()
	if first<0 or first==side:
		first=side if first<0 else -1
		g.play_foley(preload("res://assets/pin_bump.wav"))
		return
	reset()
	g.fact(NOTE)
	# Appending to the journal should leave the reader on this spread.
	g.note_scroll+=1
	g.persist()
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func over(p:Vector2)->int:
	for side in 2:
		if CARDS[side].has_point(p):return side
	return -1

func pointer(g,e:InputEventMouse,p:Vector2)->bool:
	if not available(g) or g.notes.has(NOTE):return false
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	var side:=over(p)
	if not e.pressed:
		if drag<0:return false
		var from:=drag
		release()
		if side>=0 and side!=from:choose(g,side)
		return true
	if side<0:return false
	choose(g,side)
	drag=first
	tip=PINS[side]
	if drag>=0:
		if not is_instance_valid(cord):
			cord=Node2D.new()
			cord.draw.connect(draw_cord)
			g.renderer.add_child(cord)
		cord.show()
		cord.queue_redraw()
	return true

func line(v,a:Vector2,b:Vector2)->void:
	var span:=a.distance_to(b)
	if span<3.:return
	var path:=PackedVector2Array()
	for j in 17:
		var t:=j/16.
		path.append(a.lerp(b,t)+Vector2(0,4.*t*(1.-t)*minf(14.,span*.1)))
	v.draw_polyline(path,Color("#73201499"),4.1,true)
	v.draw_polyline(path,CORD,2.7,true)
	v.draw_polyline(path,Color("#fa9565"),.8,true)

func pin_at(v,p:Vector2,r:float,ink:Color)->void:
	v.draw_circle(p,r,Color("#845223"),true,-1,true)
	v.draw_circle(p,r*.83,Color("#ffde9c"),true,-1,true)
	v.draw_circle(p,r*.6,ink,true,-1,true)
	v.draw_circle(p-Vector2.ONE*(r*.22),r*.19,Color("#fff0bc"),true,-1,true)

func sketches(v,g,hot:bool)->void:
	for i in 2:
		var r:Rect2=SMALL[i]
		v.draw_rect(Rect2(r.position+Vector2(2,4),r.size).grow(6),Color("#3c260f4c"))
		v.draw_rect(r.grow(6),CORD if hot else Color("#9c7547"))
		v.draw_rect(r.grow(5),Color("#fff4d8"))
		v.note_scene("departure" if i==0 else "mooring",r)
	var a:=Vector2(695,126)
	var b:=Vector2(751,149)
	if g.notes.has(NOTE):
		line(v,a,b)
		var knot:=Vector2(723,144)
		v.draw_circle(knot,3.3,CORD,true,-1,true)
		for i in [-1,1]:v.draw_line(knot,knot+Vector2(i*5,9+i*2),CORD,2.,true)
	else:
		line(v,a,Vector2(714,142))
		line(v,Vector2(732,151),b)
	pin_at(v,a,6.5,CORD)
	pin_at(v,b,6.5,CORD)

func paint(v,g)->void:
	var tied:bool=g.notes.has(NOTE)
	for side in 2:
		var area:Rect2=CARDS[side]
		var photo:=Rect2(area.position+Vector2(6 if side==0 else 181,5),Vector2(137,60))
		var label:=area.position+Vector2(155 if side==0 else 53,41)
		v.draw_rect(photo.grow(4.),CORD if first==side else Color("#8b684a"))
		v.draw_rect(photo.grow(3.),Color("#fff4d8"))
		v.note_scene("departure" if side==0 else "mooring",photo)
		v.journal_label(label,("饭桌" if side==0 else "空桩") if tied else ("1  饭桌" if side==0 else "2  空桩"),17,CORD if first==side else INK,true)
	if tied:line(v,PINS[0],PINS[1])
	elif drag>=0:return
	elif first>=0:line(v,PINS[first],Vector2(481,270))
	for i in 2:
		pin_at(v,PINS[i],9.,CORD if tied or first==i else Color("#99643c"))
	if tied:
		v.draw_circle(Vector2(472,277),5.,CORD,true,-1,true)
		for dx in [-1,1]:v.draw_line(Vector2(472,277),Vector2(472+dx*8,291+dx*3),CORD,2.6,true)

func caption(v,g)->void:
	var question:="饭还温着。西渡那边，爹的船也该靠岸了吧？"
	var hint:="点两幅小画，或从一边牵线到另一边。"
	if first>=0:hint="再点右页的空桩。" if first==0 else "再点左页的饭桌。"
	if g.notes.has(NOTE):
		question="家里留着爹的位子，西渡空着爹的船桩。爹那天去接的是谁？"
		hint="记下了「两处空位」。翻到最新一页，带去问沈娘。"
		if can_visit(g):
			hint="点线结也能动身。"
		elif g.notes.has("ferry_guest_pair"):
			question="两半渡条合起来，写着候船二客。谁真的上了船，还得亲口问。"
			hint="记下了「两处空位」。"
		elif g.notes.has("fold_ferry_word"):
			question="爹说的客人，沈娘记得。约船条一撕两半，一半在她手里。"
			hint="记下了「两处空位」。"
	v.journal_label(Vector2(115,350),question,19,Color("#fff0c8"),true)
	v.journal_label(Vector2(408 if can_visit(g) else 115,394),hint,16,Color("#ffdb93"),true)
