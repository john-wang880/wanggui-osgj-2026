extends RefCounted

static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mill_riverfront.webp")
static var HULL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/newboat.png")
const FIGURES:={
	"father":preload("res://assets/ferry_seat_father.webp"),
	"chengsu":preload("res://assets/ferry_seat_chengsu.webp"),
	"douzi":preload("res://assets/ferry_seat_douzi.webp"),
	"basket":preload("res://assets/ferry_seat_basket.webp")
}
const NAMES:={"father":"爹","chengsu":"程素","douzi":"豆子","basket":"装了陶罐的提篮"}
const WEIGHTS:={"father":3,"chengsu":3,"douzi":1,"basket":2}
const HEIGHTS:={"father":165.0,"chengsu":176.0,"douzi":113.0,"basket":52.0}
const INITIAL:=["chengsu","father","basket","douzi"]
const BENCHES:=[Vector2(208,305),Vector2(336,300),Vector2(471,297),Vector2(605,292)]
const BOAT:=Rect2(31,150,899,300)
const EXIT:=Rect2(822,18,110,36)
const HELM:=Rect2(433,475,166,42)
const MOOR:=Rect2(612,475,160,42)
const CAST_OFF:=Rect2(786,475,145,42)
const PIVOT:=Vector2(468,368)

var cargo_side:=""
var seats:Array=[]
var before:Array=[]
var selected:=-1
var cursor:=0
var progress:=1.0
var previous_tilt:=0.0
var words:=""

func valid_layout(value:Variant)->bool:
	if not value is Array or value.size()!=4:return false
	for id in INITIAL:
		if value.count(id)!=1:return false
	return true

func open(g)->void:
	cargo_side=g.world.get("ferry_cargo_side","")
	var draft:Variant=g.world.get("ferry_seat_draft",[])
	seats=draft.duplicate() if valid_layout(draft) else INITIAL.duplicate()
	if not valid_layout(draft) and g.world.get("gangway_walked",false):seats=["father","chengsu","basket","douzi"]
	selected=-1;cursor=0;progress=1;words=""
	before=seats.duplicate();previous_tilt=angle()
	if snag()=="":words="豆子挨着娘，爹扶稳了船。沈娘抬起桨，等你招呼一声。"
	g.screen="ferry_seats";g.moving=false

func moment()->int:
	var load:=(-2 if cargo_side=="bow" else 2) if cargo_side in ["bow","canopy"] else 0
	for i in seats.size():load+=(2*i-3)*int(WEIGHTS[seats[i]])
	return load

func angle()->float:return deg_to_rad(moment()*.83)

func boat_frame()->Transform2D:
	var tilt:=lerpf(previous_tilt,angle(),smoothstep(0,1,progress))
	return Transform2D(tilt,PIVOT-PIVOT.rotated(tilt))

func snag()->String:
	if absi(seats.find("douzi")-seats.find("chengsu"))!=1:return "豆子伸着手，隔了个座还够不到娘。"
	if seats.find("father") not in [0,3]:return "爹撑着膝盖。船头的桩、篷边的柱，扶住一处他才能伸腿。"
	if absi(moment())>3:return "船头压水了。把重些的人或提篮往篷那头挪。" if moment()<0 else "篷这头的船沿快碰水了。船头还空得很。"
	return ""

func change(g,i:int)->void:
	cursor=i
	if selected<0:
		selected=i;words="再点一处座位，让%s跟那边换一换。"%NAMES[seats[i]]
		return
	if selected==i:
		selected=-1;words="";return
	before=seats.duplicate()
	previous_tilt=boat_frame().get_rotation()
	var other:String=seats[i];seats[i]=seats[selected];seats[selected]=other
	selected=-1;progress=0
	g.world["ferry_seat_draft"]=seats.duplicate();g.persist()
	g.play_foley(preload("res://assets/water_dip.wav"))
	words=snag()
	if words=="":words="豆子攥住娘的衣袖。爹慢慢伸开腿，沈娘松了手，船还稳稳的。"

