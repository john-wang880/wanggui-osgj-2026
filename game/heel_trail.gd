extends RefCounted

static var PLATE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/heel_ground.webp")
const MENDED:=preload("res://assets/heel_binding.webp")
const PLAIN:=preload("res://assets/heel_reed.webp")
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const HOME_ID:="doorstep_heel"
const WEST_ID:="crossed_heels"
const HOME_FOOT:=Vector2(433,844)
const WEST_FOOT:=Vector2(378,518)
const HOME_PRINT:=Vector2(545,232)
const QUAY_PRINT:=Vector2(619,257)
const BRIDGE_PRINT:=Vector2(334,210)
const HOME_ANGLE:=-.46
const QUAY_ANGLE:=2.48
const BRIDGE_ANGLE:=1.02
const PAPER:=Rect2(-68,-91,136,182)
const FOLD:=Vector2(56,-77)
const ACTION:=Rect2(735,481,195,40)
const BACK:=Rect2(817,18,116,37)

var at:=Vector2.ZERO
var angle:=0.0
var drag:=""
var grip:=Vector2.ZERO
var turning:=0.0
var words:=""

static func target(room:String,p:Vector2)->String:
	if room=="home" and p.distance_to(HOME_FOOT)<22:return HOME_ID
	if room=="street" and p.distance_to(WEST_FOOT)<31:return WEST_ID
	return ""

static func ink(v,where:Vector2,radians:float,cloth:bool,size:Vector2,modulate:=Color.WHITE)->void:
	v.draw_set_transform(where,radians,Vector2.ONE)
	v.draw_texture_rect(MENDED if cloth else PLAIN,Rect2(-size*.5,size),false,modulate)
	v.draw_set_transform(Vector2.ZERO)

static func ground(v,room:String)->void:
	if room=="home":
		ink(v,HOME_FOOT,2.88,true,Vector2(17,28))
		ink(v,HOME_FOOT+Vector2(11,22),2.70,false,Vector2(15,22),Color("#ffffffa0"))
	elif room=="street":
		ink(v,WEST_FOOT+Vector2(12,8),QUAY_ANGLE,true,Vector2(19,30))
		ink(v,WEST_FOOT-Vector2(11,8),BRIDGE_ANGLE,false,Vector2(17,26))
		ink(v,WEST_FOOT+Vector2(28,24),QUAY_ANGLE+.11,false,Vector2(15,23),Color("#ffffff99"))

func open(g)->void:
	g.moving=false;g.scene_walk.stop();g.screen="heel_trail";drag=""
	at=Vector2(253,249) if g.room=="home" else Vector2(474,251)
	angle=0;words=""
	if g.room=="street" and not g.notes.has("heel_tracing"):
		words="两排鞋印在这里分开了。家门内也有一枚，找张薄纸能把它带来。"

func offset(g)->Vector2:
	var v:Variant=g.world.get("heel_ink_offset",Vector2.ZERO)
	return v if v is Vector2 and v.is_finite() and v.length()<100 else Vector2.ZERO

func ink_angle(g)->float:
	var a:=float(g.world.get("heel_ink_angle",HOME_ANGLE))
	return a if is_finite(a) else HOME_ANGLE

func traced_center(g)->Vector2:
	return at+offset(g).rotated(angle)

func move_paper(where:Vector2)->void:
	at=where.clamp(Vector2(90,104),Vector2(865,354))

func use_sheet(g)->void:
	drag=""
	if g.room=="home":
		if g.notes.has("heel_tracing"):
			words="鞋跟边缺了一小块，往上有两道并排的绳。纸可以拿去街上比了。";return
		for toe in [Vector2(0,-58),Vector2(-12,53),Vector2(15,51)]:
			var p:Vector2=(HOME_PRINT+toe.rotated(HOME_ANGLE)-at).rotated(-angle)
			if not PAPER.grow(-7).has_point(p):
				words="脚尖和后跟都得盖在纸下。还有一截露在外头。";return
		g.world["heel_ink_offset"]=(HOME_PRINT-at).rotated(-angle)
		g.world["heel_ink_angle"]=HOME_ANGLE-angle;g.fact("heel_tracing")
		g.play_foley(RUSTLE);g.persist();at=Vector2(259,243)
		words="薄纸上留下两道横绳和一个缺角。拿着纸出门，可以循印走。";return
	if not g.notes.has("heel_tracing"):
		words="石板上的两个鞋跟不一样宽。回家把门槛里那枚取在纸上。";return
	var center:=traced_center(g)
	var correct:=center.distance_squared_to(QUAY_PRINT)<center.distance_squared_to(BRIDGE_PRINT)
	var foot:=QUAY_PRINT if correct else BRIDGE_PRINT
	var direction:=QUAY_ANGLE if correct else BRIDGE_ANGLE
	if center.distance_to(foot)>20:
		words="纸上的脚跟还在石缝外。先把两枚印子挪到一处。";return
	if absf(angle_difference(angle+ink_angle(g),direction))>.23:
		words="脚尖岔开了。拽着纸角转一转，看两只脚尖能不能重上。";return
	if not correct:
		words="轮廓挨得上，跟里却只有斜纹。这行小些的脚印转向了桥。";return
	g.fact("heel_quay");g.persist();g.play_foley(RUSTLE)
	words="后跟的缺口正好扣住，两道横绳也一齐压上了。这行脚印往西渡下去了。"

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:drag="";g.screen="walk";return
	if k in [KEY_SPACE,KEY_E,KEY_ENTER]:use_sheet(g);return
	if not g.notes.has("heel_tracing") and g.room!="home":return
	match k:
		KEY_A,KEY_LEFT:move_paper(at+Vector2.LEFT*15)
		KEY_D,KEY_RIGHT:move_paper(at+Vector2.RIGHT*15)
		KEY_W,KEY_UP:move_paper(at+Vector2.UP*15)
		KEY_S,KEY_DOWN:move_paper(at+Vector2.DOWN*15)
		KEY_Q:angle=wrapf(angle-PI/18,-PI,PI)
		KEY_R:angle=wrapf(angle+PI/18,-PI,PI)
		_:return
	words=""

