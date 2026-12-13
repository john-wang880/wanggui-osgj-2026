extends RefCounted

static var SHEET: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/witness_street.webp")
static var POST: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/witness_post.webp")
const PORTRAITS:=preload("res://speaker_portraits.gd")
const IDS:=["departure","mooring","tea"]
# A route to an unheard account is not a journal entry. The existing
# route destination stores the bank, this marker distinguishes the person.
const VISIT := "witness:visit"
const BANKS := ["home", "west", "tea"]
const TOPICS := ["asktime","askfloat","asksound"]
const PROMPTS := ["问娘，爹几时出门", "问沈娘，木托从哪儿来", "问茶伯，桥东有什么响声"]
const Walk := preload("res://witness_walk.gd")
var pair := preload("res://quote_pair.gd").new()
var ask := preload("res://visit_question.gd").new()
var pending := -1
const PEOPLE:=["mother","boatwoman","teaman"]
const NAMES:=["阿芸","沈娘","茶伯"]
const QUOTES := [
	["落雨前出去的。", "叫我把饭先温着。"],
	["你爹惯停的那根桩，", "绳子还没系回来。"],
	["我听见两下响。瞧见的是", "墙脚吐出来的刨花。"]
]
const MARKS := [Vector2(362,157),Vector2(323,358),Vector2(546,259),Vector2(913,189)]
const LANDMARKS:=["家门","西渡木桩","柳桥桥心","茶铺水口"]
const ANCHORS:=[0,1,3]
const HINTS:=["娘亲眼看他出门时，还惦记着灶上的饭。","沈娘记得他惯常系缆的位置。","茶伯分得清，哪一样是听见的，哪一样是墙脚看见的。"]
const FILL:=Color("#f4ead3")
const INK:=Color("#3e392d")
const RED:=Color("#934b3b")
const TEAL:=Color("#334e45")
const MAP := Rect2(204,-15,760,510)
const BOOK:=Rect2(521,375,160,38)
const CLOSE:=Rect2(827,10,108,29)
const CHECK := Rect2(20, 428, 202, 41)
const WEST:=Rect2(25,488,131,34)
const EAST:=Rect2(167,488,136,34)
const ANSWERS:=[Rect2(230,324,500,52),Rect2(230,382,500,52)]
const FOOT:=Vector2(508,667)
const PROP:=Rect2(498,629,21,40)
var source:="journal"
var selected:=0
var target:=0
var dragging:=-1
var from_pin := false
var finger:=Vector2.ZERO
var question:=""
var reply:=0
var words:=""

func heard(g,i:int)->bool:
	return g.notes.has(IDS[i]) or (i==0 and g.told.get("departure",false)) or (i==1 and g.told.get("west_piling",false))

func entry(g)->bool:return g.current_note() in IDS or g.current_note() in ["witness_west","witness_east","bare_piling"]
func speech(g)->bool:
	var i:=PEOPLE.find(g.source)
	return i>=0 and g.last_action==TOPICS[i] and heard(g,i)
func badge(card:Rect2)->Rect2:return Rect2(card.end.x-146,card.position.y+5,137,25)
func card(i:int)->Rect2:return Rect2(15, 91+i*108, 228, 103)
func places(g) -> Array:
	var pins = g.world.get("witness_pins")
	if pins is Array and pins.size() == PEOPLE.size():
		for point in pins:
			if not point is int or point < -1 or point >= MARKS.size(): return [-1,-1,-1]
		return pins
	return [-1,-1,-1]

func open(g,origin:String)->void:
	source=origin;question="";dragging=-1;words=""
	var i:=PEOPLE.find(g.source) if origin=="talk" else (IDS.find(g.current_note()) if origin=="journal" else 0)
	selected=maxi(0,i)
	if not heard(g,selected):
		for j in 3:
			if heard(g,j):selected=j;break
	target=maxi(0,int(places(g)[selected]));g.screen="witness_chart";g.scene_walk.stop()

func spot(at:Vector2)->int:
	var picked:=-1;var nearest:=74.0
	for i in 4:
		var dist:float=at.distance_to(MARKS[i])
		if dist<nearest:nearest=dist;picked=i
	return picked

