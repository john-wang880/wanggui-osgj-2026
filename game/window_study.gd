extends RefCounted

const ITEM := "窗前的双面画笺"
const ENTRY := Rect2(267,479,126,39)
const VIEW := Rect2(17,95,926,318)
const SIZE := Vector2(184,120)
const PAPER := preload("res://assets/piling_paper.webp")
const FOLD := preload("res://assets/paper_rustle.wav")
const COPY := preload("res://window_study_view.gd")
const INK := preload("res://window_study_ink.gdshader")
const SHEET := Rect2(204,99,552,360)
const CLOSE := Rect2(815,17,124,37)
const SAVE := Rect2(766,479,171,39)
const FLIP := Rect2(25,479,149,39)
const AGAIN := Rect2(201,479,145,39)
var frame_center:=Vector2(480,246)
var side:=0
var dragging:=false
var origin:="home_window"
var words:=""
var finger:=Vector2.ZERO
var studio:SubViewport

func faces(g)->Array:
	var stored=g.world.get("sill_studies",[])
	if stored is Array and stored.size()==2 and stored[0] is Dictionary and stored[1] is Dictionary:return stored
	return [{},{}]

func owns(g)->bool:
	var sheets:=faces(g)
	return not sheets[0].is_empty() or not sheets[1].is_empty()

func frame()->Rect2:return Rect2(frame_center-SIZE*.5,SIZE)

func aim(p:Vector2)->void:
	frame_center=p.clamp(VIEW.position+SIZE*.5,VIEW.end-SIZE*.5)

func begin(g)->void:
	g.home_window.grip=false;dragging=false;origin="home_window";g.screen="sill_frame"
	side=clampi(int(g.world.get("sill_study_side",0)),0,1)
	var face:Dictionary=faces(g)[side]
	aim(face.get("center",Vector2(480,246)))

func record(g)->void:
	var h=g.home_window
	var scene:={"lamp":g.world.lamp}
	for flag in ["landing_in_net","landing_partner","crew","rescued"]:scene[flag]=g.world.get(flag,false)
	var marks:={}
	for site in [h.Site.WOMAN,h.Site.FLOAT,h.Site.GLINT]:
		var at:Vector2=h.place(g,site)
		if site==h.Site.WOMAN and not h.ferrier_home(g) or site==h.Site.FLOAT and g.world.lamp:continue
		if frame().grow(-8).has_point(at) and not h.behind_wood(at):marks[site]=at
	var sheet:={"center":frame_center,"lean":h.lean,"age":h.age,"cast":h.cast_time,"waving":h.signalling,"world":scene,"marks":marks}
	var both:=faces(g).duplicate();both[side]=sheet
	g.world["sill_studies"]=both;g.world["sill_study_side"]=side
	g.play_foley(FOLD);g.persist();open(g,"home_window")

func open(g,from:String)->void:
	origin=from;side=clampi(int(g.world.get("sill_study_side",0)),0,1)
	if faces(g)[side].is_empty() and not faces(g)[1-side].is_empty():side=1-side
	g.screen="sill_sheet";dragging=false;load_face(g)

func load_face(g)->void:
	if is_instance_valid(studio):
		studio.queue_free();studio=null
	finger=SHEET.get_center();words=""
	var sheet:Dictionary=faces(g)[side]
	if sheet.is_empty():return
	var h=load("res://home_window.gd").new()
	h.lean=sheet.lean;h.age=sheet.age;h.cast_time=sheet.cast;h.signalling=sheet.waving
	studio=SubViewport.new();studio.size=Vector2i(SIZE*2);studio.disable_3d=true
	studio.render_target_update_mode=SubViewport.UPDATE_ONCE;g.add_child(studio)
	for layer in ["far","near"]:
		var copy:=COPY.new();copy.window=h;copy.memory={"world":sheet.world};copy.layer=layer
		var ink:=ShaderMaterial.new();ink.shader=INK
		ink.set_shader_parameter("foreground",layer=="near");copy.material=ink
		copy.scale=Vector2.ONE*2.;copy.position=(SIZE*.5-Vector2(sheet.center))*2.
		studio.add_child(copy)

func close(g)->void:
	dragging=false
	if is_instance_valid(studio):studio.queue_free();studio=null
	g.screen="walk" if origin=="boatwoman" else origin

func flip(g)->void:
	side=1-side;g.play_foley(FOLD)
	if g.screen=="sill_sheet":
		if not faces(g)[side].is_empty():g.world["sill_study_side"]=side;g.persist()
		load_face(g)

func picture_point(sheet:Dictionary,at:Vector2)->Vector2:
	return SHEET.position+(at-(Vector2(sheet.center)-SIZE*.5))*SHEET.size/SIZE

