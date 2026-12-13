extends RefCounted

static var QUAY: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/net_haul_quay.webp")
const Ink:=preload("res://towline_ink.gd")
static var FERRY_HAND: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/ferrier_grip.webp")
static var NEAR_HAND: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/acheng_grip.webp")
static var TRAY: Texture2D:
	get: return preload("res://painting_cache.gd").props.fetch("res://assets/netted_lamp.webp")
const MIDDLE:=481.0
const START:=350.0
const BANK:=99.0
const FLAT:=.63
const POSTS:=[Vector2(351,231),Vector2(611,231)]
const OUTLINE:=[Vector2(-150,-28),Vector2(-136,-40),Vector2(106,-40),Vector2(120,-22),
	Vector2(146,-19),Vector2(156,-6),Vector2(156,8),Vector2(146,21),
	Vector2(118,23),Vector2(106,39),Vector2(-136,39),Vector2(-151,25)]
const RADIUS:=24.
static var shape:=PackedVector2Array(OUTLINE)
static var clearance:=Rect2(shape[0],Vector2.ZERO)
static var edge_boxes:Array[Rect2]=[]

static func _static_init()->void:
	for i in shape.size():
		var edge:=Rect2(shape[i],Vector2.ZERO).expand(shape[(i+1)%shape.size()]).grow(RADIUS)
		edge_boxes.append(edge)
		clearance=clearance.merge(edge)

const PULL:=Rect2(661,478,139,40)
const GIVE:=Rect2(812,478,119,40)
const EXIT:=Rect2(822,18,110,36)

var wake:=preload("res://towline_wake.gd").new()
var depth:=START
var angle:=0.0
var moving_from:=START
var glide:=1.0
var foul:=-1
var hover:=Vector2(-1,-1)
var grip_side:=1
var gripping:=false
var grip_offset:=0.0
var words:=""

const PALM:=Vector2(772,346)
const SLACK:=13.
const REACH:=104.
var hauling:=false
var manual_keys:=false
var grab:=Vector2.ZERO
var wrist:=Vector2.ZERO
const LOOSE:=13.
const STRANDS:=26
var along:=Vector2.RIGHT
var at_start:=START
var travel:=0.
const LEEWAY:=18.
const SWEEP:=82.
var heading:=0.
var sweep:=0.
var creaked:=false

func near_hand()->Vector2:
	return wrist+along*travel-along.orthogonal()*sweep if hauling else PALM+Vector2(4,5)*angle/78.

# Work in the tilted plane of the wood so either hand can steer it.
func end_at(p:Vector2)->int:
	var local:=frame(shown_depth(),angle).affine_inverse()*p
	if knot().distance_to(p)<42.:return 1
	if absf(local.x)<48 or absf(local.x)>166. or absf(local.y)>52.:return 0
	return -1 if local.x<0 else 1

static func thread_at(a:Vector2,b:Vector2,sag:float,i:int)->Vector2:
	var t:=float(i)/STRANDS
	return a.lerp(b,t)+Vector2.DOWN*(sag*sin(PI*t))

func line_grip(p:Vector2)->bool:
	var hand:=near_hand()
	if hand.distance_squared_to(p)<35.*35.:return true
	var ring:=knot()
	# Test the visible cord, including the long run beyond the second post.
	if Geometry2D.get_closest_point_to_segment(p,ring,hand).distance_squared_to(p)>pow(24.+LOOSE,2.):return false
	var last:=hand
	for i in range(1,STRANDS+1):
		var next:=thread_at(hand,ring,LOOSE,i)
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,last,next))<=24.*24.:return true
		last=next
	return false

func grasp(at:Vector2,keyboard:bool)->void:
	# Finish the previous displayed stroke before attaching a new hand to its rope.
	glide=1.;gripping=false;manual_keys=keyboard
	var palm:=near_hand()
	along=knot().direction_to(palm)
	# Grabbing farther along the same cord must not stretch the sleeve across the river.
	wrist=palm+(at-palm).limit_length(66.)
	grab=at;at_start=depth;travel=0.;hauling=true;creaked=false
	heading=angle;sweep=0.
	words="先把绳肚收直。"