# Keep portraits separate even when all three statements point to one place.
func pin_at(g, i: int) -> Vector2:
	var pins := places(g)
	var place: int = pins[i]
	if place < 0 or place >= MARKS.size(): return Vector2.INF
	var ids := []
	for j in 3:
		if heard(g, j) and pins[j] == place: ids.append(j)
	var start := clampf(MARKS[place].x - (ids.size() - 1)*23, 272, 930 - (ids.size() - 1)*46)
	return Vector2(start + ids.find(i)*46, MARKS[place].y - 39)

func take_down(g) -> void:
	if not heard(g, selected) or places(g)[selected] < 0: return
	var pins := places(g).duplicate()
	pins[selected] = -1
	g.world["witness_pins"] = pins
	words = "取下了" + NAMES[selected] + "的头像。原话还在。"
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.persist()

func lift(g, i: int, placed: bool) -> void:
	selected = i
	dragging = i
	from_pin = placed
	target = maxi(0, int(places(g)[i]))
	words = ""

func put(g,i:int)->void:
	if not heard(g,selected):return
	var pins:=places(g).duplicate()
	pins[selected]=i;target=i;g.world["witness_pins"]=pins;words=""
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func check_sheet(g)->void:
	var pins:=places(g);dragging=-1
	var count:=3 if g.notes.has("witness_west") else 2
	for i in count:
		if heard(g,i) and pins[i]!=ANCHORS[i]:
			selected=i;target=maxi(0,int(pins[i]));words=HINTS[i];return
	if not heard(g,0) or not heard(g,1):
		words="想弄清西渡，还得把娘和沈娘的话放到一块儿。";return
	if not g.notes.has("witness_west"):question="west"
	elif heard(g,2) and not g.notes.has("witness_east"):question="east"
	else:words="可以沿路签走一趟，亲眼看看。";return
	pair.clear()
	reply=0;words=""

func answers()->Array:
	return ["爹已从西渡乘船去茶铺。","爹出了家门，惯停的桩还空着。"] if question=="west" else ["茶伯看见水口有刨花。","茶伯亲眼看见爹划船经过。"]

func choose(g,n:int)->void:
	if n!=(1 if question=="west" else 0):
		reply=n
		pair.doubt="爹说要去西渡。可谁看见他上了船？" if question=="west" else "茶伯听得见木响。可他瞧见人了吗？"
		return
	Walk.finish(g,question)
	var west:=question=="west"
	g.fact("witness_west" if west else "witness_east")
	if Walk.nearby(g,question):
		words="桩上留着缆槽，没系着绳。沈娘记得没错。" if west else "茶伯说的刨花，我也在石嘴边看到了。"
	else:
		words="把空桩记下了。想去核实，可以在左下角落路签。" if west else "刨花记在水口边。现在可以亲自去看它从哪儿漂来。"
	question="";g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func can_visit(g, i: int) -> bool:
	if i < 0 or i >= PEOPLE.size() or heard(g, i) or g.world.get("rescued",false): return false
	if i == 2: return not g.board.helping(g.world)
	if i == 0 and g.mother_walk.location != "": return false
	return not g.world.get("met_father",false) and not g.world.get("crew",false)

func next_visit(g) -> int:
	for i in PEOPLE.size():
		if can_visit(g,i): return i
	return -1

func visit_index(g) -> int:
	if g.guide_note != VISIT: return -1
	return BANKS.find(g.guide_target)

func visit(g, i: int) -> void:
	if not can_visit(g, i): return
	dragging = -1
	pending = -1
	g.lines.clear()
	g.after = ""
	g.focus = 0
	g.chosen_spot = ""
	g.guide_target = BANKS[i]
	g.guide_note = VISIT
	g.show_minimap = true
	g.screen = "walk"
	g.alert("去找" + NAMES[i], 1.8)
	if g.scene_walk.can_follow(g): g.scene_walk.toggle_pin(g)
	g.persist()

# Leave the actual interview and every deduction to the player.
func focus_topic(g, who: String) -> void:
	if pending < 0 or PEOPLE[pending] != who: return
	var i := pending
	pending = -1
	if heard(g, i): return
	for row in g.options.size():
		if g.options[row][1] == TOPICS[i]:
			g.focus = row
			g.Conversation.keep_visible(g)
			return

