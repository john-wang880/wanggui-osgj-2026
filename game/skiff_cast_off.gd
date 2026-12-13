extends RefCounted

static var QUAY: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/doorstep_quay.webp")
const POST_ART:=preload("res://assets/red_post.webp")
static var HULL: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/river_skiff_empty.webp")
static var OAR: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/skiff_blade.webp")
const DIP:=preload("res://assets/water_dip.wav")
const WOOD:=preload("res://assets/board_settle.wav")
const POST:=Vector2(209,222)
const STONE:=Rect2(172,166,78,92)
const EXIT:=Rect2(822,18,111,35)
const DRIFT:=523.0
const ALONGSIDE:=301.0
const SLACK:=370.0

var hull_x:=DRIFT
var clock:=0.0
var off_post:=false
var pulling:=false
var lifting:=false
var sleeping:=false
var start_y:=0.0
var lift:=0.0
var words:=""

func open(g)->void:
	var state:Dictionary=g.world.get("skiff_line",{})
	hull_x=clampf(float(state.get("hull_x",DRIFT)),ALONGSIDE,DRIFT)
	off_post=state.get("off_post",false);clock=0;release();sleeping=false
	words="沈娘在桩上系了根红布。把缆绳往岸边收一收，绳圈才提得起来。"
	if off_post:words="缆圈已经收回。桨横在舱里，踩进船就能走。"
	g.screen="skiff_cast_off";g.scene_walk.stop();g.moving=false

func release()->void:
	pulling=false;lifting=false;lift=0

func keep(g)->void:
	g.world["skiff_line"]={"hull_x":hull_x,"off_post":off_post};g.persist()

func rest(g)->void:
	release();sleeping=true;keep(g)

func leave(g)->void:
	release();keep(g);g.screen="walk"

func stern()->Vector2:return Vector2(hull_x,238+3*sin(clock*1.3))

func bow()->Vector2:return stern()+Vector2(-35,-94)

func sag()->float:return clampf((DRIFT-hull_x)*.33,0,64)

func rope_point(t:float)->Vector2:
	return POST.lerp(bow(),t)+Vector2.DOWN*(sin(t*PI)*sag())

func rope_hit(p:Vector2)->bool:
	for i in 17:
		var a:=rope_point(i/17.0);var b:=rope_point((i+1)/17.0)
		if Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)<17:return true
	return false

func hull_hit(p:Vector2)->bool:
	var d:Vector2=(p-stern())/Vector2(52,173)
	return d.length_squared()<=1.0

func tick(dt:float)->void:
	if sleeping:return
	var t:=minf(.30,dt);clock+=t
	if off_post:hull_x=move_toward(hull_x,ALONGSIDE,75*t)
	elif pulling:hull_x=move_toward(hull_x,ALONGSIDE+23,124*t)
	elif not lifting:hull_x=move_toward(hull_x,DRIFT,23*t)

func lift_loop(g)->void:
	if hull_x>SLACK:
		words="绳咬住了桩颈。往岸边收船，等绳身垂个弯再提。";return
	off_post=true;release();words="绳圈脱开了。踩进木船，拿起桨。"
	g.play_foley(WOOD);keep(g)

func board(g)->void:
	if not off_post:
		words="脚还够不着船板。先收缆，再把套住红桩的绳圈提起来。";return
	g.skiff.open(g)

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if sleeping:
		if down:sleeping=false
		return
	if k in [KEY_LEFT,KEY_A]:
		pulling=down and not off_post;return
	if down and k in [KEY_E,KEY_SPACE,KEY_ENTER]:
		if off_post:board(g)
		else:lift_loop(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if lifting:
			lift=clampf(start_y-p.y,0,58)
			if lift>=44:lift_loop(g)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		release();return
	if EXIT.has_point(p):leave(g);return
	if sleeping:sleeping=false;return
	if off_post:
		if hull_hit(p):board(g)
		return
	if STONE.has_point(p):
		if hull_x>SLACK:lift_loop(g)
		else:
			lifting=true;start_y=p.y;lift=0;words="提着绳圈往上，让它越过桩头。"
	elif rope_hit(p):
		pulling=true;words="船顺着绳往岸边来了。绳垂下来，松手去提红桩上的圈。"
	elif hull_hit(p):board(g)

func draw(v)->void:
	v.draw_texture_rect(QUAY,Rect2(0,0,960,454),false)
	if pulling or off_post and hull_x>ALONGSIDE+.5:
		var phase:=fmod(clock*1.4,1.0)
		v.draw_set_transform(stern()+Vector2(42,4),0,Vector2(.32,1))
		v.draw_arc(Vector2.ZERO,92+20*phase,-1.18,1.18,32,Color(.84,.92,.78,.42*(1-phase)),2,true)
		v.draw_set_transform(Vector2.ZERO)
	var hull:=Rect2(stern()-Vector2(53,168),Vector2(106,336))
	v.draw_texture_rect(HULL,Rect2(hull.position+Vector2(6,6),hull.size),false,Color("#34554f83"))
	v.draw_texture_rect(HULL,hull,false)
	v.draw_texture_rect(OAR,Rect2(stern()-Vector2(27,61),Vector2(49,105)),false)
	var points:=PackedVector2Array()
	if not off_post:
		for i in 25:
			var t:=i/24.0
			points.append(rope_point(t)-Vector2(0,lift*(1-t)))
	else:
		var tie:=bow()
		for i in 34:
			var t:=i/33.0;var a:=TAU*t*1.7
			points.append(tie+Vector2(sin(a)*(9+4*t),t*40+4*cos(a)))
	v.draw_polyline(points,Color("#4c3d2e"),5.2,true)
	v.draw_polyline(points,Color("#d2b181"),2.5,true)
	v.draw_texture_rect(POST_ART,STONE,false)
	if not off_post:
		var loop:=PackedVector2Array()
		for i in 22:
			var angle:=PI*i/21.0
			loop.append(POST-Vector2(0,lift)+Vector2(34*cos(angle),(9+lift*.10)*sin(angle)))
		v.draw_polyline(loop,Color("#4e382a"),5,true);v.draw_polyline(loop,Color("#d8bc89"),2.8,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,310,62),false)
	v.label_text(Vector2(27,42),"西渡 · 解小划子",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#293f38eb"));v.center(EXIT.get_center()+Vector2(0,5),"回岸  Esc",15,v.CREAM)
	v.rect(0,451,960,89,Color("#2d4136"))
	var caption:=words
	if sleeping:caption="缆绳搁稳了。点一下，接着来。"
	elif not off_post and not lifting and hull_x<=SLACK:caption="绳垂出个弯了。趁这会儿，把红桩上的圈往上提。"
	v.label_text(Vector2(28,484),caption,18,v.CREAM)
	v.label_text(Vector2(28,519),"点船舱或按 E 上船" if off_post else "按住桩与船之间的缆绳收船，再向上拖绳圈　·　键盘按住 ← 收缆，E 提圈",15,v.DIM)
