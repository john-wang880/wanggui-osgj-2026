extends RefCounted

const SHEET:=preload("res://assets/witness_street.webp")
const POST:=preload("res://assets/witness_post.webp")
const PORTRAITS:=preload("res://speaker_portraits.gd")
const IDS:=["departure","mooring","tea"]
const PEOPLE:=["mother","boatwoman","teaman"]
const NAMES:=["阿芸","沈娘","茶伯"]
const QUOTES:=["落雨前出去的。叫我把饭先温着。","你爹惯停的那根桩，绳子还没系回来。","我听见两下响。瞧见的是墙脚吐出来的刨花。"]
const MARKS:=[Vector2(387,196),Vector2(351,368),Vector2(555,283),Vector2(889,223)]
const LANDMARKS:=["家门","西渡木桩","柳桥桥心","茶铺水口"]
const ANCHORS:=[0,1,3]
const HINTS:=["娘亲眼看他出门时，还惦记着灶上的饭。","沈娘记得他惯常系缆的位置。","茶伯分得清，哪一样是听见的，哪一样是墙脚看见的。"]
const FILL:=Color("#f4ead3")
const INK:=Color("#3e392d")
const RED:=Color("#934b3b")
const TEAL:=Color("#334e45")
const MAP:=Rect2(245,49,690,435)
const BOOK:=Rect2(521,375,160,38)
const CLOSE:=Rect2(827,10,108,29)
const CHECK:=Rect2(27,433,186,38)
const WEST:=Rect2(25,488,131,34)
const EAST:=Rect2(167,488,136,34)
const ANSWERS:=[Rect2(233,266,500,49),Rect2(233,329,500,49)]
const FOOT:=Vector2(508,667)
const PROP:=Rect2(498,629,21,40)
var source:="journal"
var selected:=0
var target:=0
var dragging:=-1
var finger:=Vector2.ZERO
var question:=""
var reply:=0
var words:=""

func heard(g,i:int)->bool:
	return g.notes.has(IDS[i]) or (i==0 and g.told.get("departure",false)) or (i==1 and g.told.get("west_piling",false))

func entry(g)->bool:return g.current_note() in IDS or g.current_note() in ["witness_west","witness_east","bare_piling"]
func speech(g)->bool:
	var i:=PEOPLE.find(g.source)
	return i>=0 and g.last_action==["asktime","askfloat","asksound"][i] and heard(g,i)
func badge(card:Rect2)->Rect2:return Rect2(card.end.x-146,card.position.y+5,137,25)
func card(i:int)->Rect2:return Rect2(20,103+i*102,209,92)
func places(g)->Array:return g.world.get("witness_pins",[-1,-1,-1])

func open(g,origin:String)->void:
	source=origin;question="";dragging=-1;words=""
	var i:=PEOPLE.find(g.source) if origin=="talk" else IDS.find(g.current_note())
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
	reply=0;words=""

func answers()->Array:
	return ["爹已从西渡乘船去茶铺。","爹出了家门，惯停的桩还空着。"] if question=="west" else ["茶伯看见水口有刨花。","茶伯亲眼看见爹划船经过。"]

func choose(g,n:int)->void:
	if n!=(1 if question=="west" else 0):
		words="谁看见他上船了？回头看看两个人的原话。" if question=="west" else "茶伯只听见响声。他看见的，是从水口出来的东西。"
		question="";return
	var west:=question=="west"
	g.fact("witness_west" if west else "witness_east")
	words="把空桩记下了。想去核实，可以在左下角落路签。" if west else "刨花记在水口边。现在可以亲自去看它从哪儿漂来。"
	question="";g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func travel(g,id:String)->void:
	if not g.notes.has(id):return
	g.guide_note=id;g.guide_target="west" if id=="witness_west" else "east"
	g.show_minimap=true;g.screen="walk";g.lines.clear();g.after="";g.focus=0
	g.alert("路签 · "+g.route_name(),2.2);g.persist()

func inspect_post(g)->void:
	g.fact("bare_piling");g.source="witness_post"
	g.say("阿澄","掌心摸到木头上两道老槽。从桩头摸到桩脚，一寸缆绳也没有。","沈娘说的就是这根。爹离了家，船却没系回老地方。" if g.notes.has("witness_west") else "是谁在这里系过船？沈娘常在附近收缆，她兴许知道。")
	g.persist()

