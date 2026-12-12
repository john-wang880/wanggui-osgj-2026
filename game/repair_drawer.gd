extends RefCounted

static var DRAWER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/repair_drawer.webp")
const Art:=preload("res://drawer_ink.gd")
const CABINET:="红木柜"
const TOOLS:=[preload("res://assets/bundle_linen.webp"),preload("res://assets/repair_shears.webp")]
const PAPER:=preload("res://assets/piling_paper.webp")
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const WOOD:=preload("res://assets/wood_slide.wav")
const ID:="repair_drawer"
const ITEM:="修灯时的旧纸样"
const FACE:=Rect2(376,274,73,40)
const FOOT:=Vector2(411,413)
const START:=[Vector2(298,264),Vector2(340,280)]
const SIZES:=[Vector2(232,137),Vector2(201,88)]
const CELLS:=[Rect2(65,55,495,394),Rect2(595,56,278,173),Rect2(595,267,278,185)]
const SAMPLE:=Vector2(294,271)
const PATCH:=Vector2(291,255)
const LEAVE:=Rect2(825,15,115,34)
const TURN:=Rect2(656,479,125,47)
const PRESS:=Rect2(789,479,146,47)
const NAMES:=["擦灯布","旧剪子","一角薄纸"]
const EDGE:=[
	Vector2(-86,3),Vector2(-84,-9),Vector2(-79,-23),Vector2(-73,-34),Vector2(-70,-41),
	Vector2(-59,-49),Vector2(-47,-60),Vector2(-40,-62),Vector2(-32,-63),Vector2(-27,-70),
	Vector2(-13,-74),Vector2(3,-77),Vector2(19,-78),Vector2(27,-74),Vector2(46,-69),
	Vector2(56,-62),Vector2(65,-50),Vector2(74,-42),Vector2(79,-33),Vector2(83,-18),
	Vector2(85,-3),Vector2(82,10),Vector2(78,19),Vector2(76,34),Vector2(66,45),
	Vector2(56,56),Vector2(47,64),Vector2(34,69),Vector2(19,74),Vector2(2,77),
	Vector2(-9,76),Vector2(-25,72),Vector2(-46,67),Vector2(-57,63),Vector2(-67,53),
	Vector2(-73,45),Vector2(-79,39),Vector2(-83,26),Vector2(-84,14),Vector2(-86,3),
]
const DENT:=[Vector2(-22,20),Vector2(-9,21),Vector2(6,20),Vector2(23,15),Vector2(37,7),Vector2(47,-8),Vector2(49,-15)]
static var masks:Array[BitMap]=[]
var fit:=preload("res://pattern_fit.gd").new()
var keyboard:=false
var landed:=Vector2.ZERO
var pos:Array=[]
var selected:=1
var grip:=-1
var at:=Vector2.ZERO
var offset:=Vector2.ZERO
var angle:=0.
var origin:="walk"
var words:=""

func invited(g)->bool:
	return g.screen=="talk" and g.room=="home" and g.source=="mother" and g.speaker=="阿芸" and g.last_action=="motherlamp" \
		and g.lines.size()==1 and g.lines[0].contains(CABINET) and not g.world.get("lamp_pattern",false) and g.local_spots.has(ID)

func visit(g)->void:
	g.lines.clear()
	g.after=""
	g.screen="walk"
	g.scene_walk.visit(g,ID)

func ready_to_match(g)->bool:
	return g.world.get("lamp_pattern",false) and g.fit.carried(g.world) and grip<0

func spare(i:int)->int:
	if i<0 or i>1 or not CELLS[0].has_point(pos[i]):return -1
	for j in [1,2]:
		if not CELLS[j].has_point(pos[1-i]):return j
	return -1

func place_in(g,cell:int)->void:
	if cell<1 or spare(selected)!=cell:return
	grip=selected
	at=CELLS[cell].get_center()
	drop(g)

func spot(i:int,p:Vector2)->Vector2:
	# Allow a slight overhang when a hand lets go above a small compartment.
	# The centre still has to cross the wooden rail.
	if CELLS[0].encloses(bounds(i,p)):return p
	var half:Vector2=SIZES[i]*.5
	for cell:Rect2 in CELLS.slice(1):
		if cell.has_point(p):
			var place:=p.clamp(cell.position+half,cell.end-half)
			if place.distance_to(p)<=37.:return place
	return Vector2.INF

