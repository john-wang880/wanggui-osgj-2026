extends RefCounted

static var DRAWER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/repair_drawer.webp")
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
const TURN:=Rect2(656,461,125,47)
const PRESS:=Rect2(789,461,146,47)
const NAMES:=["擦灯布","旧剪子","一角薄纸"]
const EDGE:=[Vector2(-83,-14),Vector2(-70,-44),Vector2(-39,-66),Vector2(-13,-75),Vector2(15,-77),Vector2(44,-68),Vector2(65,-51),Vector2(79,-25),Vector2(84,-2),Vector2(78,30),Vector2(64,52),Vector2(34,68),Vector2(3,76),Vector2(-29,72),Vector2(-57,61),Vector2(-75,41),Vector2(-83,15),Vector2(-83,-14)]
const DENT:=[Vector2(-22,20),Vector2(-9,21),Vector2(6,20),Vector2(23,15),Vector2(37,7),Vector2(47,-8),Vector2(49,-15)]
static var masks:Array[BitMap]=[]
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

func open(g)->void:
	if masks.is_empty():
		for texture:Texture2D in TOOLS:
			var mask:=BitMap.new();mask.create_from_image_alpha(texture.get_image(),.22);masks.append(mask)
	keyboard=false;pos=g.world.get("drawer_tools",START).duplicate()
	grip=-1;selected=1;words="";g.scene_walk.stop();g.moving=false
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
	var box:=bounds(grip,at)
	if CELLS.any(func(cell):return cell.encloses(box)):
		pos[grip]=at;g.world["drawer_tools"]=pos.duplicate();g.play_foley(WOOD);g.persist()
		words="底下的纸露出来了。" if loose() and not g.world.get("lamp_pattern",false) else NAMES[grip]+"搁好了。"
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
	g.world["lamp_pattern_fit"]={"at":landed if grip>=0 else at,"angle":angle}

func cancel(g)->void:
	if g.screen=="repair_fit" and grip>=0:at=landed
	grip=-1

func keep_fit(g)->void:
	snapshot(g);g.persist()

func leave(g)->void:
	if g.screen=="repair_fit":keep_fit(g)
	grip=-1;g.screen="walk" if g.screen=="repair_drawer" else origin

func press(g)->void:
	grip=-1
	if at.distance_to(PATCH)>13:
		words="纸上的轮廓碰不到铜边。托住纸，把两道边线叠到一起。";keep_fit(g);return
	if absf(wrapf(angle,-PI,PI))>.105:
		words="铜边快合上了，弯痕还朝着另一头。把纸转过来。";keep_fit(g);return
	at=PATCH;angle=0.;g.world.identified=true;g.fact("owner");g.fact("lamp_pattern_fit")
	keep_fit(g);g.play_foley(g.landing.METAL)
	g.say("阿澄","这儿缺一小角，纸上也缺一小角。连我敲歪的那道印都合上了。","爹的灯回来了。是谁把它落在水上的？" if not g.world.get("met_father",false) else "上回是我扶着灯，爹让我自己落的锤。")