func release(g,take_line:=false,at_helm:=false)->void:
	words=snag()
	if words!="":return
	if take_line:g.world["own_mooring"]=true
	g.world["ferry_seating"]=seats.duplicate()
	g.Mill.act(g,"helm" if at_helm else "board")
	if not at_helm:g.crossing_time=4.96

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_Q:g.screen="walk"
		KEY_A,KEY_LEFT:cursor=posmod(cursor-1,4)
		KEY_D,KEY_RIGHT:cursor=posmod(cursor+1,4)
		KEY_E,KEY_SPACE,KEY_ENTER:change(g,cursor)
		KEY_F:release(g)
		KEY_G:release(g,true)
		KEY_T:release(g,false,true)
		KEY_R:selected=-1;words=""

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed:return
	if EXIT.has_point(p):key(g,KEY_ESCAPE);return
	if HELM.has_point(p) and snag()=="":release(g,false,true);return
	if MOOR.has_point(p):release(g,true);return
	if CAST_OFF.has_point(p):release(g);return
	var local:=boat_frame().affine_inverse()*p
	for i in BENCHES.size():
		if Rect2(BENCHES[i]-Vector2(62,115),Vector2(124,162)).has_point(local):
			change(g,i);return

func draw(v,g)->void:
	v.draw_texture_rect(BANK,Rect2(0,-12,960,462),false)
	var frame:=boat_frame()
	v.draw_set_transform_matrix(frame)
	v.draw_texture_rect(HULL,BOAT,false)
	if cargo_side in ["bow","canopy"]:
		g.ferry_cargo.draw_parcel(v,Vector2(150 if cargo_side=="bow" else 646,322),45)
	var t:=smoothstep(0,1,progress)
	for i in seats.size():
		var id:String=seats[i]
		var old:=before.find(id)
		var p:Vector2=BENCHES[old].lerp(BENCHES[i],t)
		if old!=i:p.y-=sin(PI*t)*15
		var texture:Texture2D=FIGURES[id]
		var h:float=HEIGHTS[id]
		var size:=Vector2(h*texture.get_width()/texture.get_height(),h)
		var origin:=p-Vector2(size.x*.52,h*(.95 if id=="basket" else .64))
		var facing_left:bool=(id=="chengsu" and seats.find("douzi")<i) or (id=="douzi" and seats.find("chengsu")<i)
		if facing_left:
			v.draw_set_transform_matrix(frame*Transform2D(Vector2.LEFT,Vector2.DOWN,Vector2(2*p.x,0)))
		v.draw_texture_rect(texture,Rect2(origin,size),false)
		if facing_left:v.draw_set_transform_matrix(frame)
	# The near gunwale is in front of the passengers' feet.
	var cut:=.687
	v.draw_texture_rect_region(HULL,Rect2(BOAT.position+Vector2.DOWN*BOAT.size.y*cut,BOAT.size*Vector2(1,1-cut)),Rect2(Vector2(0,HULL.get_height()*cut),HULL.get_size()*Vector2(1,1-cut)))
	for i in 4:
		var p:Vector2=BENCHES[i]+Vector2(0,58)
		if i==cursor or i==selected:
			var ink:=Color("#f6db93") if i==selected else Color("#cfe6d5")
			v.draw_circle(p,8,Color("#283b36"));v.draw_arc(p,7,0,TAU,20,ink,2,true)
			if i==selected:v.draw_circle(p,3,ink)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,350,68),false)
	v.label_text(Vector2(27,44),"纸坊渡台 · 坐稳了",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#293f38ed"));v.center(EXIT.get_center()+Vector2(0,6),"上岸  Esc",15,v.CREAM)
	v.rect(0,425,960,115,Color("#293c35"))
	var line:=words
	if line=="":line="豆子喊娘，爹的脚还蜷在板下。沈娘把船挨着石阶，等我们坐稳。"
	v.label_text(Vector2(29,461),line,18,v.CREAM)
	v.label_text(Vector2(29,504),"点两处换座　·　← → 选座　 E 拾放",15,v.DIM)
	if snag()=="":
		v.draw_rect(HELM,Color("#886243"));v.center(HELM.get_center()+Vector2(0,6),"我来掌舵  T",16,v.CREAM)
	else:v.label_text(Vector2(467,504),str(NAMES[seats[cursor]]),16,Color("#e4c48e"))
	v.draw_rect(MOOR,Color("#465b4d"));v.center(MOOR.get_center()+Vector2(0,6),"到岸我来接缆  G",15,v.CREAM)
	v.draw_rect(CAST_OFF,Color("#e2c898"));v.center(CAST_OFF.get_center()+Vector2(0,6),"请沈娘开船  F",16,Color("#303e32"))
