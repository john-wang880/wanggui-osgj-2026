extends RefCounted

static var BOARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tofu_cutting_board.webp")
static var TOFU:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/fresh_tofu_slab.webp")
const PAN := preload("res://assets/steelyard_pan.webp")
const WEIGHT := preload("res://assets/steelyard_weight.webp")
const PARCEL := preload("res://assets/tofu_leaf_parcel.webp")
static var LEAF:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/rice_wrap_leaf.webp")
const HOME := "tofu_hearth"
const HOME_BOX := Rect2(586,405,38,29)
const ITEM := "荷叶包的八两豆腐"
const TABLE := Rect2(59,197,472,182)
const RIM_Y := 159.
const BOTTOM := 402.
const PIVOT := Vector2(718,160)
const PACK := Rect2(803,371,126,73)
const OFFER := Rect2(512,454,379,30)
const CLOSE := Rect2(837,16,103,32)

var pieces:Array=[]
var cursor:=.33
var mark:=3.
var grip:=""
var held:=-1
var line_end:=0.
var weight_start:=0.
var weight_grip_x:=0.
var keyboard_cut:=false
var finger:=Vector2.ZERO
var tilt:=0.
var words:=""

static func carrying(g)->bool:return g.world.get("tofu_parcel",false) and not g.world.get("tofu_home",false)
static func may_cut(g)->bool:return g.fog_ferry.docked(g) and not g.world.get("tofu_parcel",false) and not g.world.get("tofu_home",false)
static func at_vendor(g)->bool:return g.screen=="talk" and g.source==g.fog_ferry.ID and g.speaker=="周伯" and may_cut(g)

func open(g)->void:
	if not may_cut(g):return
	var sheet:Dictionary=g.world.get("tofu_board",{})
	pieces=sheet.get("pieces",[{"lo":0.,"hi":1.,"on_pan":false}]).duplicate(true)
	cursor=clampf(float(sheet.get("cursor",.33)),0.,1.);mark=clampf(float(sheet.get("mark",3.)),0.,16.)
	cancel();tilt=angle();words="周伯说：「这一板一斤。用线分八两带给你娘，杆上的红结正好是半斤。」"
	g.screen="tofu_scale";g.moving=false;g.scene_walk.stop()

func save(g)->void:
	if not may_cut(g):return
	g.world["tofu_board"]={"pieces":pieces.duplicate(true),"cursor":cursor,"mark":mark};g.persist()

func cancel()->void:
	grip="";held=-1;keyboard_cut=false;line_end=0.

func leave(g)->void:
	cancel();save(g);g.screen="walk";g.chosen_spot=""

func mass()->float:
	var sum:=0.
	for part:Dictionary in pieces:
		if part.on_pan:sum+=16.*(float(part.hi)-float(part.lo))
	return sum

func angle()->float:return clampf((mark-mass())*.042,-.43,.43)
func rail(x:float)->Vector2:return PIVOT+Vector2(x,0).rotated(tilt)
func carriage()->Vector2:return rail(14.+mark*11.)
func weight_box()->Rect2:return Rect2(carriage()+Vector2(-17.,17.),Vector2(34,44))
func dish()->Rect2:return Rect2(rail(-78.)+Vector2(-80,126),Vector2(160,52))
func wire_x()->float:return TABLE.position.x+TABLE.size.x*cursor
func wire_to(x:float)->void:cursor=clampf((x-TABLE.position.x)/TABLE.size.x,.015,.985)

func board_box(i:int)->Rect2:
	var p:Dictionary=pieces[i];var lo:=float(p.lo);var w:=TABLE.size.x*(float(p.hi)-lo)
	var gap:=1.8 if pieces.size()>1 else 0.
	return Rect2(TABLE.position+Vector2(TABLE.size.x*lo+gap,0),Vector2(maxf(2.,w-gap*2.),TABLE.size.y))

func pan_box(i:int)->Rect2:
	var sum:=mass()/16.;var before:=0.
	for j in i:
		if pieces[j].on_pan:before+=float(pieces[j].hi)-float(pieces[j].lo)
	var w:=float(pieces[i].hi)-float(pieces[i].lo)
	return Rect2(dish().get_center()+Vector2((before-sum*.5)*139.,-25.),Vector2(maxf(w*139.-1.,2.),35.))

func cursor_piece()->int:
	for i in pieces.size():
		if cursor>=float(pieces[i].lo) and cursor<=float(pieces[i].hi):return i
	return -1

func slice(g)->void:
	var i:=cursor_piece()
	if i<0 or pieces[i].on_pan:words="棉线落在空板上。把要分的那块先放回案板。";return
	var p:Dictionary=pieces[i]
	if minf(cursor-float(p.lo),float(p.hi)-cursor)<.032:
		words="棉线贴着边。再往里挪一点，别把边角勒碎了。";return
	var end:=float(p.hi);p.hi=cursor
	pieces.insert(i+1,{"lo":cursor,"hi":end,"on_pan":false})
	g.play_foley(preload("res://assets/paper_rustle.wav"));words="线落到案板上，两边分开了。把要称的那一块放进铜盘。";save(g)