func open(g)->void:
	if masks.is_empty():
		for texture:Texture2D in TOOLS:
			var mask:=BitMap.new();mask.create_from_image_alpha(texture.get_image(),.22);masks.append(mask)
	keyboard=false;pos=g.world.get("drawer_tools",START).duplicate()
	grip=-1;selected=1;words=""
	if not g.world.get("lamp_pattern",false):
		if loose():selected=2
	g.scene_walk.stop();g.moving=false
	g.screen="repair_drawer";g.play_foley(WOOD)

func bounds(i:int,p:Vector2)->Rect2:return Rect2(p-SIZES[i]*.5,SIZES[i])
func tool_at(p:Vector2)->int:
	for i in [1,0]:
		var box:=bounds(i,pos[i])
		if box.has_point(p):
			var pixel:=Vector2i((p-box.position)/box.size*Vector2(masks[i].get_size()))
			if masks[i].get_bitv(pixel):return i
	return -1

func loose()->bool:
	return tool_at(SAMPLE+Vector2(-42,-7))<0 and tool_at(SAMPLE+Vector2(48,15))<0

func take(g)->void:
	if g.world.get("lamp_pattern",false):words="纸样已经揣在身上了。";return
	if not loose():words="一扯就带着上面的东西走。把压纸的布和剪子挪一挪。";return
	selected=0;g.world["lamp_pattern"]=true;g.fact("lamp_pattern");g.play_foley(RUSTLE);g.persist()
	words="是我上回修灯描的，连锤子滑出的那道月牙也在。纸样收好了。"

func drop(g)->void:
	var resting:=spot(grip,at)
	if resting.is_finite():
		at=resting
		pos[grip]=at;g.world["drawer_tools"]=pos.duplicate();g.play_foley(WOOD);g.persist()
		words=NAMES[grip]+"搁好了。"
		if not g.world.get("lamp_pattern",false):
			if loose():selected=2;words="纸上画着一道弯弯的印子。"
			elif CELLS[0].has_point(pos[1-grip]):selected=1-grip
	else:words="木隔挡住了。找一格能把它放平的地方。"
	grip=-1

func compare(g,from:String)->void:
	if not g.world.get("lamp_pattern",false):return
	origin=from;grip=-1;words=""
	if not g.world.lamp or not g.fit.carried(g.world):
		g.screen="repair_paper";return
	var prior:Dictionary=g.world.get("lamp_pattern_fit",{})
	at=prior.get("at",Vector2(630,212));angle=prior.get("angle",-PI*.5)
	g.screen="repair_fit"

func snapshot(g)->void:
	g.world["lamp_pattern_fit"]={"at":landed if grip>=0 else at,"angle":fit.initial if grip>=0 else angle}

func cancel(g)->void:
	if g.screen=="repair_fit" and grip>=0:at=landed;angle=fit.initial
	grip=-1

func keep_fit(g)->void:
	snapshot(g);g.persist()

func leave(g)->void:
	if g.screen=="repair_fit":cancel(g);keep_fit(g)
	grip=-1;g.screen="walk" if g.screen=="repair_drawer" else origin

func press(g)->void:
	grip=-1
	if not fit.near_edge(self):
		words="纸上的轮廓碰不到铜边。托住纸，把两道边线叠到一起。";keep_fit(g);return
	if not fit.near_mark(self):
		words="铜边快合上了，弯痕还朝着另一头。把纸转过来。";keep_fit(g);return
	at=PATCH;angle=0.;g.world.identified=true;g.fact("owner");g.fact("lamp_pattern_fit")
	keep_fit(g);g.play_foley(g.landing.METAL)
	g.source="lamp_detail"
	g.last_action="dent"
	var memory:bool=g.world.get("met_father",false) or g.told.get("showed_lamp",false)
	g.say("阿澄","这儿缺一小角，纸上也缺一小角。连我敲歪的那道印都合上了。","爹说，敲歪了也好。往后满河的灯，我一眼就能认出咱家的。" if memory else "爹的灯回来了。是谁把它落在水上的？")

