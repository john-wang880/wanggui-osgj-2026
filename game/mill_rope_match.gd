extends RefCounted

static var IRON: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mill_iron_groove.webp")
const GROOVE := Vector2(621,246)
const SLOPE := -PI/6.
const WIDTH := 345.
const HEIGHT := 79.
const SCAR := Vector2(103,0)
const FIBERS := Vector2(136,-2)
const FLIP := Rect2(25,478,140,39)
const TEST := Rect2(776,478,155,39)
const BACK := Rect2(813,18,124,36)
const START := Vector2(331,352)
var center:=START
var angle:=PI/12.
var polished:=false
var grip:=""
var offset:=Vector2.ZERO
var turned_from:=0.
var words:=""
var hover:=""

func scar()->Vector2:return center+SCAR.rotated(angle)
func tip()->Vector2:return center+FIBERS.rotated(angle)

func open(g)->void:
	if g.screen!="lamp_fit" or not g.fit.carried(g.world) or g.fit.placed!=g.fit.HAND:return
	var saved:Dictionary=g.world.get("mill_rope_pose",{})
	var done:bool=g.world.get("mill_fit_rope",false)
	center=saved.get("center",GROOVE-SCAR.rotated(SLOPE) if done else START)
	angle=float(saved.get("angle",SLOPE if done else PI/12.))
	polished=bool(saved.get("polished",done or float(g.world.get("lamp_hemp",{}).get("angle",0.))>.71))
	grip="";hover="";words=""
	g.screen="mill_rope_match"

func store_pose(g)->void:
	g.world["mill_rope_pose"]={"center":center,"angle":angle,"polished":polished}

func remember(g)->void:
	store_pose(g);g.persist()

func press(g)->void:
	grip=""
	if scar().distance_to(GROOVE)>34:
		words="还搁空着。钩弯内侧那一道银白，宽窄倒像绳痕。";return
	if absf(angle_difference(SLOPE,angle))>PI/15.:
		words="绳端横过了磨痕，只有一小点搭着铁。捏住绳尾转一转。";return
	if not polished:
		words="毛刺撑着一道缝。把绳头翻过来，再贴一次。";return
	center=GROOVE-SCAR.rotated(SLOPE);angle=SLOPE
	store_pose(g);g.play_foley(g.lamp_fiber.GLIDE)
	g.screen="lamp_fit";g.fact("hemp_fitted");g.fit.confirm_rope(g)

func close(g)->void:
	grip="";hover="";remember(g);g.screen="lamp_fit"

func part(p:Vector2)->String:
	var local:Vector2=(p-center).rotated(-angle)
	if absf(local.y)>29 or absf(local.x)>WIDTH*.5:return ""
	return "turn" if local.x>84 else "move"

func move_to(p:Vector2)->void:
	center=p.clamp(Vector2(151,118),Vector2(780,364));words=""

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if k in [KEY_SPACE,KEY_E,KEY_ENTER]:press(g);return
	if k==KEY_F:polished=not polished;words="";return
	if k in [KEY_R,KEY_Z]:
		angle=wrapf(angle+(-PI/12. if k==KEY_R else PI/12.),-PI,PI);words="";return
	var dir:Vector2={KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_A:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_W:Vector2.UP,KEY_S:Vector2.DOWN}.get(k,Vector2.ZERO)
	if dir!=Vector2.ZERO:move_to(center+dir*14)

func adjust(p:Vector2)->void:
	if grip=="move":move_to(p-offset)
	elif grip=="turn" and p.distance_to(center)>42:
		angle=wrapf(center.angle_to_point(p)-turned_from,-PI,PI);words=""

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip!="":adjust(p)
		hover=part(p);return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip!="":adjust(p);grip="";remember(g)
		return
	if BACK.has_point(p):close(g);return
	if TEST.has_point(p):press(g);return
	if FLIP.has_point(p):key(g,KEY_F);return
	grip=part(p)
	if grip=="move":offset=p-center
	elif grip=="turn":turned_from=center.angle_to_point(p)-angle

func draw(v,g)->void:
	v.draw_texture_rect(IRON,Rect2(0,0,960,540),false)
	var tex:Texture2D=g.lamp_fiber.POLISHED if polished else g.lamp_fiber.ROUGH
	var box:=Rect2(-WIDTH*.5,-HEIGHT*.54,WIDTH,HEIGHT)
	v.draw_set_transform(center+Vector2(1.5,4),angle,Vector2.ONE)
	v.draw_texture_rect(tex,box,false,Color("#231e179e"))
	v.draw_set_transform(center,angle,Vector2.ONE);v.draw_texture_rect(tex,box,false);v.draw_set_transform(Vector2.ZERO)
	if grip=="" and not g.world.has("mill_rope_pose") and not g.notes.has("hemp_fitted"):
		var under:=center+Vector2(-42,28).rotated(angle)
		var to:=under+Vector2(32,0).rotated(angle)
		v.draw_line(under,to,Color("#f5e5ba"),1.5,true)
		v.draw_polyline(PackedVector2Array([to+Vector2(-6,-4).rotated(angle),to,to+Vector2(-6,4).rotated(angle)]),Color("#f5e5ba"),1.5,true)
	if grip=="turn" or (hover=="turn" and grip==""):
		v.draw_arc(center,center.distance_to(tip())+7,angle-.35,angle-.08,20,Color("#ede0b9ce"),1.4,true)
		v.draw_arc(center,center.distance_to(tip())+7,angle+.08,angle+.35,20,Color("#ede0b9ce"),1.4,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,438,80),false);v.label_text(Vector2(30,46),"纸坊 · 断钩内侧",25,v.CREAM,true)
	v.draw_rect(BACK,Color("#293e36ed"));v.center(BACK.get_center()+Vector2(0,5),"Esc　起身",15,v.CREAM)
	v.rect(0,424,960,116,Color("#233a32f6"))
	var line:=words if words!="" else "铁口有一条亮槽。挪动绳腰，捏住绳尾转一转，试试能不能贴合。"
	v.label_text(Vector2(26,462),line,19,v.CREAM,true)
	v.draw_rect(FLIP,Color("#3c5348"));v.center(FLIP.get_center()+Vector2(0,5),"F　翻绳面",16,v.CREAM)
	v.draw_rect(TEST,Color("#77563f"));v.center(TEST.get_center()+Vector2(0,5),"E　贴住试试",16,v.CREAM)
	v.center(Vector2(467,502),"方向键挪绳　·　R / Z 转绳尾",15,v.MINT)