func transfer(g,i:int,on:bool)->void:
	if i<0 or i>=pieces.size() or pieces[i].on_pan==on:return
	pieces[i].on_pan=on
	words="盘子往下走了。沿秤杆挪秤砣，看看哪一星能让它平。" if on else "把这一块拿回案板，还可以用线分小些。"
	g.play_foley(preload("res://assets/wood_slide.wav"));save(g)

func pack(g)->void:
	var weight:=mass()
	if weight<.01:words="荷叶摊开了，铜盘里还什么都没有。";return
	if absf(mark-8.)>.23:words="八两的秤星上系了红线。把砣绳挪到红线，再看看杆。";return
	if weight<7.55:words="红结上的砣把杆尾压低了。豆腐还轻，再往盘里添一角。";return
	if weight>8.45:words="铜盘这头沉了。把大块拿回去，用线分掉一角。";return
	if absf(tilt)>.045:words="杆还在晃，等它稳下来。";return
	cancel();g.world.erase("tofu_board");g.world["tofu_parcel"]=true;g.world["tofu_liang"]=weight
	g.fact("tofu_weighed");g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.say("周伯","你看，杆平了。荷叶叠过四角，用这根线捆紧，端回去给你娘。");g.persist()

static func menu(g,id:String)->void:
	if g.room=="home" and id=="mother" and carrying(g) and g.local_spots.has("mother"):g.options.append(["把亲手称的八两豆腐给娘","tofu:give"])

func give(g)->void:
	if not carrying(g):return
	g.world["tofu_home"]=true;g.fact("tofu_home");g.refresh_sketch_spots()
	g.say("阿芸","荷叶还凉着，打开却有股暖豆香。周伯今早亲自磨的吧？","先把它搁到灶边。等爹进门，正好吃这口嫩的。" if not g.world.get("father_home",false) else "你爹就在桌边，今儿咱们三人能吃顿嫩豆腐了。");g.persist()

func inspect(g)->void:
	if g.world.has("tofu_fried"):
		g.say("阿澄",g.fry.meal_words(g.world.tofu_fried,false));return
	if g.world.has("tofu_frying"):
		g.say("阿澄","铲子还搁在灶沿。刚才煎的那几片，就在眼前。");return
	g.say("阿澄","荷叶上的棉线还是我系的。轻轻碰一下，里头那方豆腐还会颤。")

func tick(g,dt:float)->void:
	tilt=lerpf(tilt,angle(),1.-exp(-minf(dt,.2)*6.))
	if keyboard_cut:
		line_end=minf(1.,line_end+minf(dt,.2)*1.3)
		if line_end>=1.:
			keyboard_cut=false;grip="";line_end=0.;slice(g)