func place_grip(p:Vector2)->void:
	if drag=="move":move_paper(p-grip)
	elif drag=="turn" and p.distance_to(at)>12:angle=wrapf((p-at).angle()-turning,-PI,PI)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if drag!="":place_grip(p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if drag!="":place_grip(p);drag=""
		return
	if BACK.has_point(p):key(g,KEY_ESCAPE);return
	if ACTION.has_point(p):use_sheet(g);return
	if g.room!="home" and not g.notes.has("heel_tracing"):return
	var local:=(p-at).rotated(-angle)
	if local.distance_to(FOLD)<21:drag="turn";turning=(p-at).angle()-angle
	elif PAPER.has_point(local):drag="move";grip=p-at
	if drag!="":words=""

func sheet(v,g)->void:
	v.draw_set_transform(at,angle,Vector2.ONE)
	var corners:=PackedVector2Array([Vector2(-68,-88),Vector2(48,-91),Vector2(68,-72),Vector2(66,87),Vector2(-66,91)])
	var shadow:=PackedVector2Array()
	for p in corners:shadow.append(p+Vector2(2,4))
	v.draw_colored_polygon(shadow,Color("#3c31171f"))
	v.draw_colored_polygon(corners,Color("#f9e6af91"))
	for i in 32:
		var p:=Vector2(-62+fposmod(i*37.7,114),-81+fposmod(i*51.1,158))
		v.draw_line(p,p+Vector2(3+i%5,-1),Color("#f6efd98c"),.65,true)
	v.draw_polyline(PackedVector2Array([corners[3],corners[4],corners[0],corners[1]]),Color("#f3d7a6b8"),1.4,true)
	v.draw_colored_polygon(PackedVector2Array([Vector2(48,-91),Vector2(68,-72),Vector2(47,-69)]),Color("#a96c43"))
	v.draw_line(Vector2(48,-89),Vector2(48,-71),Color("#f3ddad"),1.5,true)
	v.draw_set_transform(Vector2.ZERO)
	if g.notes.has("heel_tracing"):
		ink(v,traced_center(g),angle+ink_angle(g),true,Vector2(84,142),Color("#9fa4a1ee"))

func draw(v,g)->void:
	var home:bool=g.room=="home"
	var half:=PLATE.get_height()*.5
	v.draw_texture_rect_region(PLATE,Rect2(0,0,960,461),Rect2(0,0 if home else half,PLATE.get_width(),half))
	if home:ink(v,HOME_PRINT,HOME_ANGLE,true,Vector2(84,142))
	else:
		ink(v,BRIDGE_PRINT,BRIDGE_ANGLE,false,Vector2(84,142))
		ink(v,QUAY_PRINT,QUAY_ANGLE,true,Vector2(84,142))
	if home or g.notes.has("heel_tracing"):sheet(v,g)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,294,67),false)
	v.label_text(Vector2(30,43),"门槛里的鞋印" if home else "雨后的岔路",25,v.CREAM,true)
	v.draw_rect(BACK,Color("#304339ed"));v.center(BACK.get_center()+Vector2(0,5),"起身　Esc",15,v.CREAM)
	v.rect(0,451,960,89,Color("#2d4037"))
	var caption:=words
	if caption=="":
		if home:caption="门槛前落着半干的泥印。油纸很薄，盖住了还能看清脚尖。" if not g.notes.has("heel_tracing") else "纸上的印子留着两道横绳。带到街上，能比比看。"
		else:caption="泥印在石板上分了岔。一行朝桥，一行朝埠头。"
	v.label_text(Vector2(28,483),caption,17,v.CREAM)
	v.label_text(Vector2(28,517),"拖动薄纸，拽折角转向　·　方向键挪纸　 Q / R 转向　 E 按纸" if home or g.notes.has("heel_tracing") else "门槛里的泥还没干。",14,v.DIM)
	v.draw_rect(ACTION,Color("#dcc599"))
	v.center(ACTION.get_center()+Vector2(0,6),"按纸取印　E" if home and not g.notes.has("heel_tracing") else ("看看鞋跟　E" if home else "按下纸比一比　E"),16,Color("#324236"))
