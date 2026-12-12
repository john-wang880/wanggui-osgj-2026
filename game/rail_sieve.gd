extends RefCounted

const BASKET:=preload("res://assets/sieve_lift.webp")
static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/listening_bridge_rail.webp")
const HOME:=Vector2(663,411)
const FIELD:=Rect2(109,192,550,168)
const INVITE:=Rect2(640,15,151,34)
const BACK:=Rect2(811,15,129,34)
const INLET:=Rect2(741,481,195,42)
const PROP:=Rect2(766,523,51,32)
var at:=HOME
var origin:=HOME
var pointer_at:=HOME
var grip:=false
var paused:=false
var words:=""
var age:=0.
var closed_to_rail:=true

func caught(g)->bool:return g.world.get("rail_sieve_caught",false) and g.world.drift=="moving" and g.Channel.course(g)==g.Channel.NORTH

func open(g,from_rail:=true)->void:
	if g.room!="street" or (from_rail and g.screen!="bridge_listen"):return
	if from_rail:g.bridge_listen.leave(g)
	g.scene_walk.stop();g.knocking.end_listening()
	closed_to_rail=from_rail;grip=false;paused=false;words="";age=0.
	at=HOME if g.world.get("rail_sieve_lift",false) else Vector2(g.world.get("rail_sieve_at",HOME))
	g.screen="rail_sieve";g.moving=false

func rest(g)->void:
	grip=false;at=HOME if g.world.get("rail_sieve_lift",false) else Vector2(g.world.get("rail_sieve_at",HOME))

func leave(g)->void:
	rest(g)
	if closed_to_rail:g.bridge_listen.open(g)
	else:g.screen="walk"

func drift(u:float)->Vector2:
	return Vector2(456,112).bezier_interpolate(Vector2(558,162),Vector2(348,236),Vector2(90,310),clampf(u,0.,1.))

func piece(g,time:float)->Vector2:return drift(inverse_lerp(g.Channel.MOUTH_TIME,g.Channel.BRIDGE_IN,time))

func passing(g,time:float)->bool:
	return g.world.drift=="moving" and g.Channel.course(g)==g.Channel.NORTH and time>=g.Channel.MOUTH_TIME and time<=g.Channel.BRIDGE_IN

func intercept(g,prior:float,next:float)->bool:
	if not g.world.has("rail_sieve_at") or g.Channel.course(g)!=g.Channel.NORTH:return false
	if g.screen=="rail_sieve" and (grip or at!=g.world.rail_sieve_at):return false
	var trip:int=g.world.get("float_trip",0)
	if int(g.world.get("sieve_passed_trip",-1))==trip:return false
	var t:=maxf(prior,g.Channel.MOUTH_TIME);var until:=minf(next,g.Channel.BRIDGE_IN)
	if t>until:return false
	var basket:Vector2=g.world.rail_sieve_at
	# A long frame can cross the entire mouth. Check the intervening arc as well.
	var steps:=maxi(1,ceili((until-t)/.04))
	for i in range(steps+1):
		var now:=lerpf(t,until,float(i)/steps)
		if ((piece(g,now)-basket)/Vector2(38,16)).length()>1.:continue
		g.world["rail_sieve_caught"]=true;g.world["sieve_passed_trip"]=trip
		g.float_left=g.Channel.duration(g.Channel.NORTH)-now;g.persist();return true
	return false

func set_down(g,p:Vector2)->void:
	if not FIELD.has_point(p):
		rest(g);words="筛得沉到流水里。红布木片走的地方，也有细屑经过。";return
	at=p;g.world["rail_sieve_at"]=at;g.play_foley(g.Channel.RUN);g.persist()
	words="绳头系稳了。可以离开桥边，去北渠放红布木浮。"

func lift(g)->void:
	if not caught(g):return
	grip=false;at=HOME;g.world["rail_sieve_lift"]=true
	var mark:int=g.world.get("float_run_knot",0)
	g.float_sketchbook.record(g,2,mark)
	if not g.notes.has("sieve_mark"):g.world["sieve_first_knot"]=mark
	if not g.notes.has("water"):g.world["float_proof_site"]="rail"
	g.fact("sieve_mark");g.fact("water")
	words="筛底是我放下的"+g.Channel.knot_name(mark)+"。把筛口翻向水，让它接着往西渡去。"
	g.play_foley(g.duck_course.WOOD);g.persist()

func set_free(g)->void:
	if not caught(g) or not g.world.get("rail_sieve_lift",false):return
	g.world.erase("rail_sieve_caught");g.world.erase("rail_sieve_lift")
	g.world.erase("rail_sieve_at");at=HOME;grip=false
	words="木浮离了筛口，红布沿着桥影向西渡漂走。";g.play_foley(g.Channel.RUN);g.persist()

func upstream(g)->void:
	if caught(g) or g.world.drift=="moving" or not g.world.has("rail_sieve_at"):return
	rest(g);g.screen="walk";g.scene_walk.stop();g.scene_walk.spot_id="inlet"
	g.scene_walk.by_red_strip=true;g.scene_walk.route_to(g,g.local_spots.inlet.p)