func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:finger=at;return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	finger=at
	if not e.pressed:
		if dragging>=0:
			selected=dragging;dragging=-1
			var i:=spot(at)
			if i>=0:put(g,i)
		return
	if CLOSE.has_point(at):
		if question!="":question=""
		else:g.screen=source
		return
	if question!="":
		for i in 2:
			if ANSWERS[i].has_point(at):choose(g,i);return
		return
	if CHECK.has_point(at):check_sheet(g);return
	if WEST.has_point(at):travel(g,"witness_west");return
	if EAST.has_point(at):travel(g,"witness_east");return
	for i in 3:
		if card(i).has_point(at):
			if heard(g,i):selected=i;target=maxi(0,int(places(g)[i]));dragging=i;words=""
			return
	var i:=spot(at)
	if i>=0:put(g,i)

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_B]:
		if question!="":question=""
		else:g.screen=source
		return
	if question!="":
		if k in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:reply=1-reply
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
		KEY_F:check_sheet(g)
		KEY_G:travel(g,"witness_west")
		KEY_H:travel(g,"witness_east")

func button(v,r:Rect2,title:String,ink:=TEAL)->void:
	v.draw_rect(r,ink);v.center(r.get_center()+Vector2(0,5),title,15,Color("#fff2d4"))

func seal(v,i:int,at:Vector2)->void:
	var box:=Rect2(at-Vector2(16,38),Vector2(32,32))
	v.draw_line(at,box.get_center(),INK,2,true)
	v.draw_rect(box.grow(2),FILL);PORTRAITS.paint(v,PEOPLE[i],box)
	v.draw_circle(at,3,RED,true,-1,true)

func draw(v,g)->void:
	v.draw_rect(Rect2(0,0,960,540),FILL)
	v.draw_texture_rect(SHEET,MAP,false)
	v.label_text(Vector2(24,54),"水街见闻图",30,INK,true)
	v.label_text(Vector2(25,83),"把原话放回它说的地方。",15,TEAL)
	button(v,CLOSE,"Esc  收起")
	var pins:=places(g)
	for i in 3:
		var box:=card(i)
		v.draw_rect(box,Color("#ebdcbc") if selected==i else Color("#eee4cd"))
		if selected==i:v.draw_rect(Rect2(box.position,Vector2(3,box.size.y)),RED)
		var face:=Rect2(box.position+Vector2(9,10),Vector2(32,32))
		PORTRAITS.paint(v,PEOPLE[i],face)
		v.label_text(box.position+Vector2(50,32),NAMES[i],18,INK,true)
		if heard(g,i):
			v.wrapped_text(box.position+Vector2(11,59),QUOTES[i],188,15,INK,21)
		else:v.label_text(box.position+Vector2(12,64),"还没听到这句话",14,Color("#746c5a"))
	for i in 4:
		var at:Vector2=MARKS[i]
		v.draw_arc(at,9,0,TAU,30,FILL,4,true)
		v.draw_arc(at,9,0,TAU,30,RED if i==target else TEAL,1.8,true)
		var w:float=v.SANS.get_string_size(LANDMARKS[i],HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+12
		v.draw_rect(Rect2(at.x-w*.5,at.y+12,w,22),Color("#f6eaceed"))
		v.center(at+Vector2(0,28),LANDMARKS[i],13,INK)
		var used:=0
		for j in 3:
			if heard(g,j) and int(pins[j])==i and dragging!=j:
				seal(v,j,at+Vector2(used*26,0));used+=1
	if dragging>=0:seal(v,dragging,finger)
	button(v,CHECK,"F  对照原话")
	if g.notes.has("witness_west"):button(v,WEST,"G  去西渡看桩")
	if g.notes.has("witness_east"):button(v,EAST,"H  去东岸看水口")
	v.label_text(Vector2(321,512),words if words!="" else "拖人物到图上　·　W / S 选人，A / D 选地方，E 落笔",15,INK)
	if question=="":return
	v.draw_rect(Rect2(0,0,960,540),Color("#253b346c"))
	v.draw_rect(Rect2(202,176,562,237),FILL)
	v.label_text(Vector2(233,222),"这几句话，能确定哪一件事？",25,INK,true)
	for j in 2:button(v,ANSWERS[j],answers()[j],TEAL if j==reply else Color("#796e57"))
	v.label_text(Vector2(235,399),"上下选　E 落笔　Esc 回图上",14,TEAL)