func key(g,k:Key,echo:bool)->void:
	if g.screen=="repair_fit" and grip>=0:
		if k in [KEY_ESCAPE,KEY_Q]:cancel(g)
		return
	keyboard=true
	var arrow:=Vector2.ZERO
	match k:
		KEY_LEFT,KEY_A:arrow=Vector2.LEFT
		KEY_RIGHT,KEY_D:arrow=Vector2.RIGHT
		KEY_UP,KEY_W:arrow=Vector2.UP
		KEY_DOWN,KEY_S:arrow=Vector2.DOWN
	if k in [KEY_ESCAPE,KEY_Q] and not echo:
		if grip>=0 and g.screen=="repair_drawer":grip=-1
		else:leave(g)
		return
	if g.screen=="repair_paper":return
	if g.screen=="repair_fit":
		if arrow!=Vector2.ZERO:at=(at+arrow*9.).clamp(Vector2(61,62),Vector2(895,394));words=""
		elif not echo and k==KEY_R:fit.turn(self);keep_fit(g)
		elif not echo and k in [KEY_SPACE,KEY_ENTER,KEY_E]:press(g)
		return
	if grip>=0 and arrow!=Vector2.ZERO:at=(at+arrow*22.).clamp(Vector2(48,50),Vector2(902,443));return
	if echo:return
	if grip<0 and k==KEY_R:place_in(g,spare(selected));return
	if k==KEY_L and ready_to_match(g):compare(g,"repair_drawer");return
	if grip<0 and (k==KEY_F or arrow!=Vector2.ZERO):
		selected=posmod(selected+(-1 if arrow.x<0 or arrow.y<0 else 1),2 if g.world.get("lamp_pattern",false) else 3);return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:
		if grip>=0:drop(g)
		elif selected==2:take(g)
		else:grip=selected;at=pos[grip];offset=Vector2.ZERO;words=""

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if g.screen=="repair_fit" and grip>=0:fit.move(self,p)
		elif grip>=0 and not keyboard:at=(p+offset).clamp(Vector2(45,39),Vector2(915,444))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed and LEAVE.has_point(p):leave(g);return
	if g.screen=="repair_drawer" and grip>=0 and keyboard:
		if not e.pressed:return
		if Art.TAKE.has_point(p):key(g,KEY_E,false)
		elif p.y<452:
			at=p
			drop(g)
		return
	if e.pressed:keyboard=false
	if g.screen=="repair_paper":return
	if g.screen=="repair_fit":
		if e.pressed:
			if TURN.has_point(p):key(g,KEY_R,false)
			elif PRESS.has_point(p):press(g)
			else:fit.start(self,p)
		elif grip>=0:fit.release(g,self,p)
		return
	if e.pressed:
		if Art.TAKE.has_point(p):key(g,KEY_E,false);return
		if Art.SWITCH.has_point(p):key(g,KEY_F,false);return
		var cell:=spare(selected)
		if cell>0 and not g.world.get("lamp_pattern",false) and bounds(selected,CELLS[cell].get_center()).has_point(p):
			place_in(g,cell)
			return
		if Art.SPARE.has_point(p):
			if ready_to_match(g):key(g,KEY_L,false)
			elif spare(selected)>0:key(g,KEY_R,false)
			return
		grip=tool_at(p)
		if grip>=0:selected=grip;at=pos[grip];offset=at-p;words=""
		elif not g.world.get("lamp_pattern",false) and Rect2(SAMPLE-Vector2(111,77),Vector2(222,154)).has_point(p):selected=2;take(g)
	elif grip>=0:
		at=p+offset
		drop(g)

func paper(v,where:Vector2,rotation:float,scale_:float,overlay:=false)->void:
	v.draw_set_transform(where,rotation,Vector2.ONE*scale_)
	var rect:=Rect2(-112,-97,224,194)
	v.draw_texture_rect(PAPER,rect,false,Color(1,1,1,.46 if overlay else .99))
	var charcoal:=Color("#713b2c") if overlay else Color("#655c50")
	v.draw_polyline(PackedVector2Array(EDGE),charcoal,2.,true)
	v.draw_polyline(PackedVector2Array(DENT),charcoal,3.,true)
	v.draw_line(Vector2(-101,-79),Vector2(-89,-79),charcoal,1.3,true)
	v.draw_line(Vector2(-95,-85),Vector2(-95,-73),charcoal,1.3,true)
	v.draw_set_transform(Vector2.ZERO)

func shadow(v,i:int,p:Vector2,alpha:float)->void:
	v.draw_texture_rect(TOOLS[i],bounds(i,p),false,Color("#2e1308",alpha))

func paint_tool(v,i:int,p:Vector2)->void:
	var box:=bounds(i,p)
	v.draw_texture_rect(TOOLS[i],Rect2(box.position+Vector2(3,5),box.size),false,Color("#392f274a"))
	v.draw_texture_rect(TOOLS[i],box,false)

func draw(v,g)->void:
	if g.screen=="repair_drawer":Art.draw(v,g,self)
	else:fit.draw(v,g,self)