func slide_to(target:float)->bool:
	target=clampf(target,BANK,START)
	for i in ceili(absf(target-depth)):
		var next:=move_toward(depth,target,1.)
		foul=touching(next,angle)
		if foul>=0:return false
		depth=next
	return true

# Freeze the axes for one stroke. The turning knot should never pull the
# player's hand along with it. Sideways motion steers but pays in no rope.
func steer_line(g,p:Vector2)->void:
	var d:=p-grab
	draw_line_in(g,d.dot(along),-d.dot(along.orthogonal()))

func draw_line_in(g,distance:float,sway:float)->void:
	var from:=Vector2(travel,sweep)
	var to:=Vector2(clampf(distance,-REACH,REACH),clampf(sway,-SWEEP,SWEEP))
	var steps:=ceili(from.distance_to(to)/2.)
	if steps==0:return
	var clear:=true
	# Sweep the whole path even when a browser coalesces motion events.
	for i in range(1,steps+1):
		var next:=from.lerp(to,float(i)/steps)
		travel=next.x;sweep=next.y
		var offset:=clampf((absf(sweep)-LEEWAY)/(SWEEP-LEEWAY),0.,1.)
		var aim:=clampf(heading+signf(sweep)*70.*offset*(2.-offset),-78.,78.)
		var length:=signf(travel)*maxf(0.,absf(travel)-SLACK)
		var goal:=clampf(at_start-length*.79,BANK,START)
		# Give room first when backing away from a post.
		var back:=goal>depth
		if back:slide_to(goal)
		var post:=foul if back else -1
		turn(g,aim,false)
		if not back:
			post=foul
			slide_to(goal)
		clear=is_equal_approx(aim,angle) and is_equal_approx(goal,depth)
		if not clear and foul<0:foul=post
	if clear:foul=-1
	if not clear:
		words="托底抵着桩。把缆往水上送一点，再转托头。"
	elif absf(travel)<=SLACK:
		words="绳肚还垂着，木托没动。" if is_equal_approx(angle,heading) else "沈娘接住了另一头。顺着缆收。"
	else:
		if not creaked:
			g.play_foley(g.landing.SPLASH);creaked=true
		if depth<=BANK+.1:
			words="沈娘扶着靠岸的那头。顺平木托，再收一次绳。" if absf(angle)>16. else "托底挨着石阶了，两手再合着提一回。"
		else:
			words="我往回收，沈娘也在收。" if travel>0. else "松出去了一截，木托顺水退开。"
	moving_from=depth;glide=1.
	wake.trace(frame(depth,angle))

func rest_hand()->void:
	hauling=false;manual_keys=false;gripping=false;travel=0.;sweep=0.

func ready_to_lift()->bool:
	return hauling and at_start<=BANK+.1 and travel>65. and absf(angle)<=16.

func release_line(g,finish:bool)->void:
	var lift:=finish and ready_to_lift()
	rest_hand()
	if lift:
		g.fact("paired_haul");g.landing.land(g);g.landing.advance(g,2)
	else:keep(g)

func open(g)->void:
	if g.world.lamp or not g.world.get("landing_in_net",false):return
	var saved:Dictionary=g.world.get("haul_net",{})
	depth=clampf(float(saved.get("y",START)),BANK,START)
	angle=clampf(float(saved.get("angle",0)),-78,78)
	if blocked(depth,angle):depth=START
	moving_from=depth;glide=1;rest_hand();words=""
	foul=-1;hover=Vector2(-1,-1)
	wake.reset(frame(depth,angle))
	g.screen="net_haul";g.moving=false

func tick(dt:float)->bool:
	if glide>=1. and wake.ripples.is_empty():return false
	wake.age(dt)
	if glide<1.:
		glide=minf(1.,glide+dt/.36)
		wake.trace(frame(shown_depth(),angle))
	return true