func interact(g)->void:
	if caught(g):
		if g.world.get("rail_sieve_lift",false):set_free(g)
		else:lift(g)
	elif FIELD.has_point(at):set_down(g,at)
	else:at=FIELD.get_center();words="用方向键移到水屑经过的地方，再按 E 系绳。"

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if paused or grip:return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:interact(g);return
	if k==KEY_N:upstream(g);return
	var dir:Vector2={KEY_A:Vector2.LEFT,KEY_LEFT:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_RIGHT:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_W:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_S:Vector2.DOWN}.get(k,Vector2.ZERO)
	if dir!=Vector2.ZERO and not caught(g):
		if at==HOME:at=FIELD.get_center()
		at=(at+dir*15.).clamp(FIELD.position+Vector2.ONE,FIELD.end-Vector2.ONE);words=""

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if paused:return
	if e is InputEventMouseMotion:
		if grip:at=(origin+p-pointer_at).clamp(Vector2(68,122),Vector2(854,430))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if not grip:return
		var end:=origin+p-pointer_at;grip=false
		if caught(g):
			if g.world.get("rail_sieve_lift",false):
				if FIELD.has_point(end):set_free(g)
				else:rest(g)
			elif end.y>=381:lift(g)
			else:rest(g);words="筛里有分量了。把木柄往石栏这边拉上来。"
		else:set_down(g,end)
		return
	if BACK.has_point(p):leave(g);return
	if INLET.has_point(p):upstream(g);return
	if Rect2(at-Vector2(56,34),Vector2(142,69)).has_point(p):grip=true;origin=at;pointer_at=p;words=""

func entry(v)->void:
	v.draw_rect(INVITE,Color("#364b40ef"));v.center(INVITE.get_center()+Vector2(0,5),"N　桥边竹筛",16,v.CREAM)

func world_prop(v,g)->void:
	if not g.world.has("rail_sieve_at"):return
	v.draw_texture_rect(BASKET,PROP,false)
	if caught(g):v.channel_piece(PROP.get_center()-Vector2(5,1),21,int(g.world.get("float_run_knot",0)))

func draw(v,g)->void:
	v.draw_texture_rect(BANK,Rect2(-420,0,1500,500),false)
	for i in 5:
		var u:=fposmod(age*.12+i*.21,1.)
		var chip:=drift(u)+Vector2(0,sin(u*9.+i)*3.)
		v.draw_texture_rect(g.bridge_listen.BOARD,Rect2(chip-Vector2(7,1),Vector2(14,3)),false,Color("#e5dbb6d0"))
	var t:float=g.Channel.duration(g.Channel.NORTH)-g.float_left
	var detained:=caught(g)
	if not detained and passing(g,t):v.channel_piece(piece(g,t),58,g.world.get("float_run_knot",0))
	var lifted:bool=g.world.get("rail_sieve_lift",false)
	var point:=at
	var end:=point+Vector2(76,-6)
	v.draw_polyline(PackedVector2Array([Vector2(774,445),Vector2(774,445).lerp(end,.5)+Vector2(0,15),end]),Color("#665b43"),3,true)
	v.draw_line(end-Vector2(2,0),end+Vector2(3,1),Color("#e2c88a"),2,true)
	var box:=Rect2(point-Vector2(54,29),Vector2(142,67))
	v.draw_texture_rect(BASKET,box,false,Color("#b8c6a5") if FIELD.has_point(point) and not grip else Color.WHITE)
	if detained:v.channel_piece(point+Vector2(-8,-2),88 if lifted else 63,int(g.world.get("float_run_knot",0)))
	if not grip and FIELD.has_point(point):
		v.draw_set_transform(point,0,Vector2(1,.29));v.draw_arc(Vector2.ZERO,50+sin(age*2)*2,.11,PI-.1,36,Color("#d0e5c799"),1.5,true);v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,225,65),false);v.label_text(Vector2(25,40),"柳桥 · 拦红结",23,v.CREAM,true)
	v.draw_rect(BACK,Color("#354a3f"));v.center(BACK.get_center()+Vector2(0,6),"Esc　收手",16,v.CREAM)
	v.rect(0,475,960,65,Color("#2b4035"))
	var line:=words
	if detained and not lifted:line="木筛沉了一下。把它拖回石栏，看看红布是哪种结。"
	elif lifted:line="筛底是"+g.Channel.knot_name(g.world.get("float_run_knot",0))+"。把筛口送回水面，木浮还能接着漂。"
	elif line=="":line="把竹筛放在细屑经过的水路上，系好绳。"
	v.label_text(Vector2(25,500),line,17,v.CREAM,true)
	v.label_text(Vector2(26,528),"拉上石栏，放回水中　·　E 提筛或放流" if detained else "拖动竹筛，松手系绳　·　方向键移筛，E 系绳",14,v.MINT)
	if g.world.has("rail_sieve_at") and g.world.drift!="moving" and not detained:
		v.draw_rect(INLET,Color("#ddc8a1"));v.center(INLET.get_center()+Vector2(0,6),"N　到北渠系木浮",16,Color("#324637"))
