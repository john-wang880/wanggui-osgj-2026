extends RefCounted

static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mill_riverfront.webp")
static var HULL: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/newboat.png")
const PARCEL:=preload("res://assets/ferry_clothes.webp")
const BOAT:=Rect2(19,170,916,277)
const RAIL:=Rect2(105,67,725,11)
const LIMITS:=Rect2(140,151,637,188)
const EXIT:=Rect2(819,17,113,35)
const UNTIE:=Rect2(774,473,157,44)
const PADS:={"bow":Vector2(205,331),"canopy":Vector2(600,329)}

var desired:=Vector2.ZERO
var foot:=Vector2.ZERO
var velocity:=Vector2.ZERO
var clock:=0.0
var dragging:=false
var words:=""

func open(g)->void:
	var draft:Variant=g.world.get("hoist_position",null)
	desired=Vector2(417,175)
	if draft is Vector2 and draft.is_finite():desired=draft.clamp(LIMITS.position,LIMITS.end)
	foot=desired;velocity=Vector2.ZERO;clock=0;dragging=false
	words="船头和篷边各有一块草垫。挑一处，把包放低了再解绳。"
	g.moving=false;g.screen="ferry_cargo"

func keep(g)->void:
	g.world["hoist_position"]=desired;g.persist()

func boat_drift()->Vector2:
	return Vector2(26*sin(clock*.97),3.5*sin(clock*1.61))

func pad(side:String)->Vector2:return PADS[side]+boat_drift()

func tick(dt:float)->void:
	# A light parcel swings past its trolley and settles when the player waits.
	var remaining:=minf(dt,.25)
	while remaining>.00001:
		var step:=minf(remaining,1.0/90)
		clock+=step
		velocity.x+=((desired.x-foot.x)*18-velocity.x*4.6)*step
		foot.x+=velocity.x*step
		foot.y=move_toward(foot.y,desired.y,112*step)
		remaining-=step

func aim(p:Vector2)->void:
	desired=p.clamp(LIMITS.position,LIMITS.end)

func set_down(g)->void:
	if minf(absf(foot.y-pad("bow").y),absf(foot.y-pad("canopy").y))>16:
		words="还悬着呢。再放一截绳，让包底挨着船里的草垫。";return
	for side:String in PADS:
		var at:=pad(side)
		if absf(at.x-foot.x)>35 or absf(at.y-foot.y)>16:continue
		if absf(velocity.x)>62:
			words="包角还在晃。扶住绳等一下，别磕着船沿。";return
		dragging=false
		g.world["ferry_cargo_side"]=side;g.world.erase("hoist_position");g.fact("ferry_clothes")
		g.play_foley(preload("res://assets/wood_slide.wav"));g.source="chengsu"
		var place:="船头" if side=="bow" else "篷边"
		g.say("程素","搁在"+place+"的草垫上好。我腾出这只手，上船时能把豆子牵牢些。")
		g.persist();return
	words="底下是船板。等草垫荡到包底下，再解绳。"

func key(g,k:Key)->void:
	match k:
		KEY_Q,KEY_ESCAPE:dragging=false;keep(g);g.screen="walk"
		KEY_A,KEY_LEFT:aim(desired+Vector2(-24,0))
		KEY_D,KEY_RIGHT:aim(desired+Vector2(24,0))
		KEY_W,KEY_UP:aim(desired+Vector2(0,-18))
		KEY_S,KEY_DOWN:aim(desired+Vector2(0,18))
		KEY_E,KEY_ENTER,KEY_SPACE:set_down(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if dragging:aim(p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if dragging:dragging=false;keep(g)
		return
	if EXIT.has_point(p):key(g,KEY_ESCAPE)
	elif UNTIE.has_point(p):set_down(g)
	elif Rect2(0,77,960,348).has_point(p):
		dragging=true;aim(p)

static func draw_parcel(v,at:Vector2,height:float)->void:
	var size:=Vector2(height*PARCEL.get_width()/PARCEL.get_height(),height)
	v.draw_texture_rect(PARCEL,Rect2(at-Vector2(size.x*.5,size.y),size),false)

func mat(v,at:Vector2)->void:
	var shape:=PackedVector2Array([at+Vector2(-39,3),at+Vector2(-27,-16),at+Vector2(37,-20),at+Vector2(32,-2)])
	v.draw_colored_polygon(shape,Color("#b59c63"))
	for i in range(2,61,4):
		var t:=i/64.0
		v.draw_line(shape[0].lerp(shape[3],t),shape[1].lerp(shape[2],t),Color("#706445"),1,true)
	v.draw_line(shape[0],shape[3],Color("#524a38"),3,true)
	v.draw_line(shape[1],shape[2],Color("#e1c993"),2,true)

func draw(v)->void:
	v.draw_texture_rect(BANK,Rect2(0,-7,960,465),false)
	v.draw_texture_rect(HULL,Rect2(BOAT.position+boat_drift(),BOAT.size),false)
	for side:String in PADS:mat(v,pad(side))
	# The overhead timber and trolley stay at the quay as the boat swings below.
	v.draw_line(Vector2(132,-8),Vector2(179,72),Color("#513f30"),12,true)
	v.draw_line(Vector2(759,71),Vector2(810,-10),Color("#62513c"),12,true)
	v.draw_rect(RAIL.grow(2),Color("#3c3328"));v.draw_rect(RAIL,Color("#81684a"))
	v.draw_line(RAIL.position+Vector2(0,2),Vector2(RAIL.end.x,RAIL.position.y+2),Color("#b7a07a"),2)
	var wheel:=Vector2(desired.x,78)
	v.draw_line(wheel,foot-Vector2(0,68),Color("#473a28"),3.4,true)
	v.draw_line(wheel+Vector2(1,0),foot-Vector2(-1,68),Color("#d8bb8b"),1.1,true)
	v.draw_circle(wheel,10,Color("#493d30"));v.draw_arc(wheel,8,0,TAU,24,Color("#bfa87e"),2,true)
	v.draw_circle(wheel,3,Color("#cfb58b"))
	draw_parcel(v,foot,72)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,356,63),false)
	v.label_text(Vector2(27,43),"纸坊渡台 · 放衣包",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#293f38ed"));v.center(EXIT.get_center()+Vector2(0,6),"回石阶  Esc",15,v.CREAM)
	v.rect(0,425,960,115,Color("#293c35"))
	v.label_text(Vector2(28,463),words,18,v.CREAM)
	v.label_text(Vector2(28,505),"拖到草垫上方　·　← → 移吊轮　 ↑ ↓ 收放绳",15,v.DIM)
	v.draw_rect(UNTIE,Color("#e2c898"));v.center(UNTIE.get_center()+Vector2(0,6),"解开包绳  E",16,Color("#303e32"))
