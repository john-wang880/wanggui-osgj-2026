extends RefCounted

const QUAY:=preload("res://assets/net_haul_quay.webp")
const FERRY_HAND:=preload("res://assets/ferrier_grip.webp")
const NEAR_HAND:=preload("res://assets/acheng_grip.webp")
const TRAY:=preload("res://assets/netted_lamp.webp")
const MIDDLE:=481.0
const START:=350.0
const BANK:=99.0
const FLAT:=.63
const POSTS:=[Vector2(351,231),Vector2(611,231)]
const OUTLINE:=[Vector2(-150,-28),Vector2(-136,-40),Vector2(106,-40),Vector2(120,-22),
	Vector2(146,-19),Vector2(156,-6),Vector2(156,8),Vector2(146,21),
	Vector2(118,23),Vector2(106,39),Vector2(-136,39),Vector2(-151,25)]
const PULL:=Rect2(661,478,139,40)
const GIVE:=Rect2(812,478,119,40)
const EXIT:=Rect2(822,18,110,36)

var depth:=START
var angle:=0.0
var moving_from:=START
var glide:=1.0
var gripping:=false
var grip_offset:=0.0
var words:=""

func open(g)->void:
	if g.world.lamp or not g.world.get("landing_in_net",false):return
	var saved:Dictionary=g.world.get("haul_net",{})
	depth=clampf(float(saved.get("y",START)),BANK,START)
	angle=clampf(float(saved.get("angle",0)),-78,78)
	if blocked(depth,angle):depth=START
	moving_from=depth;glide=1;gripping=false;words=""
	g.screen="net_haul";g.moving=false

func keep(g)->void:
	g.world["haul_net"]={"y":depth,"angle":angle}
	g.persist()

func shown_depth()->float:return lerpf(moving_from,depth,smoothstep(0,1,glide))

func frame(y:float,degrees:float)->Transform2D:
	var a:=deg_to_rad(degrees)
	return Transform2D(Vector2(cos(a),FLAT*sin(a)),Vector2(-sin(a),FLAT*cos(a)),Vector2(MIDDLE,y))

func knot()->Vector2:return frame(shown_depth(),angle)*Vector2(146,0)

func blocked(y:float,degrees:float)->bool:
	var inverse:=frame(y,degrees).affine_inverse()
	for p:Vector2 in POSTS:
		var local:=inverse*p
		if Geometry2D.is_point_in_polygon(local,PackedVector2Array(OUTLINE)):return true
		for i in OUTLINE.size():
			var nearest:=Geometry2D.get_closest_point_to_segment(local,OUTLINE[i],OUTLINE[(i+1)%OUTLINE.size()])
			if local.distance_squared_to(nearest)<24*24:return true
	return false

func turn(g,target:float,write:bool)->void:
	target=clampf(target,-78,78)
	for i in ceili(absf(target-angle)):
		var next:=move_toward(angle,target,1)
		if blocked(depth,next):
			words="木边已经抵住桩了。让沈娘稍稍回缆，留出掉头的地方。";break
		angle=next;words=""
	if write:keep(g)

func stroke(g,toward_bank:bool)->void:
	gripping=false
	if toward_bank and depth<=BANK+.1:
		if absf(angle)>16:
			words="托子的一头还翘在石阶外。把长边顺回阶沿，再提。";return
		g.landing.land(g);g.landing.advance(g,2);return
	var target:=clampf(depth+(-48 if toward_bank else 48),BANK,START)
	moving_from=shown_depth()
	var before:=depth
	words=""
	for i in ceili(absf(target-depth)):
		var next:=move_toward(depth,target,1)
		if blocked(next,angle):
			words="木头轻轻碰了桩。沈娘停住缆，等我把一头转过去。";break
		depth=next
	if depth!=before:
		glide=0;g.play_foley(g.landing.SPLASH);keep(g)
	if depth<=BANK+.1:words="到石阶了。顺过长边，就能一起提上岸。"

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		gripping=false;keep(g);g.screen="walk";return
	if k in [KEY_A,KEY_LEFT,KEY_RIGHT,KEY_D]:
		turn(g,angle+(-14 if k in [KEY_A,KEY_LEFT] else 14),true)
	elif k in [KEY_W,KEY_UP,KEY_E,KEY_SPACE,KEY_ENTER]:stroke(g,true)
	elif k in [KEY_S,KEY_DOWN]:stroke(g,false)
	elif k==KEY_H:words="木托横着比桩缝宽。退一点，转到窄头朝岸，再让沈娘收。"