func key(g,k:Key,down:bool)->void:
	if k==KEY_C:
		if down and grip=="":keyboard_cut=true;grip="wire";line_end=0.
		elif not down and keyboard_cut:cancel();words="一松手，棉线提了起来，豆腐还连着。"
		return
	if not down:return
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if grip!="":return
	match k:
		KEY_A,KEY_LEFT:cursor=maxf(.015,cursor-.025)
		KEY_D,KEY_RIGHT:cursor=minf(.985,cursor+.025)
		KEY_W,KEY_UP:mark=minf(16.,mark+.5)
		KEY_S,KEY_DOWN:mark=maxf(0.,mark-.5)
		KEY_E,KEY_ENTER:
			var i:=cursor_piece()
			if i>=0:transfer(g,i,not pieces[i].on_pan)
		KEY_F:pack(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		finger=p
		if grip=="wire" and not keyboard_cut:
			if p.y<TABLE.position.y+10 or line_end<.03:wire_to(p.x)
			line_end=clampf((p.y-RIM_Y)/(BOTTOM-RIM_Y),0,1)
		elif grip=="weight":mark=clampf(weight_start+(p.x-weight_grip_x)/11.,0.,16.)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	finger=p
	if not e.pressed:
		if grip=="wire" and not keyboard_cut:
			if p.y>=BOTTOM-6:slice(g)
			else:words="棉线没到底，这一块还连着。"
		elif grip=="piece":
			if dish().grow(18).has_point(p):transfer(g,held,true)
			elif TABLE.grow(15).has_point(p):transfer(g,held,false)
		if grip=="weight":save(g)
		cancel();return
	if CLOSE.has_point(p):leave(g);return
	if PACK.has_point(p):pack(g);return
	if weight_box().grow(8).has_point(p) or p.distance_to(carriage())<14:
		grip="weight";weight_start=mark;weight_grip_x=p.x;return
	if absf(p.y-RIM_Y)<22 and p.x>=TABLE.position.x-9 and p.x<=TABLE.end.x+9:
		wire_to(p.x);grip="wire";line_end=0.;return
	for i in range(pieces.size()-1,-1,-1):
		var box:=pan_box(i) if pieces[i].on_pan else board_box(i)
		if box.has_point(p):held=i;grip="piece";return

func tofu(v,i:int,box:Rect2)->void:
	var p:Dictionary=pieces[i]
	var source:=Rect2(float(p.lo)*TOFU.get_width(),0,(float(p.hi)-float(p.lo))*TOFU.get_width(),TOFU.get_height())
	v.draw_texture_rect_region(TOFU,box,source)

func draw(v,g)->void:
	v.draw_texture_rect(BOARD,Rect2(0,0,960,540),false)
	for i in pieces.size():
		if not pieces[i].on_pan and held!=i:tofu(v,i,board_box(i))
	var wx:=wire_x()
	var end_y:=lerpf(RIM_Y+21,BOTTOM,line_end)
	var thread:=PackedVector2Array([Vector2(49,RIM_Y-14),Vector2(75,RIM_Y+2),Vector2((wx+75)*.5,RIM_Y+7),Vector2(wx,RIM_Y)])
	v.draw_polyline(thread,Color("#5f4935"),2.4,true);v.draw_polyline(thread,Color("#e9d9aa"),1.1,true)
	v.draw_line(Vector2(wx-14,RIM_Y-5),Vector2(wx,RIM_Y+1),Color("#e1c98b"),3.,true)
	v.draw_circle(Vector2(wx,RIM_Y),5.3,Color("#996243"),true,-1,true)
	v.draw_line(Vector2(wx,RIM_Y+1),Vector2(wx,end_y),Color("#503b26"),2.8,true)
	v.draw_line(Vector2(wx-1,RIM_Y+1),Vector2(wx-1,end_y),Color("#fff0ca"),1.3,true)
	var l:=rail(-96.);var r:=rail(206.)
	var hook:=Vector2(PIVOT.x,42)
	v.draw_arc(hook,5.4,0,TAU,15,Color("#7a6c4c"),2.4,true)
	v.draw_line(hook+Vector2(0,4),PIVOT,Color("#533e2b"),3.1,true)
	v.draw_line(hook+Vector2(-.8,4),PIVOT-Vector2(.8,0),Color("#c5a777"),1.1,true)
	v.draw_line(l,r,Color("#493829"),8.,true);v.draw_line(l-Vector2(0,2),r-Vector2(0,2),Color("#b9884b"),2.8,true)
	for j in 17:
		var tick_at:=rail(14.+j*11.)
		v.draw_line(tick_at-Vector2(0,4),tick_at+Vector2(0,3),Color("#d8c59d"),1.3,true)
		if j%4==0:v.center(tick_at+Vector2(0,-10),["零","四","八","十二","十六"][j/4],13,Color("#ffedc1"),true)
	v.draw_line(rail(102.)-Vector2(0,6),rail(102.)+Vector2(0,6),Color("#bb5040"),3.3,true)
	var arm:=rail(-78.);var pan:=dish()
	for x in [.1,.51,.9]:v.draw_line(arm,pan.position+pan.size*Vector2(x,.23),Color("#505446"),1.8,true)
	v.draw_texture_rect(PAN,pan,false)
	for i in pieces.size():
		if pieces[i].on_pan and held!=i:tofu(v,i,pan_box(i))
	var weight:=weight_box()
	v.draw_line(carriage(),weight.position+Vector2(weight.size.x*.5,5),Color("#634938"),2.4,true)
	v.draw_texture_rect(WEIGHT,weight,false)
	v.draw_texture_rect(LEAF,PACK,false)
	v.center(PACK.get_center()+Vector2(0,44),"F　包进荷叶",15,Color("#fff2d6"),true)
	if held>=0:
		var w:float=clampf((float(pieces[held].hi)-float(pieces[held].lo))*256.,16.,194.)
		tofu(v,held,Rect2(finger-Vector2(w*.5,27),Vector2(w,56)))
	v.draw_rect(CLOSE,Color("#354438ee"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　放下",15,v.CREAM)
	var hint:=words
	if absf(mark-8.)<=.23 and mass()>=7.55 and mass()<=8.45 and absf(tilt)<=.045:
		hint="秤杆在红结上平住了。周伯把荷叶往你手边推了推。"
	v.draw_rect(Rect2(0,478,960,62),Color("#293c32f4"));v.label_text(Vector2(18,503),hint,16,v.CREAM)
	v.label_text(Vector2(18,528),"拖棉线到底，移豆腐上秤　·　← → 选切口，按住 C 拉线，E 装卸　·　↑ ↓ 移砣",14,v.DIM)
