extends RefCounted

const LEVELS := [168.,275.,333.]
const LANES := [364.,612.]
const ORIGINAL := 2
const EDIT := Rect2(683,15,137,34)
const CANCEL := Rect2(833,15,108,34)
const LAUNCH := Rect2(770,467,169,42)
const CHASE := Rect2(592,467,160,42)

var course := ORIGINAL
var editing := false
var draft := ORIGINAL
var selected := 0
var dragging := false
var offset := 0.
var preview_y := 0.

func level(id:int,gate:int)->int:
	return id/3 if gate==0 else id%3

func center(gate:int)->Vector2:
	var id:=draft if editing else course
	var y:float=LEVELS[level(id,gate)]
	if editing and dragging and selected==gate:y=preview_y
	return Vector2(LANES[gate],y)

func stat_key(base:String,id:int=course)->String:
	return base if id==ORIGINAL else "%s_%d"%[base,id]

func choose(row:int)->void:
	row=clampi(row,0,2)
	draft=row*3+draft%3 if selected==0 else (draft/3)*3+row

func begin()->void:
	draft=course;editing=true;selected=0;dragging=false

func close()->void:
	editing=false;dragging=false

func launch(g,toy,follow:bool=false)->void:
	if follow and not g.world.has(stat_key("duck_fastest",draft)):return
	course=draft;close();toy.reset(g);toy.untie(g,follow)

func key(g,toy,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_Q:close()
		KEY_A,KEY_LEFT:selected=0;dragging=false
		KEY_D,KEY_RIGHT:selected=1;dragging=false
		KEY_UP,KEY_W:dragging=false;choose(level(draft,selected)-1)
		KEY_DOWN,KEY_S:dragging=false;choose(level(draft,selected)+1)
		KEY_E,KEY_ENTER,KEY_SPACE:launch(g,toy)
		KEY_T:launch(g,toy,true)
		KEY_V:g.duck_duet.open(g,draft)
		KEY_C:g.duck_duet.open(g,draft,true)

func snap(y:float)->int:
	var nearest:=0
	for i in range(1,LEVELS.size()):
		if absf(y-LEVELS[i])<absf(y-LEVELS[nearest]):nearest=i
	return nearest

func pointer(g,toy,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if dragging:preview_y=clampf(p.y-offset,LEVELS[0],LEVELS[2])
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if dragging:
			choose(snap(p.y-offset));dragging=false;g.play_foley(toy.WOOD)
		return
	if CANCEL.has_point(p):close();return
	if g.duck_duet.ferrier.available(g) and g.duck_duet.ferrier.ENTRY.has_point(p):g.duck_duet.open(g,draft,true);return
	if g.duck_duet.ENTRY.has_point(p):g.duck_duet.open(g,draft);return
	if LAUNCH.has_point(p):launch(g,toy);return
	if CHASE.has_point(p):launch(g,toy,true);return
	for i in LANES.size():
		if absf(p.x-LANES[i])>38:continue
		var c:=center(i)
		var near:=snap(p.y)
		if p.distance_to(Vector2(LANES[i]-30,LEVELS[near]))<14:
			selected=i;choose(near);g.play_foley(toy.WOOD);return
		if absf(p.y-c.y)>80:continue
		selected=i;dragging=true;preview_y=c.y;offset=p.y-c.y;return

func draw(v,g,toy)->void:
	for i in LANES.size():
		var c:=center(i)
		var ink:=Color("#f4dba0") if i==selected else Color("#d2e5c6")
		for y in LEVELS:
			var pin:=Vector2(LANES[i]-30,y)
			v.draw_arc(pin,5,0,TAU,16,Color("#314d46"),3.3,true)
			v.draw_arc(pin,4,0,TAU,16,ink,1.6,true)
		var knot:=c-Vector2(30,0)
		v.draw_line(knot,c-Vector2(8,0),ink,1.8,true)
		v.draw_circle(knot,3.,ink,true,-1,true)
		toy.barrier(v,c,i)
		v.draw_arc(c+Vector2(7,-65),18,-PI*.66,PI*.8,22,ink,2.3,true)
	g.duck_duet.entry(v)
	if g.duck_duet.ferrier.available(g):g.duck_duet.ferrier.button(v)
	v.draw_rect(CANCEL,Color("#32493fec"));v.center(CANCEL.get_center()+Vector2(0,5),"Esc　收手",15,v.CREAM)
	v.draw_rect(Rect2(0,451,960,89),Color("#273e36f2"))
	var rows:=["远岸","水心","近岸"]
	var label:="红门 · %s　　 蓝门 · %s"%[rows[level(draft,0)],rows[level(draft,1)]]
	v.label_text(Vector2(22,483),label,20,v.CREAM)
	v.label_text(Vector2(22,515),"拖布条换桩眼　·　左右选门，上下挪门",16,v.DIM)
	if g.world.has(stat_key("duck_fastest",draft)):
		v.draw_rect(CHASE,Color("#83b7aa"));v.center(CHASE.get_center()+Vector2(0,5),"T　追这条水影",16,Color("#233c33"))
	v.draw_rect(LAUNCH,Color("#d4bc88"));v.center(LAUNCH.get_center()+Vector2(0,5),"E　放鸭试水",17,Color("#283a31"))