func pointer_angle(p:Vector2)->float:
	var delta:=p-Vector2(MIDDLE,shown_depth())
	return rad_to_deg(atan2(delta.y/FLAT,delta.x))

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if gripping and (e is InputEventMouseMotion or e is InputEventMouseButton and not e.pressed):
		if p.distance_to(Vector2(MIDDLE,shown_depth()))>20:turn(g,pointer_angle(p)+grip_offset,false)
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if gripping:gripping=false;keep(g)
		return
	if EXIT.has_point(p):key(g,KEY_ESCAPE)
	elif PULL.has_point(p):stroke(g,true)
	elif GIVE.has_point(p):stroke(g,false)
	elif knot().distance_to(p)<42:
		glide=1;grip_offset=angle-pointer_angle(p);gripping=true

func rope(v,a:Vector2,b:Vector2,sag:float,twine:Color)->void:
	var points:=PackedVector2Array()
	for i in 27:
		var t:=i/26.0
		points.append(a.lerp(b,t)+Vector2(0,sag*sin(PI*t)))
	v.draw_polyline(points,twine.darkened(.46),4,true)
	v.draw_polyline(points,twine,2.5,true)
	for i in range(2,26,2):
		var t:=points[i]
		v.draw_line(t-Vector2(.7,1.1),t+Vector2(.8,.8),twine.lightened(.4),.9,true)

func draw(v,g)->void:
	v.draw_texture_rect(QUAY,Rect2(0,-35,960,540),false)
	var y:=shown_depth()
	var hull:=frame(y,angle)
	var left:Vector2=hull*Vector2(-140,3)
	var right:=knot()
	var shen:=Vector2(298,52)-Vector2(7,10)*sin(glide*PI)
	var hand:=Vector2(819,378)+Vector2(4,5)*angle/78.0
	rope(v,shen,left,9 if glide==1 else 3,Color("#b99c71"))
	rope(v,hand,right,13 if not gripping else 3,Color("#a69977"))
	var body:=Rect2(-156,-52,312,104)
	var shadow:=hull;shadow.origin+=Vector2(2,5)
	v.draw_set_transform_matrix(shadow)
	v.draw_texture_rect(TRAY,body,false,Color("#52604b88"))
	v.draw_set_transform_matrix(hull)
	v.draw_texture_rect(TRAY,body,false)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(FERRY_HAND,Rect2(shen-Vector2(94,72),Vector2(115,98)),false)
	v.draw_set_transform(hand,PI,Vector2.ONE)
	v.draw_texture_rect(NEAR_HAND,Rect2(-100,-77,121,105),false)
	v.draw_set_transform(Vector2.ZERO)
	v.draw_arc(right,8,-2.5,2,16,Color("#94c5bc"),2,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,335,69),false)
	v.label_text(Vector2(28,44),"西渡 · 两股网缆",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#253b35ef"));v.center(EXIT.get_center()+Vector2(0,6),"起身  Esc",15,v.CREAM)
	v.rect(0,427,960,113,Color("#263b33"))
	var line:=words
	if line=="":line="我管蓝结这头。沈娘在岸上等我的声音，两根桩间得让木托过去。"
	v.label_text(Vector2(29,464),line,18,v.CREAM)
	v.label_text(Vector2(29,507),"拖蓝结转木托　·　← → 转向　 W / S 收放",15,v.DIM)
	v.draw_rect(PULL,Color("#dfc093"))
	v.center(PULL.get_center()+Vector2(0,6),"一起提灯  E" if depth<=BANK+.1 else "唤沈娘收缆  E",16,Color("#29392e"))
	v.draw_rect(GIVE,Color("#3c5245"));v.center(GIVE.get_center()+Vector2(0,6),"回一段缆  S",15,v.CREAM)