func show_point(g,at:Vector2)->void:
	var paper:Dictionary=faces(g)[side]
	if paper.is_empty():return
	var h=g.home_window
	var hit:=-1;var nearest:=INF
	for site in paper.marks:
		var d:=picture_point(paper,paper.marks[site]).distance_to(at)
		if d<46. and d<nearest:hit=site;nearest=d
	words="阿澄，我瞧见水纹了。你说的是哪一处？"
	if hit==h.Site.FLOAT:
		words="这是托灯的小木架。你都捞上来了，还记得它漂在哪儿。" if g.world.lamp else "是这根桩下！你画给我看，我就够得准了。瞧，枝叉给我拨开了，去低阶试试。"
		if not g.world.lamp and not g.world.get("landing_branch_free",false):g.landing.free_twig(g)
		elif not g.world.lamp:words="是低阶下的木托。枝叉已经拨开，木板右边的小铁环也露出来了。"
		g.fact("sill_float");g.fact("sill_study_witness")
	elif hit==h.Site.GLINT:words="这笔我认得，是对岸窗子在水里晃。倒影没有木边，钩子也够不到。"
	elif hit==h.Site.WOMAN:words="这顶斗笠，是我呀！你家那扇窗正对着我站的石阶。";g.fact("sill_woman")
	else:
		return
	close(g);g.say("沈娘",words);g.persist()

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		if g.screen=="sill_frame":dragging=false;g.screen="home_window"
		else:close(g)
		return
	if k==KEY_TAB:flip(g);return
	var direction:Vector2={KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_W:Vector2.UP,KEY_S:Vector2.DOWN,KEY_A:Vector2.LEFT,KEY_D:Vector2.RIGHT}.get(k,Vector2.ZERO)
	if g.screen=="sill_frame":
		if k in [KEY_E,KEY_SPACE,KEY_ENTER]:record(g)
		elif direction!=Vector2.ZERO:aim(frame_center+direction*14)
	elif origin=="boatwoman":
		if direction!=Vector2.ZERO:finger=(finger+direction*13).clamp(SHEET.position,SHEET.end)
		elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:show_point(g,finger)
	elif origin=="home_window" and k==KEY_R:
		close(g);g.screen="sill_frame"

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if g.screen=="sill_frame" and dragging:aim(at)
		elif origin=="boatwoman" and SHEET.has_point(at):finger=at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:dragging=false;return
	if CLOSE.has_point(at):key(g,KEY_ESCAPE);return
	if FLIP.has_point(at):flip(g);return
	if g.screen=="sill_frame":
		if SAVE.has_point(at):record(g)
		elif VIEW.has_point(at):dragging=true;aim(at)
	elif origin=="boatwoman" and SHEET.has_point(at):show_point(g,at)
	elif origin=="home_window" and AGAIN.has_point(at):key(g,KEY_R)

func button(v,box:Rect2,words:String)->void:
	v.draw_rect(box,Color("#324b40f5"));v.center(box.get_center()+Vector2(0,5),words,15,Color("#f6e8c9"))

func paint_frame(v,g)->void:
	g.home_window.scenery(v,g)
	var cut:=frame()
	for r:Rect2 in [Rect2(0,0,960,cut.position.y),Rect2(0,cut.end.y,960,540-cut.end.y),Rect2(0,cut.position.y,cut.position.x,cut.size.y),Rect2(cut.end.x,cut.position.y,960-cut.end.x,cut.size.y)]:v.draw_rect(r,Color("#15291f66"))
	for p:Vector2 in [cut.position,Vector2(cut.end.x,cut.position.y),cut.end,Vector2(cut.position.x,cut.end.y)]:
		var d:=p.direction_to(cut.get_center()).sign()
		v.draw_polyline(PackedVector2Array([p+Vector2(0,d.y*16),p,p+Vector2(d.x*19,0)]),Color("#f7e5b5"),3,true)
	v.rect(0,440,960,100,Color("#27392f"));v.label_text(Vector2(27,468),"挪动纸框，把你想带走的一角西渡留在里面。",17,v.CREAM)
	button(v,FLIP,"Tab　翻到背面" if side==0 else "Tab　翻到正面")
	button(v,SAVE,("E　重画这一面" if not faces(g)[side].is_empty() else "E　画在这一面"))
	button(v,CLOSE,"Esc　放下纸框")
	v.center(Vector2(463,503),"拖纸框，或用方向键挪动",15,v.DIM)

func draw(v,g)->void:
	if g.screen=="sill_frame":paint_frame(v,g);return
	v.draw_rect(Rect2(0,0,960,540),Color("#1c302bc9"))
	v.draw_texture_rect(PAPER,Rect2(145,40,670,455),false)
	var label_:=("窗前写生　·　正面" if side==0 else "窗前写生　·　背面")
	v.label_text(Vector2(204,82),label_,23,Color("#463f32"),true)
	if is_instance_valid(studio):v.draw_texture_rect(studio.get_texture(),SHEET,false)
	else:v.center(SHEET.get_center(),"这一面还空着。",20,Color("#766e5c"),true)
	if origin=="boatwoman" and is_instance_valid(studio):
		v.draw_arc(finger,9.,0,TAU,24,Color("#f5e7bd"),3,true);v.draw_arc(finger,9.,0,TAU,24,Color("#874b35"),1.4,true)
		v.center(Vector2(530,505),words if words!="" else "沈娘：你说的是哪一处？　点画面，或方向键移指、E 指认。",16,v.CREAM)
	button(v,CLOSE,"Esc　收起画笺");button(v,FLIP,"Tab　翻面")
	if origin=="home_window":button(v,AGAIN,"R　再画这一面")