func key(g,k:Key,echo:bool)->void:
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
		elif not echo and k==KEY_R:angle=wrapf(angle+PI/6,-PI,PI);words="";keep_fit(g)
		elif not echo and k in [KEY_SPACE,KEY_ENTER,KEY_E]:press(g)
		return
	if grip>=0 and arrow!=Vector2.ZERO:at=(at+arrow*22.).clamp(Vector2(48,50),Vector2(902,443));return
	if echo:return
	if grip<0 and (k==KEY_F or arrow!=Vector2.ZERO):
		selected=posmod(selected+(-1 if arrow.x<0 or arrow.y<0 else 1),2 if g.world.get("lamp_pattern",false) else 3);return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:
		if grip>=0:drop(g)
		elif selected==2:take(g)
		else:grip=selected;at=pos[grip];offset=Vector2.ZERO;words=""

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip>=0:at=(p+offset).clamp(Vector2(45,39),Vector2(915,444))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:keyboard=false
	if e.pressed and LEAVE.has_point(p):leave(g);return
	if g.screen=="repair_paper":return
	if g.screen=="repair_fit":
		if e.pressed:
			if TURN.has_point(p):key(g,KEY_R,false)
			elif PRESS.has_point(p):press(g)
			elif Rect2(-116,-102,232,204).has_point((p-at).rotated(-angle)):
				landed=at;grip=2;offset=at-p;words=""
		elif grip>=0:
			grip=-1;keep_fit(g)
		return
	if e.pressed:
		grip=tool_at(p)
		if grip>=0:selected=grip;at=pos[grip];offset=at-p;words=""
		elif not g.world.get("lamp_pattern",false) and Rect2(SAMPLE-Vector2(111,77),Vector2(222,154)).has_point(p):selected=2;take(g)
	elif grip>=0:drop(g)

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

func paint_tool(v,i:int,p:Vector2)->void:
	var box:=bounds(i,p)
	v.draw_texture_rect(TOOLS[i],Rect2(box.position+Vector2(3,5),box.size),false,Color("#392f274a"))
	v.draw_texture_rect(TOOLS[i],box,false)

func draw(v,g)->void:
	var drawer:bool=g.screen=="repair_drawer"
	var fitting:bool=g.screen=="repair_fit"
	if drawer:
		v.draw_texture_rect(DRAWER,Rect2(0,0,960,540),false)
		if not g.world.get("lamp_pattern",false):paper(v,SAMPLE,-.095,.83)
		for i in 2:
			if i!=grip:paint_tool(v,i,pos[i])
		if grip>=0:paint_tool(v,grip,at-Vector2(0,4))
		if keyboard and grip<0:
			var box:=bounds(selected,pos[selected]) if selected<2 else Rect2(SAMPLE-Vector2(93,80),Vector2(186,160))
			for corner:Vector2 in [box.position,box.end]:
				var side:=1. if corner==box.position else -1.
				v.draw_polyline(PackedVector2Array([corner+Vector2(0,13*side),corner,corner+Vector2(17*side,0)]),Color("#f7dfac"),1.6,true)
	elif fitting:
		v.draw_texture_rect_region(g.lamp_marks.BACK,Rect2(0,0,960,540),g.lamp_marks.BACK_CROP)
		paper(v,at,angle,1.,true)
	else:
		v.draw_texture_rect(DRAWER,Rect2(0,0,960,540),false);paper(v,Vector2(459,253),-.065,1.83)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,404,80),false)
	v.label_text(Vector2(25,46),"修灯的抽屉" if drawer else ("拿纸样对灯底" if fitting else ITEM),27,v.CREAM,true)
	g.testimony.button(v,LEAVE,"Esc  收起")
	v.draw_rect(Rect2(0,448,960,92),Color("#25382ff3"))
	var line:=words
	if line=="" and drawer:
		line="两件东西下面，露着一点薄纸。" if not g.world.get("lamp_pattern",false) else "擦灯布和剪子还搁在我上次放的地方。"
	if line=="" and fitting:line="铜边有个瘪角。纸样上的弯痕也歪向一边。"
	if line=="":line="这是上回修灯的纸样。找到灯以后，把纸铺在灯底再看看。"
	v.label_text(Vector2(27,482),line,17,v.CREAM,true)
	if drawer:
		var tip:="按 E 放下" if grip>=0 else "按 E 拿起"
		v.label_text(Vector2(27,516),"拖动物件，点露出的纸　·　F 选物，方向键移动　·　"+NAMES[selected]+"  "+tip,15,v.MINT)
	elif fitting:
		v.label_text(Vector2(27,516),"拖着纸样找铜边　·　方向键微调",15,v.MINT)
		g.testimony.button(v,TURN,"R  转纸");g.testimony.button(v,PRESS,"E  按住看")