func travel(g,id:String)->void:
	if not g.notes.has(id):return
	g.guide_note=id;g.guide_target="west" if id=="witness_west" else "east"
	g.show_minimap=true;g.screen="walk";g.lines.clear();g.after="";g.focus=0
	g.alert("路签 · "+g.route_name(),2.2)
	g.chosen_spot = ""
	if g.scene_walk.can_follow(g): g.scene_walk.toggle_pin(g)
	g.persist()

func inspect_post(g)->void:
	if g.active=="piling_lines" and g.world.get("piling_lines_lent",false):g.piling_lines.open(g,"walk");return
	g.piling.open(g)

func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:
		finger = at
		if question != "":
			pair.hover=pair.at(at)
			if pair.held>=0:return
			for i in 2:
				if ANSWERS[i].has_point(at): reply = i
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	finger=at
	if not e.pressed:
		if question!="":
			pair.release(g,at)
			return
		if dragging>=0:
			selected=dragging;dragging=-1
			if from_pin and card(selected).has_point(at):
				take_down(g)
				return
			var i:=spot(at)
			if i>=0 and (not from_pin or i != places(g)[selected]):put(g,i)
		return
	if question!="":
		if Walk.GO.has_point(at):Walk.take(g,self);return
		if pair.BACK.has_point(at):question="";return
		var line:=pair.at(at)
		if line>=0:pair.begin(line);return
		for i in 2:
			if ANSWERS[i].has_point(at):choose(g,i);return
		return
	if CLOSE.has_point(at):g.screen=source;return
	if CHECK.has_point(at):check_sheet(g);return
	if WEST.has_point(at):travel(g,"witness_west");return
	if EAST.has_point(at):travel(g,"witness_east");return
	for i in 3:
		if card(i).has_point(at):
			if heard(g,i): lift(g, i, false)
			elif can_visit(g,i): visit(g,i)
			return
		if heard(g,i) and at.distance_squared_to(pin_at(g,i)) <= 22*22:
			lift(g, i, true)
			return
	var i:=spot(at)
	if i>=0:put(g,i)

func key(g,k:Key)->void:
	if dragging >= 0:
		dragging = -1
		if k == KEY_ESCAPE: return
	if question!="" and pair.held>=0:
		if k in [KEY_ESCAPE,KEY_B]:pair.cancel()
		return
	if k in [KEY_ESCAPE,KEY_B]:
		if question!="":question=""
		else:g.screen=source
		return
	if question!="":
		if k==KEY_O:Walk.take(g,self)
		elif k==KEY_F:reply=0;pair.doubt=""
		elif k in [KEY_1,KEY_2,KEY_3,KEY_4]:pair.circle(g,k-KEY_1)
		elif k in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:reply=1-reply
		elif k in [KEY_E,KEY_ENTER]:choose(g,reply)
		return
	match k:
		KEY_W,KEY_UP,KEY_S,KEY_DOWN:
			var direction:=-1 if k in [KEY_W,KEY_UP] else 1
			for i in 3:
				selected=posmod(selected+direction,3)
				if heard(g,selected):break
			target=maxi(0,int(places(g)[selected]));words=""
		KEY_A,KEY_LEFT:target=posmod(target-1,4)
		KEY_D,KEY_RIGHT:target=posmod(target+1,4)
		KEY_E,KEY_ENTER:put(g,target)
		KEY_O:visit(g,next_visit(g))
		KEY_1,KEY_2,KEY_3:visit(g,k-KEY_1)
		KEY_X,KEY_BACKSPACE:take_down(g)
		KEY_F:check_sheet(g)
		KEY_G:travel(g,"witness_west")
		KEY_H:travel(g,"witness_east")

func button(v,r:Rect2,title:String,ink:=TEAL)->void:
	v.draw_rect(r,ink);v.center(r.get_center()+Vector2(0,5),title,15,Color("#fff2d4"))

func draw(v, g) -> void:
	preload("res://witness_art.gd").draw(v, g, self)