func keep(g)->void:
	g.world["haul_net"]={"y":depth,"angle":angle}
	g.persist()

func shown_depth()->float:return lerpf(moving_from,depth,smoothstep(0,1,glide))

func frame(y:float,degrees:float)->Transform2D:
	var a:=deg_to_rad(degrees)
	return Transform2D(Vector2(cos(a),FLAT*sin(a)),Vector2(-sin(a),FLAT*cos(a)),Vector2(MIDDLE,y))

func knot()->Vector2:return frame(shown_depth(),angle)*Vector2(146,0)

func blocked(y:float,degrees:float)->bool:
	return touching(y,degrees)>=0

func touching(y:float,degrees:float)->int:
	var inverse:=frame(y,degrees).affine_inverse()
	for post in POSTS.size():
		var local:Vector2=inverse*POSTS[post]
		# Most steering samples clear the long, thin tray altogether.
		if not clearance.has_point(local):continue
		if Geometry2D.is_point_in_polygon(local,shape):return post
		for i in shape.size():
			if not edge_boxes[i].has_point(local):continue
			var nearest:=Geometry2D.get_closest_point_to_segment(local,shape[i],shape[(i+1)%shape.size()])
			if local.distance_squared_to(nearest)<RADIUS*RADIUS:return post
	return -1

func turn(g,target:float,write:bool)->void:
	target=clampf(target,-78,78)
	for i in ceili(absf(target-angle)):
		var next:=move_toward(angle,target,1)
		foul=touching(depth,next)
		if foul>=0:
			words="木边已经抵住桩了。让沈娘稍稍回缆，留出掉头的地方。";break
		angle=next;words=""
	if not hauling:wake.trace(frame(shown_depth(),angle))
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
	if not slide_to(target):words="木头轻轻碰了桩。沈娘停住缆，等我把一头转过去。"
	if depth!=before:
		glide=0;g.play_foley(g.landing.SPLASH);keep(g)
	if depth<=BANK+.1:words="到石阶了。顺过长边，就能一起提上岸。"

func key(g,k:Key)->void:
	if hauling:
		if k in [KEY_ESCAPE,KEY_Q]:release_line(g,false)
		elif k in [KEY_F,KEY_E,KEY_ENTER,KEY_SPACE]:release_line(g,true)
		elif manual_keys and k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:draw_line_in(g,travel+(15 if k in [KEY_W,KEY_UP] else -15),sweep)
		elif manual_keys and k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
			var dir:=-1. if k in [KEY_A,KEY_LEFT] else 1.
			var target:=sweep+dir*16.
			if is_zero_approx(sweep):target+=dir*LEEWAY
			elif absf(target)<=LEEWAY:target=0.
			draw_line_in(g,travel,target)
		return
	if k==KEY_F:grasp(near_hand(),true);return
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

func on_post(p:Vector2)->bool:
	return foul>=0 and not gripping and not hauling and POSTS[foul].distance_squared_to(p)<=32.*32.

# Nothing on the resting sheet follows the pointer continuously.
# Test both points on the same pose so drifting wood cannot leave a stale highlight.
func hover_target(p:Vector2)->StringName:
	if on_post(p):return &"piling"
	if EXIT.has_point(p):return &"exit"
	if PULL.has_point(p):return &"pull"
	if GIVE.has_point(p):return &"give"
	match end_at(p):
		-1:return &"left"
		1:return &"right"
	return &"cord" if line_grip(p) else &"water"

func pointer(g,e:InputEventMouse,p:Vector2)->bool:
	var previous:=hover
	hover=p
	if e is InputEventMouseMotion and not gripping and not hauling:
		return hover_target(previous)!=hover_target(p)
	handle(g,e,p)
	return true

