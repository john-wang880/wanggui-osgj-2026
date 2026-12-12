extends RefCounted

static var READY:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/shuttle_mother_ready.webp")
static var KICK:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/shuttle_mother_kick.webp")
const HOME:="娘，咱们去门前踢花毽吧"
const STOP:="娘歇一会，我自己练练"
const INVITED:="shuttle_invited"
const TABLE:="shuttle_duet"
var pose:=0.
var stride:=0.
var walking:=false

func menu(g,id:String)->void:
	if id!="mother" or g.room not in ["home","street"] or not g.mother_walk.eligible(g):return
	var trip=g.mother_walk
	if trip.location!="" and trip.mode not in ["lead","hand","waiting"]:return
	if g.world.get(INVITED,false):g.options.append([STOP,"shuttle:rest"])
	else:g.options.append([HOME,"shuttle:invite"])

func invite(g)->void:
	var trip=g.mother_walk
	if not trip.hand.joined(g):
		g.screen="walk";trip.hand.take(g)
	if not trip.hand.joined(g):return
	g.world[INVITED]=true
	g.say("阿芸","门口那只红羽毛的还在吧？你带我去。等走到跟前，你先抛。");g.persist()

func rest(g)->void:
	g.world.erase(INVITED)
	g.say("阿芸","好，你去踢。我在这儿看着，等你回过头来。")
	if g.mother_walk.hand.joined(g):g.mother_walk.mode="waiting";g.mother_walk.moving=false
	g.mother_walk.capture_state(g);g.refresh_sketch_spots();g.persist()

func present(g)->bool:
	var trip=g.mother_walk
	return g.world.get(INVITED,false) and g.room=="street" and trip.location=="street" and trip.mode in ["waiting","hand"] and trip.eligible(g) and trip.foot.distance_to(g.jianzi.FOOT)<119

func join(g)->void:
	var trip=g.mother_walk
	if trip.mode=="hand":
		trip.mode="waiting";trip.moving=false;trip.hand.home_steps.clear()
		trip.capture_state(g);g.refresh_sketch_spots()
	if not g.world.has(TABLE):
		g.world[TABLE]={"phase":"hand","player":286.,"x":309.,"h":89.,"vx":0.,"vh":0.,"face":1,"count":0,"goal":1,
			"mother":554.,"leg":"start","passes":0,"met":0}
	pose=0;stride=0;walking=false;g.persist()

func start(w:Dictionary)->void:
	w.leg="start";w.passes=0;w.met=0

func sent(g,w:Dictionary,side:int)->void:
	if w.leg=="child":
		w.passes+=1
		g.world["shuttle_duet_best"]=maxi(int(g.world.get("shuttle_duet_best",0)),w.passes)
		if w.passes==1 and not g.notes.has("shuttle_duet"):g.fact("shuttle_duet")
	w.leg="mother" if side>0 else "away"
	if w.passes>0:g.jianzi.hint="接回来了！看娘挪到哪儿，把下一脚送到她那边。"

func tick(g,w:Dictionary,dt:float)->void:
	pose=maxf(0.,pose-dt);walking=false
	var aim:=554.
	if w.phase=="air" and w.leg=="mother" and w.vx>0:
		var discriminant:float=w.vh*w.vh+2*g.jianzi.GRAVITY*(w.h-74.)
		if discriminant>0:
			var until:float=maxf(0.,(w.vh+sqrt(discriminant))/g.jianzi.GRAVITY)
			aim=clampf(w.x+w.vx*until+37.,485.,807.)
	elif w.leg=="child":aim=w.mother
	var x:float=w.mother
	w.mother=move_toward(x,aim,132.*dt)
	walking=absf(w.mother-x)>.01
	if walking:stride+=absf(w.mother-x)*.064
	if w.phase!="air" or w.leg!="mother" or w.vh>=0 or w.h<28 or w.h>81 or w.vx<=0:return
	var gap:float=w.mother-w.x
	if gap < -12 or gap>86:return
	w.met+=1;w.leg="child";pose=.39
	# She sends the feather toward the child's actual side, with room for a return kick.
	var receive_x:=clampf(float(w.player)+28.+(27. if w.met%2==1 else -24.),148.,w.mother-85.)
	w.vh=288. if w.met%2==1 else 326.
	var hang:float=(w.vh+sqrt(w.vh*w.vh+2*g.jianzi.GRAVITY*(w.h-64.)))/g.jianzi.GRAVITY
	w.vx=clampf((receive_x-w.x)/hang,-214.,-67.)
	g.jianzi.hint="娘把毽子送回来了。挪到它底下，朝她那边送回去。"
	g.play_foley(preload("res://assets/pin_bump.wav"));g.persist()

func dropped(w:Dictionary)->String:
	if w.leg=="child":return "毽子落在咱俩中间。娘收了脚，等我把它捡起来。"
	if w.leg=="mother":return "娘往前赶了两步，还是差一点。靠她近些，或跑着踢。"
	return "娘在右手边等。把毽子抛起来，朝她那边送一脚。"

func draw(v,j,w:Dictionary)->void:
	var raised:=pose>0
	var sprite:=KICK if raised else READY
	var height:=224.
	var size_:=Vector2(sprite.get_width(),sprite.get_height())*height/sprite.get_height()
	var foot:=Vector2(w.mother,j.GROUND-2.)
	j.shadow(v,foot,36.,.075)
	if walking:foot.y-=absf(sin(stride))*1.7
	v.draw_texture_rect(sprite,Rect2(foot-size_*Vector2(.57 if raised else .5,1),size_),false)