func handle(g,e:InputEventMouse,p:Vector2)->void:
	if hauling:
		if manual_keys:return
		if e is InputEventMouseMotion:steer_line(g,p)
		elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			steer_line(g,p);release_line(g,true)
		return
	if gripping and (e is InputEventMouseMotion or e is InputEventMouseButton and not e.pressed):
		if p.distance_to(Vector2(MIDDLE,shown_depth()))>20:turn(g,wrapf(pointer_angle(p)+grip_offset,-180.,180.),false)
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if gripping:gripping=false;keep(g)
		return
	if EXIT.has_point(p):key(g,KEY_ESCAPE)
	elif PULL.has_point(p):stroke(g,true)
	elif GIVE.has_point(p) or on_post(p):
		var brace:=on_post(p)
		stroke(g,false)
		if brace and foul<0:words="撑开了。转一转木托，让窄头先过。"
	elif end_at(p)!=0:
		grip_side=end_at(p)
		glide=1;grip_offset=angle-pointer_angle(p);gripping=true
	elif line_grip(p):grasp(p,false)

func rope(v,a:Vector2,b:Vector2,sag:float,twine:Color,guide:=false)->void:
	var points:=PackedVector2Array()
	for i in STRANDS+1:points.append(thread_at(a,b,sag,i))
	if guide:
		v.draw_polyline(points,Color("#ffdf852e"),10.,true)
		twine=Color("#ffdb8b")
	v.draw_polyline(points,twine.darkened(.46),4,true)
	v.draw_polyline(points,twine,2.5,true)
	for i in range(2,STRANDS,2):
		var t:=points[i]
		v.draw_line(t-Vector2(.7,1.1),t+Vector2(.8,.8),twine.lightened(.4),.9,true)

func draw(v,g)->void:
	var sheet:=QUAY
	# Keep the painted posts on their marks. Stretch only the open water.
	v.draw_texture_rect_region(sheet,Rect2(0,-35,960,375),Rect2(0,0,1280,500))
	v.draw_texture_rect_region(sheet,Rect2(0,340,960,209),Rect2(0,500,1280,212))
	wake.draw(v,POSTS)
	Ink.Quay.mist(v)
	var y:=shown_depth()
	var hull:=frame(y,angle)
	var left:Vector2=hull*Vector2(-140,3)
	var right:=knot()
	var shen:=Vector2(298,52)-Vector2(7,10)*sin(glide*PI)
	if hauling:shen-=Vector2(13,10)*clampf((travel-SLACK)/REACH,-.8,1.)
	var hand:=near_hand()
	rope(v,shen,left,3 if glide<1 or hauling and travel>SLACK else 9,Color("#b99c71"))
	var guide:=not gripping and not hauling and end_at(hover)==0 and line_grip(hover)
	var sag:=clampf(14.-travel*.55,1.5,30.) if hauling else (3. if gripping else LOOSE)
	rope(v,hand,right,sag,Color("#a69977"),guide or hauling and travel>SLACK)
	if guide or hauling and travel<=SLACK and foul<0:
		for i in [10,13]:
			var p:=thread_at(hand,right,sag,i)
			Ink.arrow(v,p,p.direction_to(thread_at(hand,right,sag,i-1)))
	var body:=Rect2(-156,-52,312,104)
	Ink.reflection(v,hull)
	var shadow:=hull;shadow.origin+=Vector2(2,5)
	v.draw_set_transform_matrix(shadow)
	v.draw_texture_rect(TRAY,body,false,Color("#52604b88"))
	v.draw_set_transform_matrix(hull)
	v.draw_texture_rect(TRAY,body,false)
	v.draw_set_transform(Vector2.ZERO)
	Ink.lantern(v,hull)
	v.draw_texture_rect(FERRY_HAND,Rect2(shen-Vector2(78,61),Vector2(115,77)),false)
	Ink.sleeve(v,hand,NEAR_HAND)
	v.draw_set_transform(hand,PI,Vector2.ONE)
	v.draw_texture_rect(NEAR_HAND,Rect2(-100,-77,121,105),false)
	v.draw_set_transform(Vector2.ZERO)
	Ink.draw(v,self,left,right)
